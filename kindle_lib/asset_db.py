"""Framework-independent helpers for reading and editing ksdk.asset.db."""

import json
import re
import sqlite3
import tempfile
import uuid
import unicodedata
from pathlib import Path

REMOTE_ASSET_DB = "/var/local/ksdk.asset.db"


def normalize(value):
    value = unicodedata.normalize("NFKD", str(value or ""))
    value = "".join(char for char in value if not unicodedata.combining(char))
    return re.sub(r"\s+", " ", value.casefold()).strip()


def json_or(value, fallback):
    try:
        return json.loads(value) if value else fallback
    except (TypeError, ValueError):
        return fallback


def open_asset_db(path):
    path = Path(path)
    if not path.exists():
        raise FileNotFoundError(f"Asset database not found: {path}")
    conn = sqlite3.connect(str(path))
    conn.row_factory = sqlite3.Row
    conn.create_collation("icu", lambda left, right: (left > right) - (left < right))
    return conn


def _book_identifiers(identifiers):
    if not isinstance(identifiers, dict):
        return set()
    return {normalize(value) for value in (identifiers or {}).values() if value}


def tag_display_name(row):
    if row["TAG_NAME"]:
        return row["TAG_NAME"]
    extra = json_or(row["ADDITIONAL_DATA"], {})
    if isinstance(extra, dict):
        if extra.get("title"):
            return extra["title"]
        titles = extra.get("titles") or []
        if titles and isinstance(titles[0], dict):
            return titles[0].get("display") or titles[0].get("collation") or ""
    return ""


def ensure_tag(conn, tag_id, name, tag_type, extra, existing=None):
    """Return (tag row, created); IDs are stable and tag type is explicit."""
    if existing is None:
        row = conn.execute(
            "SELECT TAG_INTERNAL_ID,TAG_ID,TAG_TYPE,TAG_NAME,ADDITIONAL_DATA "
            "FROM Tags WHERE TAG_ID=? AND TAG_TYPE=?",
            (tag_id, tag_type),
        ).fetchone()
    else:
        row = existing
    if row:
        return row, False
    conn.execute(
        "INSERT INTO Tags (TAG_ID,TAG_TYPE,TAG_NAME,SYNC_STATE,DELETE_STATE,"
        "ADDITIONAL_DATA,ROW_REVISION) VALUES (?,?,?,'SYNCED','',?,1)",
        (
            tag_id,
            tag_type,
            name,
            json.dumps(extra, ensure_ascii=False, separators=(",", ":")),
        ),
    )
    row = conn.execute(
        "SELECT TAG_INTERNAL_ID,TAG_ID,TAG_TYPE,TAG_NAME,ADDITIONAL_DATA "
        "FROM Tags WHERE TAG_ID=? AND TAG_TYPE=?",
        (tag_id, tag_type),
    ).fetchone()
    return row, True


def add_content_tag(conn, tag, node, position=0, ordered=False, tag_type=None):
    """Insert one book/tag relation unless the same relation already exists."""
    tag_type = tag_type or tag["TAG_TYPE"]
    exists = conn.execute(
        "SELECT 1 FROM ContentTag WHERE TAG_INTERNAL_ID=? AND ASSET_INTERNAL_ID=? "
        "AND TAG_TYPE=? LIMIT 1",
        (tag["TAG_INTERNAL_ID"], node["INTERNAL_ID"], tag_type),
    ).fetchone()
    if exists:
        return False
    conn.execute(
        "INSERT INTO ContentTag (TAG_INTERNAL_ID,ASSET_INTERNAL_ID,TAG_ID,ASSET_ID,"
        "SYNC_STATE,DELETE_STATE,POSITION,ADDITIONAL_DATA,ASSET_TYPE,TAG_TYPE) "
        "VALUES (?,?,?,?, 'SYNCED','',?,?,?,?)",
        (
            tag["TAG_INTERNAL_ID"],
            node["INTERNAL_ID"],
            tag["TAG_ID"],
            node["ASSET_ID"],
            position,
            json.dumps({"ordered": bool(ordered)}, separators=(",", ":")),
            node["TYPE"] or "BOOK",
            tag_type,
        ),
    )
    return True


def mark_not_downloaded(conn, file_path):
    cursor = conn.execute(
        """
        UPDATE Nodes
        SET DOWNLOAD_STATE = 'NOT_DOWNLOADED',
            ARCHIVE = 1,
            ROW_REVISION = COALESCE(ROW_REVISION, 0) + 1
        WHERE TYPE = 'BOOK'
          AND DOWNLOAD_STATE = 'DOWNLOADED'
          AND LOCATION = ?
        """,
        (file_path,),
    )
    return cursor.rowcount == 1


def sync_remote_asset_db(client, callback, source_data, backup_suffix):
    """Apply callback to a local snapshot and replace the remote asset DB.

    The caller owns connection setup, dialogs, and user-facing error reporting.
    """
    local_path = Path(tempfile.gettempdir()) / (
        "ksdk.asset." + uuid.uuid4().hex + ".db"
    )
    remote_backup = REMOTE_ASSET_DB + "." + backup_suffix + ".bk"
    remote_tmp = REMOTE_ASSET_DB + "." + backup_suffix + ".tmp"
    conn = None
    stopped = False
    try:
        client.execute(f"sqlite3 {REMOTE_ASSET_DB} \".backup '{remote_backup}'\"")
        client.download(remote_backup, local_path)
        conn = open_asset_db(local_path)
        conn.execute("BEGIN")
        stats = callback(conn, source_data)
        conn.commit()
        conn.close()
        conn = None
        if stats.get("changed", True):
            client.upload(local_path, remote_tmp)
            stopped = True
            client.execute(
                f"rm -f {REMOTE_ASSET_DB}-wal {REMOTE_ASSET_DB}-shm && "
                f"mv -f {remote_tmp} {REMOTE_ASSET_DB}"
            )
        return stats
    except Exception:
        if conn is not None:
            conn.rollback()
        if stopped:
            try:
                client.execute(
                    f"rm -f {REMOTE_ASSET_DB}-wal {REMOTE_ASSET_DB}-shm && "
                    f"cp -f {remote_backup} {REMOTE_ASSET_DB}"
                )
            except Exception:
                pass
        raise
    finally:

        if conn is not None:
            conn.close()
        try:
            local_path.unlink()
        except OSError:
            pass


# ---------------------------------------------------------------------------
# User-managed tags and series
# ---------------------------------------------------------------------------


def _nodes_from_locations(conn, file_paths, allow_empty=False):
    """Resolve absolute Kindle paths to BOOK nodes, preserving input order."""
    paths = [str(Path(path)) for path in file_paths]
    if not paths and not allow_empty:
        raise ValueError("At least one Kindle book path is required.")
    if len(set(paths)) != len(paths):
        raise ValueError("The book path list contains duplicates.")

    nodes = []
    missing = []
    for file_path in paths:
        rows = conn.execute(
            "SELECT INTERNAL_ID, ASSET_ID, TYPE, LOCATION "
            "FROM Nodes WHERE LOCATION=?",
            (file_path,),
        ).fetchall()
        if not rows:
            missing.append(file_path)
        elif len(rows) > 1:
            raise ValueError(
                f"More than one Kindle book has this LOCATION: {file_path}"
            )
        else:
            nodes.append(rows[0])

    if missing:
        raise ValueError(
            "These paths do not identify a BOOK in Nodes.LOCATION:\n"
            + "\n".join(missing)
        )
    return nodes


def _find_named_tag(conn, name, tag_type):
    """Find a tag by its visible name; fail rather than guessing on duplicates."""
    rows = conn.execute(
        "SELECT TAG_INTERNAL_ID,TAG_ID,TAG_TYPE,TAG_NAME,ADDITIONAL_DATA "
        "FROM Tags WHERE TAG_TYPE=? AND COALESCE(DELETE_STATE,'')=''",
        (tag_type,),
    ).fetchall()
    wanted = normalize(name)
    matches = [row for row in rows if normalize(tag_display_name(row)) == wanted]
    if len(matches) > 1:
        raise ValueError(f"More than one {tag_type} named {name!r} exists.")
    return matches[0] if matches else None


def _user_tag_data(name):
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
    }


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


def _refresh_tag_count(conn, tag):
    count = conn.execute(
        "SELECT COUNT(*) FROM ContentTag " "WHERE TAG_INTERNAL_ID=? AND TAG_TYPE=?",
        (tag["TAG_INTERNAL_ID"], tag["TAG_TYPE"]),
    ).fetchone()[0]
    extra = json_or(tag["ADDITIONAL_DATA"], {})
    if not isinstance(extra, dict):
        extra = {}
    if tag["TAG_TYPE"] == "SERIES":
        extra["total_member_count"] = count
    conn.execute(
        "UPDATE Tags SET CHILDREN_COUNT=?,ADDITIONAL_DATA=?,"
        "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 WHERE TAG_INTERNAL_ID=?",
        (
            count,
            json.dumps(extra, ensure_ascii=False, separators=(",", ":")),
            tag["TAG_INTERNAL_ID"],
        ),
    )


def _create_tag_in_db(conn, tag_name, list_of_paths_of_books):
    name = str(tag_name or "").strip()
    if not name:
        raise ValueError("tag_name cannot be empty.")
    nodes = _nodes_from_locations(conn, list_of_paths_of_books)
    tag = _find_named_tag(conn, name, "USER_DEFINED_TAG")
    created = False
    if tag is None:
        tag, created = ensure_tag(
            conn, str(uuid.uuid4()), name, "USER_DEFINED_TAG", _user_tag_data(name)
        )
    added = sum(
        add_content_tag(conn, tag, node, ordered=False, tag_type="USER_DEFINED_TAG")
        for node in nodes
    )
    _refresh_tag_count(conn, tag)
    return {"changed": bool(created or added), "created": created, "added": added}


def _create_serie_in_db(conn, serie_name, list_of_paths_of_books):
    name = str(serie_name or "").strip()
    if not name:
        raise ValueError("serie_name cannot be empty.")
    nodes = _nodes_from_locations(conn, list_of_paths_of_books)
    tag = _find_named_tag(conn, name, "SERIES")
    created = False
    if tag is None:
        tag, created = ensure_tag(
            conn,
            _series_tag_id(name),
            name,
            "SERIES",
            _series_tag_data(name, len(nodes)),
        )

    added = 0
    updated = 0
    for position, node in enumerate(nodes):
        old = conn.execute(
            "SELECT POSITION FROM ContentTag "
            "WHERE TAG_INTERNAL_ID=? AND ASSET_INTERNAL_ID=? AND TAG_TYPE='SERIES'",
            (tag["TAG_INTERNAL_ID"], node["INTERNAL_ID"]),
        ).fetchone()
        if old is None:
            added += int(
                add_content_tag(
                    conn, tag, node, position=position, ordered=True, tag_type="SERIES"
                )
            )
        elif float(old["POSITION"] or 0) != float(position):
            conn.execute(
                "UPDATE ContentTag SET POSITION=?,ADDITIONAL_DATA='{\"ordered\":true}',"
                "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 "
                "WHERE TAG_INTERNAL_ID=? AND ASSET_INTERNAL_ID=? AND TAG_TYPE='SERIES'",
                (position, tag["TAG_INTERNAL_ID"], node["INTERNAL_ID"]),
            )
            updated += 1

    _refresh_tag_count(conn, tag)
    if len(nodes) >= 2:
        conn.execute(
            "UPDATE Nodes SET VISIBILITY_WITH_GROUPING="
            "COALESCE(VISIBILITY_WITH_GROUPING,0)|1, "
            "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 "
            "WHERE INTERNAL_ID IN (SELECT ASSET_INTERNAL_ID FROM ContentTag "
            "WHERE TAG_INTERNAL_ID=? AND TAG_TYPE='SERIES')",
            (tag["TAG_INTERNAL_ID"],),
        )
    return {
        "changed": bool(created or added or updated),
        "created": created,
        "added": added,
        "updated": updated,
    }


def _remove_named_tag_in_db(conn, name, tag_type):
    tag = _find_named_tag(conn, name, tag_type)
    if tag is None:
        return {"changed": False, "removed": False}

    # Remove only membership rows and the tag record. Nodes (the books) remain.
    conn.execute(
        "DELETE FROM ContentTag WHERE TAG_INTERNAL_ID=? AND TAG_TYPE=?",
        (tag["TAG_INTERNAL_ID"], tag_type),
    )
    conn.execute(
        "DELETE FROM Tags WHERE TAG_INTERNAL_ID=? AND TAG_TYPE=?",
        (tag["TAG_INTERNAL_ID"], tag_type),
    )

    if tag_type == "SERIES":
        # Clear the grouping bit only for books that no longer belong to any series.
        conn.execute(
            "UPDATE Nodes SET VISIBILITY_WITH_GROUPING="
            "(COALESCE(VISIBILITY_WITH_GROUPING,0)&~1), "
            "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 "
            "WHERE (COALESCE(VISIBILITY_WITH_GROUPING,0)&1)!=0 "
            "AND NOT EXISTS (SELECT 1 FROM ContentTag ct "
            "WHERE ct.ASSET_INTERNAL_ID=Nodes.INTERNAL_ID AND ct.TAG_TYPE='SERIES')"
        )
    return {"changed": True, "removed": True}


def _remove_tag_in_db(conn, tag_name):
    return _remove_named_tag_in_db(conn, tag_name, "USER_DEFINED_TAG")


def _remove_serie_in_db(conn, serie_name):
    return _remove_named_tag_in_db(conn, serie_name, "SERIES")


def _run_asset_db_operation(
    client, callback, source_data=None, backup_suffix="tag_ops"
):
    """Run one DB operation against the Kindle using the existing safe sync path."""
    return sync_remote_asset_db(
        client=client,
        callback=lambda conn, _unused: callback(conn),
        source_data=source_data,
        backup_suffix=backup_suffix,
    )


def create_tag(client, tag_name, list_of_paths_of_books):
    """Create/reuse a Kindle user tag and attach books identified by absolute paths."""
    return _run_asset_db_operation(
        client,
        lambda conn: _create_tag_in_db(conn, tag_name, list_of_paths_of_books),
        backup_suffix="create_tag",
    )


def create_serie(client, serie_name, list_of_paths_of_books):
    """Create/reuse a Kindle series; input order defines the series order."""
    return _run_asset_db_operation(
        client,
        lambda conn: _create_serie_in_db(conn, serie_name, list_of_paths_of_books),
        backup_suffix="create_serie",
    )


def remove_tag(client, tag_name):
    """Remove a user tag and its memberships without deleting any books."""
    return _run_asset_db_operation(
        client,
        lambda conn: _remove_tag_in_db(conn, tag_name),
        backup_suffix="remove_tag",
    )


def remove_serie(client, serie_name):
    """Remove a series and its memberships without deleting any books."""
    return _run_asset_db_operation(
        client,
        lambda conn: _remove_serie_in_db(conn, serie_name),
        backup_suffix="remove_serie",
    )


# ---------------------------------------------------------------------------
# Rename, query, and exact series membership operations
# ---------------------------------------------------------------------------


def _metadata_with_name(tag, name):
    """Return updated Kindle title metadata while preserving unrelated fields."""
    extra = json_or(tag["ADDITIONAL_DATA"], {})
    if not isinstance(extra, dict):
        extra = {}
    extra = dict(extra)
    extra["title"] = name
    extra["titles"] = [
        {
            "display": name,
            "collation": name,
            "language": "en",
            "pronunciation": name,
        }
    ]
    if tag["TAG_TYPE"] == "SERIES":
        extra["title_pronunciation"] = name
    return extra


def _rename_named_tag_in_db(conn, old_name, new_name, tag_type):
    new_name = str(new_name or "").strip()
    if not new_name:
        raise ValueError("The new name cannot be empty.")
    tag = _find_named_tag(conn, old_name, tag_type)
    if tag is None:
        raise ValueError(f"{tag_type} {old_name!r} does not exist.")

    duplicate = _find_named_tag(conn, new_name, tag_type)
    if duplicate is not None and duplicate["TAG_INTERNAL_ID"] != tag["TAG_INTERNAL_ID"]:
        raise ValueError(f"A {tag_type} named {new_name!r} already exists.")

    old_id = tag["TAG_ID"]
    new_id = _series_tag_id(new_name) if tag_type == "SERIES" else old_id
    if new_id != old_id:
        id_collision = conn.execute(
            "SELECT 1 FROM Tags WHERE TAG_ID=? AND TAG_TYPE=? "
            "AND TAG_INTERNAL_ID<>? AND COALESCE(DELETE_STATE,'')=''",
            (new_id, tag_type, tag["TAG_INTERNAL_ID"]),
        ).fetchone()
        if id_collision:
            raise ValueError(
                f"The generated Kindle ID for {new_name!r} is already in use."
            )
    extra = _metadata_with_name(tag, new_name)

    conn.execute(
        "UPDATE Tags SET TAG_NAME=?, TAG_ID=?, ADDITIONAL_DATA=?, "
        "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 WHERE TAG_INTERNAL_ID=?",
        (
            new_name,
            new_id,
            json.dumps(extra, ensure_ascii=False, separators=(",", ":")),
            tag["TAG_INTERNAL_ID"],
        ),
    )
    if new_id != old_id:
        conn.execute(
            "UPDATE ContentTag SET TAG_ID=? WHERE TAG_INTERNAL_ID=? AND TAG_TYPE=?",
            (new_id, tag["TAG_INTERNAL_ID"], tag_type),
        )
    return {
        "changed": old_name != new_name or old_id != new_id,
        "renamed": True,
        "old_name": old_name,
        "new_name": new_name,
    }


def _rename_tag_in_db(conn, old_name, new_name):
    return _rename_named_tag_in_db(conn, old_name, new_name, "USER_DEFINED_TAG")


def _rename_serie_in_db(conn, old_name, new_name):
    return _rename_named_tag_in_db(conn, old_name, new_name, "SERIES")


def _get_tags_in_db(conn, tag_type):
    rows = conn.execute(
        "SELECT TAG_INTERNAL_ID,TAG_ID,TAG_TYPE,TAG_NAME,ADDITIONAL_DATA,"
        "CHILDREN_COUNT FROM Tags "
        "WHERE TAG_TYPE=? AND COALESCE(DELETE_STATE,'')='' "
        "ORDER BY TAG_NAME COLLATE NOCASE",
        (tag_type,),
    ).fetchall()
    result = []
    for tag in rows:
        memberships = conn.execute(
            "SELECT n.INTERNAL_ID,n.ASSET_ID,n.TITLE,n.LOCATION,ct.POSITION "
            "FROM ContentTag ct JOIN Nodes n "
            "ON n.INTERNAL_ID=ct.ASSET_INTERNAL_ID "
            "WHERE ct.TAG_INTERNAL_ID=? AND ct.TAG_TYPE=? "
            "ORDER BY ct.POSITION,n.TITLE COLLATE NOCASE",
            (tag["TAG_INTERNAL_ID"], tag_type),
        ).fetchall()
        result.append(
            {
                "name": tag_display_name(tag),
                "tag_id": tag["TAG_ID"],
                "tag_internal_id": tag["TAG_INTERNAL_ID"],
                "tag_type": tag["TAG_TYPE"],
                "children_count": tag["CHILDREN_COUNT"],
                "books": [dict(book) for book in memberships],
            }
        )
    return result


def _get_tags_callback(conn):
    return {"changed": False, "items": _get_tags_in_db(conn, "USER_DEFINED_TAG")}


def _get_series_callback(conn):
    return {"changed": False, "items": _get_tags_in_db(conn, "SERIES")}


def _recompute_grouping_flags(conn, internal_ids):
    """Set the grouping bit only for books in a series with at least two books."""
    for internal_id in internal_ids:
        grouped = (
            conn.execute(
                "SELECT 1 FROM ContentTag ct "
                "WHERE ct.ASSET_INTERNAL_ID=? AND ct.TAG_TYPE='SERIES' "
                "GROUP BY ct.TAG_INTERNAL_ID HAVING COUNT(*)>=2 LIMIT 1",
                (internal_id,),
            ).fetchone()
            is not None
        )
        row = conn.execute(
            "SELECT VISIBILITY_WITH_GROUPING FROM Nodes WHERE INTERNAL_ID=?",
            (internal_id,),
        ).fetchone()
        if row is None:
            continue
        current = int(row["VISIBILITY_WITH_GROUPING"] or 0)
        updated = (current | 1) if grouped else (current & ~1)
        if updated != current:
            conn.execute(
                "UPDATE Nodes SET VISIBILITY_WITH_GROUPING=?, "
                "ROW_REVISION=COALESCE(ROW_REVISION,0)+1 WHERE INTERNAL_ID=?",
                (updated, internal_id),
            )


def _set_serie_books_in_db(conn, serie_name, list_of_paths_of_books):
    name = str(serie_name or "").strip()
    if not name:
        raise ValueError("serie_name cannot be empty.")
    nodes = _nodes_from_locations(conn, list_of_paths_of_books, allow_empty=True)
    tag = _find_named_tag(conn, name, "SERIES")
    if tag is None and not nodes:
        raise ValueError("Cannot create a new empty series.")
    if tag is None:
        tag, _created = ensure_tag(
            conn,
            _series_tag_id(name),
            name,
            "SERIES",
            _series_tag_data(name, len(nodes)),
        )

    old_rows = conn.execute(
        "SELECT ASSET_INTERNAL_ID FROM ContentTag "
        "WHERE TAG_INTERNAL_ID=? AND TAG_TYPE='SERIES'",
        (tag["TAG_INTERNAL_ID"],),
    ).fetchall()
    affected = {row["ASSET_INTERNAL_ID"] for row in old_rows}
    affected.update(node["INTERNAL_ID"] for node in nodes)

    desired_ids = {node["INTERNAL_ID"] for node in nodes}
    current_ids = {row["ASSET_INTERNAL_ID"] for row in old_rows}
    removed = current_ids - desired_ids
    if removed:
        placeholders = ",".join("?" for _ in removed)
        conn.execute(
            f"DELETE FROM ContentTag WHERE TAG_INTERNAL_ID=? "
            f"AND TAG_TYPE='SERIES' AND ASSET_INTERNAL_ID IN ({placeholders})",
            [tag["TAG_INTERNAL_ID"], *removed],
        )

    added = 0
    reordered = 0
    for position, node in enumerate(nodes):
        relation = conn.execute(
            "SELECT POSITION FROM ContentTag WHERE TAG_INTERNAL_ID=? "
            "AND ASSET_INTERNAL_ID=? AND TAG_TYPE='SERIES'",
            (tag["TAG_INTERNAL_ID"], node["INTERNAL_ID"]),
        ).fetchone()
        if relation is None:
            add_content_tag(
                conn, tag, node, position=position, ordered=True, tag_type="SERIES"
            )
            added += 1
        else:
            old_position = relation["POSITION"]
            if old_position is None or float(old_position) != float(position):
                conn.execute(
                    "UPDATE ContentTag SET POSITION=?, "
                    "ADDITIONAL_DATA='{\"ordered\":true}' "
                    "WHERE TAG_INTERNAL_ID=? AND ASSET_INTERNAL_ID=? "
                    "AND TAG_TYPE='SERIES'",
                    (position, tag["TAG_INTERNAL_ID"], node["INTERNAL_ID"]),
                )
                reordered += 1
            else:
                # Ensure series relations are explicitly marked as ordered.
                extra = conn.execute(
                    "SELECT ADDITIONAL_DATA FROM ContentTag "
                    "WHERE TAG_INTERNAL_ID=? AND ASSET_INTERNAL_ID=? "
                    "AND TAG_TYPE='SERIES'",
                    (tag["TAG_INTERNAL_ID"], node["INTERNAL_ID"]),
                ).fetchone()
                if json_or(extra["ADDITIONAL_DATA"], {}).get("ordered") is not True:
                    conn.execute(
                        "UPDATE ContentTag SET ADDITIONAL_DATA='{\"ordered\":true}' "
                        "WHERE TAG_INTERNAL_ID=? AND ASSET_INTERNAL_ID=? "
                        "AND TAG_TYPE='SERIES'",
                        (tag["TAG_INTERNAL_ID"], node["INTERNAL_ID"]),
                    )
                    reordered += 1

    _refresh_tag_count(conn, tag)
    _recompute_grouping_flags(conn, affected)
    return {
        "changed": bool(
            added or reordered or removed or tag["TAG_INTERNAL_ID"] is None
        ),
        "added": added,
        "removed": len(removed),
        "reordered": reordered,
        "total": len(nodes),
    }


def rename_tag(client, old_name, new_name):
    """Rename a user-defined tag without changing its book memberships."""
    return _run_asset_db_operation(
        client,
        lambda conn: _rename_tag_in_db(conn, old_name, new_name),
        backup_suffix="rename_tag",
    )


def rename_serie(client, old_name, new_name):
    """Rename a series and update its Kindle series identifier."""
    return _run_asset_db_operation(
        client,
        lambda conn: _rename_serie_in_db(conn, old_name, new_name),
        backup_suffix="rename_serie",
    )


def get_tags(client):
    """Return user-defined tags and their associated books from a remote snapshot."""
    result = _run_asset_db_operation(
        client,
        _get_tags_callback,
        backup_suffix="get_tags",
    )
    return result["items"]


def get_series(client):
    """Return series and their books in series order from a remote snapshot."""
    result = _run_asset_db_operation(
        client,
        _get_series_callback,
        backup_suffix="get_series",
    )
    return result["items"]


def set_serie_books(client, serie_name, list_of_paths_of_books):
    """Replace a series' membership and order with exactly the supplied paths."""
    return _run_asset_db_operation(
        client,
        lambda conn: _set_serie_books_in_db(conn, serie_name, list_of_paths_of_books),
        backup_suffix="set_serie_books",
    )


class BookIndex:
    """Index Kindle book nodes and match external book metadata to them."""

    def __init__(self, conn):
        self.nodes = {}
        self.by_identifier = {}
        self.by_title = {}
        rows = conn.execute(
            "SELECT INTERNAL_ID,ASSET_ID,ASIN,TITLE,TITLE_COLLATION,ADDITIONAL_DATA,TYPE "
            "FROM Nodes WHERE TYPE='BOOK' AND ASSET_ID LIKE '%!!EBOK'"
        )
        for row in rows:
            asset_id = row["ASSET_ID"]
            self.nodes[asset_id] = row
            asin = row["ASIN"] or asset_id.rsplit("!!", 1)[0]
            for value in (asset_id, asset_id.rsplit("!!", 1)[0], asin):
                key = normalize(value)
                if key:
                    self.by_identifier.setdefault(key, set()).add(asset_id)
            titles = {row["TITLE"], row["TITLE_COLLATION"]}
            extra = json_or(row["ADDITIONAL_DATA"], {})
            if isinstance(extra, dict):
                titles.update(
                    extra.get(key)
                    for key in ("title", "title_collation", "titleCollation")
                )
                for item in extra.get("titles", []) or []:
                    if isinstance(item, dict):
                        titles.update(
                            item.get(key) for key in ("display", "collation", "title")
                        )
            for title in titles:
                key = normalize(title)
                if key:
                    self.by_title.setdefault(key, set()).add(asset_id)

    def match(self, title, identifiers=None):
        matches = set()
        for identifier in _book_identifiers(identifiers):
            matches.update(self.by_identifier.get(identifier, ()))
        if len(matches) > 1:
            raise ValueError(f"Ambiguous identifier match for book: {title}")
        if matches:
            return self.nodes[next(iter(matches))]
        matches = self.by_title.get(normalize(title), set())
        if len(matches) > 1:
            raise ValueError(f"Ambiguous title match: {title}")
        return self.nodes[next(iter(matches))] if matches else None
