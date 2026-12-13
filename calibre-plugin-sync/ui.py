"""Calibre action for syncing series and tags into Kindle's ksdk.asset.db."""

import json
import os
import sys
import uuid

from calibre.gui2.actions import InterfaceAction
from calibre.gui2 import info_dialog
from qt.core import QDialog, QIcon, QPixmap

from .credentials_ui import Ui_Dialog


WINDOW_TITLE = "Library Sync - V{{VERSION}}"


class KindleCredentialsDialog(QDialog):

    def __init__(self, files, parent=None):
        super().__init__(parent)

        self.ui = Ui_Dialog()
        self.ui.setupUi(self)

        self.setWindowTitle(WINDOW_TITLE)

    def get_credentials(self):
        return {
            "host": self.ui.lineEdit_ip.text().strip(),
            "port": int(self.ui.lineEdit_port.text().strip()),
            "username": self.ui.lineEdit_user.text().strip(),
            "password": self.ui.lineEdit_password.text(),
        }

    def restart_requested(self):
        return self.ui.checkBox_restart_library.isChecked()

    def sync_options(self):
        return {
            "series": self.ui.checkBox_sync_series.isChecked(),
            "tags": self.ui.checkBox_sync_tags.isChecked(),
        }


def calibre_book_identity(book):
    """Convert a Calibre metadata object to plain title/identifier data."""
    identifiers = getattr(book, "identifiers", None)
    if callable(identifiers):
        identifiers = identifiers()
    if not isinstance(identifiers, dict):
        try:
            identifiers = book.get("identifiers", {})
        except Exception:
            identifiers = {}
    return book.title, identifiers if isinstance(identifiers, dict) else {}


def _series_tag_data(name, member_count):
    return {
        "title": name,
        "titles": [
            {
                "display": name,
                "collation": name,
                "language": "en",
                "pronunciation": name,
            }
        ],
        "credit": "",
        "credits": [],
        "total_member_count": member_count,
        "title_pronunciation": name,
        "thumbnail_location": "",
        "cover_aspect_ratio": 0,
        "sync_counter": 0,
    }


def _series_tag_id(name):
    return "SL-" + name.upper().replace(" ", "-").replace("'", "") + "!!series"


def _sync_series(conn, calibre_db):
    stats = {"added": 0, "updated": 0, "removed": 0, "unmatched": 0}
    book_index = BookIndex(conn)

    for series in calibre_db.get_categories().get("series", []):
        ordered_books = sorted(
            (calibre_db.get_metadata(book_id) for book_id in series.id_set),
            key=lambda book: book.get("series_index", 0),
        )
        name = series.name
        tag_id = _series_tag_id(name)
        desired, unmatched = {}, []
        for book in ordered_books:
            try:
                node = book_index.match(*calibre_book_identity(book))
            except ValueError as err:
                raise RuntimeError(str(err)) from err
            if node is None:
                unmatched.append(book.title)
                stats["unmatched"] += 1
                continue
            index = float(book.get("series_index", 1))
            asset_id = node["ASSET_ID"]
            if asset_id in desired:
                raise RuntimeError(
                    f"Duplicate Kindle book in series {name}: {book.title}"
                )
            desired[asset_id] = {"node": node, "position": index - 1}

        tag, created = ensure_tag(
            conn, tag_id, name, "SERIES", _series_tag_data(name, len(desired))
        )
        if created:
            stats["added"] += 1
        tag_internal_id = tag["TAG_INTERNAL_ID"]
        current_rows = conn.execute(
            "SELECT ASSET_ID,ASSET_INTERNAL_ID,POSITION FROM ContentTag "
            "WHERE TAG_INTERNAL_ID=? AND TAG_TYPE='SERIES'",
            (tag_internal_id,),
        ).fetchall()
        current = {row["ASSET_ID"]: row for row in current_rows}

        if not unmatched:
            for asset_id, relation in current.items():
                if asset_id not in desired:
                    conn.execute(
                        "DELETE FROM ContentTag WHERE TAG_INTERNAL_ID=? AND ASSET_INTERNAL_ID=?",
                        (tag_internal_id, relation["ASSET_INTERNAL_ID"]),
                    )
                    stats["removed"] += 1

        for asset_id, item in desired.items():
            old = current.get(asset_id)
            position = item["position"]
            if old is None:
                stats["added"] += 1
            elif float(old["POSITION"] or 0) != position:
                stats["updated"] += 1
            node = item["node"]
            conn.execute(
                "INSERT INTO ContentTag (TAG_INTERNAL_ID,ASSET_INTERNAL_ID,TAG_ID,ASSET_ID,"
                "SYNC_STATE,DELETE_STATE,POSITION,ADDITIONAL_DATA,ASSET_TYPE,TAG_TYPE) "
                "VALUES (?,?,?,?, 'SYNCED','',?,'{\"ordered\":true}',?,'SERIES') "
                "ON CONFLICT(TAG_INTERNAL_ID,ASSET_INTERNAL_ID) DO UPDATE SET "
                "TAG_ID=excluded.TAG_ID,ASSET_ID=excluded.ASSET_ID,SYNC_STATE='SYNCED',"
                "DELETE_STATE='',POSITION=excluded.POSITION,"
                "ADDITIONAL_DATA=excluded.ADDITIONAL_DATA,ASSET_TYPE=excluded.ASSET_TYPE,"
                "TAG_TYPE='SERIES'",
                (
                    tag_internal_id,
                    node["INTERNAL_ID"],
                    tag_id,
                    asset_id,
                    position,
                    node["TYPE"] or "BOOK",
                ),
            )

        # Instead of counting the rows in the Kindle DB, we use the Calibre total:
        total_in_calibre = len(ordered_books)

        tag_data = json_or(tag["ADDITIONAL_DATA"], {})
        if tag_data.get("total_member_count") != total_in_calibre:
            stats["updated"] += 1
        tag_data["total_member_count"] = total_in_calibre

        conn.execute(
            "UPDATE Tags SET CHILDREN_COUNT=?,ADDITIONAL_DATA=?,"
            "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 WHERE TAG_INTERNAL_ID=?",
            (
                total_in_calibre,
                json.dumps(tag_data, ensure_ascii=False, separators=(",", ":")),
                tag_internal_id,
            ),
        )

        relation_count = conn.execute(
            "SELECT COUNT(*) FROM ContentTag WHERE TAG_INTERNAL_ID=? AND TAG_TYPE='SERIES'",
            (tag_internal_id,),
        ).fetchone()[0]

        if relation_count >= 2:
            cursor = conn.execute(
                "UPDATE Nodes SET VISIBILITY_WITH_GROUPING=COALESCE(VISIBILITY_WITH_GROUPING,0)|1,"
                "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 WHERE INTERNAL_ID IN "
                "(SELECT ASSET_INTERNAL_ID FROM ContentTag WHERE TAG_INTERNAL_ID=? AND TAG_TYPE='SERIES') "
                "AND (COALESCE(VISIBILITY_WITH_GROUPING,0)&1)=0",
                (tag_internal_id,),
            )
            stats["updated"] += max(cursor.rowcount, 0)
        if unmatched:
            print(
                f"Skipped removals for {name}; {len(unmatched)} Calibre books did not match."
            )

    stats["changed"] = any(stats[key] for key in ("added", "updated", "removed"))
    stats["title"] = "Asset database synchronization completed"
    stats["message"] = (
        f"Relations added:   {stats['added']}\n"
        f"Relations updated: {stats['updated']}\n"
        f"Relations removed: {stats['removed']}\n"
        f"Books unmatched:   {stats['unmatched']}"
    )
    return stats


def _sync_tags(conn, calibre_db):
    stats = {
        "tags_created": 0,
        "members_added": 0,
        "members_existing": 0,
        "unmatched_books": 0,
        "ambiguous_books": 0,
    }
    book_index = BookIndex(conn)
    tags_by_name = {}
    for row in conn.execute(
        "SELECT TAG_INTERNAL_ID,TAG_ID,TAG_TYPE,TAG_NAME,ADDITIONAL_DATA FROM Tags "
        "WHERE TAG_TYPE='USER_DEFINED_TAG' AND COALESCE(DELETE_STATE,'')=''"
    ):
        key = normalize(tag_display_name(row))
        if key:
            tags_by_name.setdefault(key, []).append(row)

    desired = {}
    for book_id in calibre_db.all_book_ids():
        book = calibre_db.get_metadata(book_id)
        try:
            node = book_index.match(*calibre_book_identity(book))
        except ValueError:
            stats["ambiguous_books"] += 1
            continue
        if node is None:
            stats["unmatched_books"] += 1
            continue
        for raw_tag in book.get("tags") or []:
            name = str(raw_tag or "").strip()
            key = normalize(name)
            if key:
                group = desired.setdefault(key, {"name": name, "members": {}})
                group["members"][node["ASSET_ID"]] = node

    for key, group in desired.items():
        matches = tags_by_name.get(key, [])
        if len(matches) > 1:
            raise ValueError(f"Duplicate Kindle user tags named: {group['name']}")
        if matches:
            tag = matches[0]
        else:
            extra = {
                "title": group["name"],
                "titles": [
                    {
                        "display": group["name"],
                        "collation": group["name"],
                        "language": "en",
                        "pronunciation": group["name"],
                    }
                ],
                "credit": "",
                "credits": [],
            }
            tag, created = ensure_tag(
                conn, str(uuid.uuid4()), group["name"], "USER_DEFINED_TAG", extra
            )
            tags_by_name.setdefault(key, []).append(tag)
            stats["tags_created"] += int(created)

        for node in group["members"].values():
            if add_content_tag(conn, tag, node, ordered=False):
                stats["members_added"] += 1
            else:
                stats["members_existing"] += 1

    stats["changed"] = bool(stats["tags_created"] or stats["members_added"])
    stats["title"] = "Tag synchronization completed"
    stats["message"] = (
        f"Tags created: {stats['tags_created']}\n"
        f"Book-tag relations added: {stats['members_added']}\n"
        f"Relations already present: {stats['members_existing']}\n"
        f"Books not found: {stats['unmatched_books']}\n"
        f"Ambiguous books skipped: {stats['ambiguous_books']}\n"
        "Existing Kindle memberships were retained."
    )
    return stats


class SynchronizeSeriesAndTags(InterfaceAction):
    """Synchronize Calibre series and tags into ksdk.asset.db; never opens cc.db."""

    name = "Synchronize Series and Tags"
    action_spec = (
        "Synchronize Series and Tags",
        None,
        "Synchronize Series and Tags",
        None,
    )

    def genesis(self):
        resources = self.load_resources(["images/libros.png"])
        pixmap = QPixmap()
        if pixmap.loadFromData(resources["images/libros.png"]):
            self.qaction.setIcon(QIcon(pixmap))
        self.qaction.triggered.connect(self.run)

    def import_modules(self):
        from kindle_lib import asset_db

        globals().update(
            {
                "normalize": asset_db.normalize,
                "BookIndex": asset_db.BookIndex,
                "ensure_tag": asset_db.ensure_tag,
                "json_or": asset_db.json_or,
                "sync_remote_asset_db": asset_db.sync_remote_asset_db,
                "tag_display_name": asset_db.tag_display_name,
                "add_content_tag": asset_db.add_content_tag,
            }
        )

    def _get_lib_path(self):
        plugin_dir = os.path.dirname(os.path.abspath(__file__))
        target_lib_dir = os.path.join(plugin_dir, "_sync_manager")
        real_lib_path = os.path.join(target_lib_dir, "lib")

        if not os.path.exists(real_lib_path):
            if ".zip" in plugin_dir:
                zip_path = plugin_dir.split(".zip")[0] + ".zip"
                plugins_dir = os.path.dirname(zip_path)
                target_lib_dir = os.path.join(plugins_dir, "_sync_manager")
                real_lib_path = os.path.join(target_lib_dir, "lib")
                if not os.path.exists(real_lib_path):
                    os.makedirs(target_lib_dir, exist_ok=True)
                    import zipfile

                    with zipfile.ZipFile(zip_path, "r") as z:
                        for filename in z.namelist():
                            if filename.startswith("lib/"):
                                z.extract(filename, target_lib_dir)
        return real_lib_path

    def run(self):
        runtime_lib_path = self._get_lib_path()
        if runtime_lib_path not in sys.path:
            sys.path.insert(0, runtime_lib_path)

        self.import_modules()

        dialog = KindleCredentialsDialog(self.gui)
        if dialog.exec() != QDialog.DialogCode.Accepted:
            return
        from kindle_lib.ssh_client import KindleSSHClient

        client = KindleSSHClient()
        try:
            client.connect(**dialog.get_credentials())
            if not client.is_connected():
                raise RuntimeError("Unable to connect to the Kindle.")

            if dialog.sync_options()["series"]:
                stats_series = sync_remote_asset_db(
                    client=client,
                    callback=_sync_series,
                    source_data=self.gui.current_db.new_api,
                    backup_suffix="backup_series",
                )

            if dialog.sync_options()["tags"]:
                stats_tags = sync_remote_asset_db(
                    client=client,
                    callback=_sync_tags,
                    source_data=self.gui.current_db.new_api,
                    backup_suffix="backup_series_tags",
                )

            if dialog.restart_requested():
                client.restart_library()

            info_dialog(
                self.gui,
                stats_series.pop("title", "Asset database synchronization completed"),
                f'Series:\n{stats_series.pop("message", str(stats_series))}\n\n'
                f'Tags:\n{stats_tags.pop("message", str(stats_tags))}',
                show=True,
            )
        except Exception as err:
            info_dialog(self.gui, "Synchronization failed", str(err), show=True)
