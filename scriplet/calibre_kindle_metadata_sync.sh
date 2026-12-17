#!/bin/sh
# Name: Synchronize series and tags
# Author: Dunderlab
# Icon: data:image/png;base64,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
# UseHooks
# DontUseFBInk

# Reads Calibre's metadata.calibre file already copied to Kindle storage and
# applies its series and tags to ksdk.asset.db. Requires bash and sqlite3.
set -euo pipefail

readonly METADATA_PATH="${METADATA_PATH:-/mnt/us/metadata.calibre}"
readonly ASSET_DB_PATH="${ASSET_DB_PATH:-/var/local/ksdk.asset.db}"
readonly BACKUP_DIR="${BACKUP_DIR:-/mnt/us/CalibreKindleSyncBackups}"
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

# Applying is the normal behavior; --dry performs the same work on a copy only.
APPLY_CHANGES=1
case "${1:-}" in
    '') ;;
    --dry) APPLY_CHANGES=0 ;;
    -h|--help)
        printf 'Usage: %s [--dry]\n' "$0"
        printf 'Changes are applied by default; --dry only validates a copy.\n'
        exit 0
        ;;
    *) fail "Unknown option: $1 (use --help)" ;;
esac
WORK_DB_PATH=
BACKUP_DB_PATH=
BACKUP_TMP_PATH=
ICU_INDEX_SQL=
ICU_INDEX_COUNT=0
KINDLE_SERVICES='stored webreader kfxreader kfxview todo tmd rcm archive scanner otav3 otaupd'
KINDLE_SERVICES_STOPPED=0
AWESOME_PAUSED=0
VOLUMD_PAUSED=0

cleanup() {
    [[ -z "$WORK_DB_PATH" ]] || rm -f -- "$WORK_DB_PATH"
    [[ -z "$BACKUP_TMP_PATH" ]] || rm -f -- "$BACKUP_TMP_PATH"
    resume_kindle_services
}

pause_kindle_services() {
    printf 'Pausing Kindle framework services...\n'
    if killall -STOP awesome >/dev/null 2>&1; then AWESOME_PAUSED=1; fi

    KINDLE_SERVICES_STOPPED=1
    for service in $KINDLE_SERVICES; do
        stop "$service" >/dev/null 2>&1 || true
    done

    if killall -STOP volumd >/dev/null 2>&1; then VOLUMD_PAUSED=1; fi
    sleep 1
}

resume_kindle_services() {
    if [[ "$VOLUMD_PAUSED" -eq 1 ]]; then
        killall -CONT volumd >/dev/null 2>&1 || printf 'Warning: could not resume volumd.\n' >&2
        VOLUMD_PAUSED=0
    fi

    if [[ "$KINDLE_SERVICES_STOPPED" -eq 1 ]]; then
        for service in $KINDLE_SERVICES; do
            start "$service" >/dev/null 2>&1 || printf 'Warning: could not start service %s.\n' "$service" >&2
        done
        KINDLE_SERVICES_STOPPED=0
    fi

    if [[ "$AWESOME_PAUSED" -eq 1 ]]; then
        killall -CONT awesome >/dev/null 2>&1 || printf 'Warning: could not resume awesome.\n' >&2
        AWESOME_PAUSED=0
    fi
}
trap cleanup EXIT

synchronize() {
[[ -r "$METADATA_PATH" ]] || fail "Cannot read $METADATA_PATH"
[[ -w "$ASSET_DB_PATH" ]] || fail "Cannot write to $ASSET_DB_PATH"
command -v sqlite3 >/dev/null 2>&1 || fail 'sqlite3 was not found.'
command -v stat >/dev/null 2>&1 || fail 'stat was not found.'

# Validate the input and required SQLite JSON functions before touching assets.
[[ "$(sqlite3 -batch -bail -noheader :memory: "SELECT json_valid(readfile('$METADATA_PATH'));")" == 1 ]] \
    || fail 'metadata.calibre is invalid JSON, or sqlite3 lacks JSON/readfile support.'

WORK_DB_PATH="${ASSET_DB_PATH}.work.$$"
mkdir -p -- "$BACKUP_DIR" || fail "Could not create backup directory: $BACKUP_DIR"
[[ -w "$BACKUP_DIR" ]] || fail "Backup directory is not writable: $BACKUP_DIR"

# Move dated backups from earlier script versions into the dedicated folder.
for old_backup in "${ASSET_DB_PATH}".bak.[0-9]*; do
    [[ -f "$old_backup" ]] || continue
    mv -- "$old_backup" "$BACKUP_DIR/$(basename "$old_backup")" \
        || fail "Could not move old backup into $BACKUP_DIR: $old_backup"
done

backup_name="$(basename "$ASSET_DB_PATH").bak.$(date +%Y%m%d%H%M%S).$$"
BACKUP_DB_PATH="$BACKUP_DIR/$backup_name"
BACKUP_TMP_PATH="${ASSET_DB_PATH}.backup-tmp.$$"
sqlite3 -batch -bail "$ASSET_DB_PATH" ".backup '$WORK_DB_PATH'" || fail 'Could not create the working copy.'
sqlite3 -batch -bail "$ASSET_DB_PATH" ".backup '$BACKUP_TMP_PATH'" || fail 'Could not create the backup.'
mv -f -- "$BACKUP_TMP_PATH" "$BACKUP_DB_PATH" || fail 'Could not install the new backup.'
BACKUP_TMP_PATH=
# Retain dated backups for five days. The pattern only matches this database's backups.
find "$BACKUP_DIR" -maxdepth 1 -type f \
    -name "$(basename "$ASSET_DB_PATH").bak.[0-9]*" -mtime +5 \
    -exec rm -f -- {} \; || fail "Could not prune expired backups in $BACKUP_DIR"
original_mode=$(stat -c '%a' "$ASSET_DB_PATH") || fail 'Could not read the database permissions.'
chmod "$original_mode" "$WORK_DB_PATH" || fail 'Could not preserve the database permissions.'

# The host sqlite3 does not know Kindle's ICU collation. Work on a staged copy,
# temporarily removing those schema references and restoring them before swap.
ICU_INDEX_SQL=$(sqlite3 -batch -bail -noheader "$WORK_DB_PATH" \
	"SELECT sql || ';' FROM sqlite_master WHERE type='index' AND name IN ('TITLE_COLLATION_index','AUTHORS_COLLATION_index','TAGS_TITLE_COLLATION_index','TAGS_AUTHORS_COLLATION_index') AND sql IS NOT NULL ORDER BY name;") || fail 'Could not read the ICU index definitions.'
ICU_INDEX_COUNT=$(sqlite3 -batch -bail -noheader "$WORK_DB_PATH" \
    "SELECT COUNT(*) FROM sqlite_master WHERE type='index' AND name IN ('TITLE_COLLATION_index','AUTHORS_COLLATION_index','TAGS_TITLE_COLLATION_index','TAGS_AUTHORS_COLLATION_index');") || fail 'Could not count the ICU indexes.'
version=$(sqlite3 -batch -bail -noheader "$WORK_DB_PATH" 'PRAGMA schema_version;') || fail 'Could not read schema_version.'
version=$((version + 1))
sqlite3 -batch -bail "$WORK_DB_PATH" <<SQL || fail 'Could not prepare the SQLite copy.'
.dbconfig defensive off
DROP INDEX IF EXISTS TITLE_COLLATION_index;
DROP INDEX IF EXISTS AUTHORS_COLLATION_index;
DROP INDEX IF EXISTS TAGS_TITLE_COLLATION_index;
DROP INDEX IF EXISTS TAGS_AUTHORS_COLLATION_index;
PRAGMA writable_schema=ON;
UPDATE sqlite_master SET sql=replace(sql, ' COLLATE icu', '')
WHERE type='table' AND name IN ('Nodes','Tags');
PRAGMA writable_schema=OFF;
PRAGMA schema_version=$version;
SQL

# JSON is parsed by SQLite's JSON functions, keeping the script itself in Bash
# and avoiding a Python/jq runtime on the Kindle.
metadata_sql_path=${METADATA_PATH//\'/\'\'}
sqlite3 -batch -bail "$WORK_DB_PATH" <<SQL || fail 'Synchronization failed; the original database is unchanged.'
BEGIN IMMEDIATE;
CREATE TEMP TABLE cb AS
SELECT CAST(key AS INTEGER) AS book_no,
       COALESCE(json_extract(value,'$.title'),'') AS title,
       COALESCE(json_extract(value,'$.series'),'') AS series,
       COALESCE(json_extract(value,'$.series_index'),1) AS series_index,
       COALESCE(json_extract(value,'$.tags'),'[]') AS tags,
       COALESCE(json_extract(value,'$.identifiers'),'{}') AS identifiers,
       COALESCE(json_extract(value,'$.lpath'),'') AS lpath
FROM json_each(readfile('$metadata_sql_path'))
WHERE json_type(value)='object';

-- Match the same way as the Calibre plugin: identifier first, then title.
-- Kindle ASINs are commonly present as mobi-asin in the Calibre export.
CREATE TEMP TABLE cm AS
WITH id_hits AS (
 SELECT DISTINCT cb.book_no, n.INTERNAL_ID, n.ASSET_ID
 FROM cb JOIN json_each(cb.identifiers) i
 JOIN Nodes n ON n.TYPE='BOOK' AND n.ASSET_ID LIKE '%!!EBOK'
 WHERE lower(COALESCE(n.ASIN,''))=lower(CAST(i.value AS TEXT))
    OR lower(n.ASSET_ID)=lower(CAST(i.value AS TEXT))
    OR lower(substr(n.ASSET_ID,1,instr(n.ASSET_ID,'!!')-1))=lower(CAST(i.value AS TEXT))
), path_hits AS (
 SELECT DISTINCT cb.book_no,n.INTERNAL_ID,n.ASSET_ID
 FROM cb JOIN Nodes n ON n.TYPE='BOOK' AND n.ASSET_ID LIKE '%!!EBOK'
 WHERE trim(cb.lpath)<>''
   AND lower(substr(n.LOCATION, -length(cb.lpath)))=lower(cb.lpath)
   AND (length(n.LOCATION)=length(cb.lpath)
        OR substr(n.LOCATION,length(n.LOCATION)-length(cb.lpath),1)='/')
), title_hits AS (
 SELECT DISTINCT cb.book_no, n.INTERNAL_ID, n.ASSET_ID
 FROM cb JOIN Nodes n ON n.TYPE='BOOK' AND n.ASSET_ID LIKE '%!!EBOK'
 WHERE lower(trim(COALESCE(n.TITLE,'')))=lower(trim(cb.title))
    OR lower(trim(COALESCE(n.TITLE_COLLATION,'')))=lower(trim(cb.title))
), chosen AS (
 SELECT book_no, INTERNAL_ID, ASSET_ID FROM id_hits
 UNION
 SELECT p.book_no,p.INTERNAL_ID,p.ASSET_ID FROM path_hits p
 WHERE NOT EXISTS (SELECT 1 FROM id_hits i WHERE i.book_no=p.book_no)
 UNION
 SELECT t.book_no,t.INTERNAL_ID,t.ASSET_ID FROM title_hits t
 WHERE NOT EXISTS (SELECT 1 FROM id_hits i WHERE i.book_no=t.book_no)
   AND NOT EXISTS (SELECT 1 FROM path_hits p WHERE p.book_no=t.book_no)
)
SELECT book_no, min(INTERNAL_ID) AS INTERNAL_ID, min(ASSET_ID) AS ASSET_ID,
       count(*) AS matches
FROM chosen GROUP BY book_no;

CREATE TEMP TABLE matched AS
SELECT cb.*, cm.INTERNAL_ID, cm.ASSET_ID, cm.matches,
       COALESCE(n.TYPE,'BOOK') AS asset_type,
       COALESCE(n.THUMBNAIL,'') AS thumbnail,
       COALESCE(n.AUTHORS_COLLATION,'') AS authors,
       COALESCE(json_extract(n.ADDITIONAL_DATA,'$.credit'),'') AS credit,
       COALESCE(json_extract(n.ADDITIONAL_DATA,'$.credits'),'[]') AS credits
FROM cb JOIN cm USING(book_no) JOIN Nodes n USING(INTERNAL_ID)
WHERE cm.matches=1;

CREATE TEMP TABLE series_groups AS
SELECT series AS name FROM matched WHERE trim(series)<>'' GROUP BY series;
CREATE TEMP TABLE tag_groups AS
SELECT trim(j.value) AS name FROM matched, json_each(matched.tags) j
WHERE trim(CAST(j.value AS TEXT))<>'' GROUP BY trim(CAST(j.value AS TEXT));

-- Add or update series and exact matched memberships. Existing series removals
-- are skipped for a series if any Calibre member could not be matched uniquely.
INSERT OR IGNORE INTO Tags(TAG_ID,TAG_TYPE,TAG_NAME,SYNC_STATE,DELETE_STATE,ADDITIONAL_DATA,ROW_REVISION)
SELECT 'SL-'||replace(replace(upper(name),' ','-'),'''','')||'!!series','SERIES',name,'SYNCED','',
       json_object('title',name,'titles',json_array(json_object('display',name,'collation',name,'language','en','pronunciation',name)),
       'credit','','credits',json('[]'),'total_member_count',0,'title_pronunciation',name,
       'thumbnail_location','','cover_aspect_ratio',0,'sync_counter',0),1
FROM series_groups;

INSERT OR IGNORE INTO ContentTag(TAG_INTERNAL_ID,ASSET_INTERNAL_ID,TAG_ID,ASSET_ID,SYNC_STATE,DELETE_STATE,POSITION,ADDITIONAL_DATA,ASSET_TYPE,TAG_TYPE)
SELECT t.TAG_INTERNAL_ID,m.INTERNAL_ID,t.TAG_ID,m.ASSET_ID,'SYNCED','',CAST(m.series_index-1 AS REAL),'{"ordered":true}',m.asset_type,'SERIES'
FROM matched m JOIN Tags t ON t.TAG_TYPE='SERIES' AND t.TAG_ID='SL-'||replace(replace(upper(m.series),' ','-'),'''','')||'!!series'
WHERE trim(m.series)<>'' AND m.matches=1
ON CONFLICT(TAG_INTERNAL_ID,ASSET_INTERNAL_ID) DO UPDATE SET
 TAG_ID=excluded.TAG_ID, ASSET_ID=excluded.ASSET_ID, SYNC_STATE='SYNCED', DELETE_STATE='',
 POSITION=excluded.POSITION, ADDITIONAL_DATA=excluded.ADDITIONAL_DATA, ASSET_TYPE=excluded.ASSET_TYPE, TAG_TYPE='SERIES';

-- Delete only stale series members when every Calibre book in that series is matched.
DELETE FROM ContentTag
WHERE TAG_TYPE='SERIES' AND TAG_INTERNAL_ID IN (
 SELECT t.TAG_INTERNAL_ID FROM Tags t JOIN series_groups g
 ON t.TAG_TYPE='SERIES' AND t.TAG_ID='SL-'||replace(replace(upper(g.name),' ','-'),'''','')||'!!series'
)
AND ASSET_INTERNAL_ID NOT IN (
 SELECT m.INTERNAL_ID FROM matched m JOIN Tags t ON t.TAG_TYPE='SERIES'
 AND t.TAG_ID='SL-'||replace(replace(upper(m.series),' ','-'),'''','')||'!!series'
)
AND NOT EXISTS (
 SELECT 1 FROM cb c LEFT JOIN cm x USING(book_no)
 WHERE c.series=(SELECT g.name FROM series_groups g JOIN Tags t ON t.TAG_TYPE='SERIES'
 AND t.TAG_ID='SL-'||replace(replace(upper(g.name),' ','-'),'''','')||'!!series'
 WHERE t.TAG_INTERNAL_ID=ContentTag.TAG_INTERNAL_ID LIMIT 1)
 AND (x.book_no IS NULL OR x.matches<>1)
);

UPDATE Tags SET CHILDREN_COUNT=(SELECT count(*) FROM ContentTag c WHERE c.TAG_INTERNAL_ID=Tags.TAG_INTERNAL_ID),
 ADDITIONAL_DATA=json_set(COALESCE(ADDITIONAL_DATA,'{}'),'$.total_member_count',
 (SELECT count(*) FROM ContentTag c WHERE c.TAG_INTERNAL_ID=Tags.TAG_INTERNAL_ID)),
 ROW_REVISION=COALESCE(ROW_REVISION,0)+1
WHERE TAG_TYPE='SERIES' AND TAG_ID IN (SELECT 'SL-'||replace(replace(upper(name),' ','-'),'''','')||'!!series' FROM series_groups);

-- Calibre tags are additive: create missing Kindle user tags and retain all
-- existing Kindle-side memberships.
INSERT OR IGNORE INTO Tags(TAG_ID,TAG_TYPE,TAG_NAME,SYNC_STATE,DELETE_STATE,ADDITIONAL_DATA,ROW_REVISION)
SELECT lower(hex(randomblob(4)))||'-'||lower(hex(randomblob(2)))||'-4'||substr(lower(hex(randomblob(2))),2)||'-'||substr('89ab',(random()&3)+1,1)||substr(lower(hex(randomblob(2))),2)||'-'||lower(hex(randomblob(6))),
 'USER_DEFINED_TAG',g.name,'SYNCED','',json_object('title',g.name,'titles',json_array(json_object('display',g.name,'collation',g.name,'language','en','pronunciation',g.name)),'credit','','credits',json('[]')),1
FROM tag_groups g WHERE NOT EXISTS (SELECT 1 FROM Tags t WHERE t.TAG_TYPE='USER_DEFINED_TAG'
 AND lower(trim(COALESCE(t.TAG_NAME,json_extract(t.ADDITIONAL_DATA,'$.title'),'')))=lower(trim(g.name))
 AND COALESCE(t.DELETE_STATE,'')='');

INSERT OR IGNORE INTO ContentTag(TAG_INTERNAL_ID,ASSET_INTERNAL_ID,TAG_ID,ASSET_ID,SYNC_STATE,DELETE_STATE,POSITION,ADDITIONAL_DATA,ASSET_TYPE,TAG_TYPE)
SELECT t.TAG_INTERNAL_ID,m.INTERNAL_ID,t.TAG_ID,m.ASSET_ID,'SYNCED','',0,'{"ordered":false}',m.asset_type,'USER_DEFINED_TAG'
FROM matched m, json_each(m.tags) j JOIN Tags t ON t.TAG_TYPE='USER_DEFINED_TAG'
 AND lower(trim(COALESCE(t.TAG_NAME,json_extract(t.ADDITIONAL_DATA,'$.title'),'')))=lower(trim(CAST(j.value AS TEXT)))
WHERE trim(CAST(j.value AS TEXT))<>'' AND m.matches=1;

UPDATE Nodes SET VISIBILITY_WITH_GROUPING=COALESCE(VISIBILITY_WITH_GROUPING,0)|1,
 ROW_REVISION=COALESCE(ROW_REVISION,0)+1
WHERE INTERNAL_ID IN (SELECT ASSET_INTERNAL_ID FROM ContentTag WHERE TAG_TYPE='SERIES'
 GROUP BY TAG_INTERNAL_ID HAVING count(*)>=2) AND (COALESCE(VISIBILITY_WITH_GROUPING,0)&1)=0;
SELECT 'Calibre books: '||count(*) FROM cb;
SELECT 'Matched uniquely: '||count(*) FROM matched;
SELECT 'Unmatched or ambiguous: '||count(*) FROM cb c LEFT JOIN cm USING(book_no) WHERE cm.book_no IS NULL OR cm.matches<>1;
SELECT 'Series in matched books: '||count(*) FROM series_groups;
SELECT 'Tags in matched books: '||count(*) FROM tag_groups;
SELECT CASE WHEN cm.book_no IS NULL THEN 'UNMATCHED' ELSE 'AMBIGUOUS' END
       ||' | '||COALESCE(c.title,'')||' | '||COALESCE(c.lpath,'')
FROM cb c LEFT JOIN cm USING(book_no)
WHERE cm.book_no IS NULL OR cm.matches<>1
ORDER BY c.title,c.lpath;
COMMIT;
SQL

check_result=$(sqlite3 -batch -bail -noheader "$WORK_DB_PATH" 'PRAGMA quick_check;') \
    || fail 'SQLite quick_check failed on the modified copy.'
[[ "$check_result" == 'ok' ]] || fail "SQLite quick_check reported problems: $check_result"

# Restore ICU declarations and indexes before replacing the live DB.
version=$(sqlite3 -batch -bail -noheader "$WORK_DB_PATH" 'PRAGMA schema_version;') || fail 'Could not read schema_version while restoring ICU.'
version=$((version + 1))
sqlite3 -batch -bail "$WORK_DB_PATH" <<SQL || fail 'Could not restore the ICU schema declarations.'
.dbconfig defensive off
PRAGMA writable_schema=ON;
UPDATE sqlite_master SET sql=CASE name
 WHEN 'Nodes' THEN replace(replace(sql,'TITLE_COLLATION TEXT,','TITLE_COLLATION TEXT COLLATE icu,'),'AUTHORS_COLLATION TEXT,','AUTHORS_COLLATION TEXT COLLATE icu,')
 WHEN 'Tags' THEN replace(replace(sql,'AUTHORS_COLLATION TEXT,','AUTHORS_COLLATION TEXT COLLATE icu,'),'TITLE_COLLATION TEXT,','TITLE_COLLATION TEXT COLLATE icu,')
 ELSE sql END WHERE type='table' AND name IN ('Nodes','Tags');
PRAGMA writable_schema=OFF;
PRAGMA schema_version=$version;
SQL
if [[ "$ICU_INDEX_COUNT" -gt 0 ]]; then
    if sqlite3 -batch -bail :memory: "SELECT 'icu' = 'icu' COLLATE icu;" >/dev/null 2>&1; then
        printf '%s\n' "$ICU_INDEX_SQL" | sqlite3 -batch -bail "$WORK_DB_PATH" \
            || fail 'sqlite3 reported ICU support but could not restore its indexes.'
    else
        # The stock Kindle sqlite3 cannot rebuild these derived indexes. Leave
        # them omitted, as in the successful test-copy run, and continue.
        printf 'Warning: sqlite3 has no ICU support; omitting %s ICU indexes from the copy.\n' "$ICU_INDEX_COUNT"
    fi
fi

if [[ "$APPLY_CHANGES" -eq 0 ]]; then
    printf 'Validation complete: the original database was not replaced.\n'
    printf 'Run again without --dry to apply the changes.\n'
    printf 'Input backup: %s\n' "$BACKUP_DB_PATH"
    exit 0
fi

pause_kindle_services
[[ ! -e "${ASSET_DB_PATH}-wal" && ! -e "${ASSET_DB_PATH}-shm" && ! -e "${ASSET_DB_PATH}-journal" ]] \
    || fail 'The original database still has active WAL/SHM/journal files after pausing Kindle services.'
chmod "$original_mode" "$WORK_DB_PATH" || fail 'Could not preserve the database permissions.'
mv -f -- "$WORK_DB_PATH" "$ASSET_DB_PATH" || fail "Could not replace the database; backup: $BACKUP_DB_PATH"
WORK_DB_PATH=
resume_kindle_services
if command -v lipc-set-prop >/dev/null 2>&1; then
    lipc-set-prop com.lab126.appmgrd start 'app://com.lab126.KPPMainApp?view=KPP_LIBRARY' \
        || printf 'Warning: could not bring Kindle Library to the foreground.\n' >&2
fi
trap - EXIT
printf 'Synchronization complete.\nBackup: %s\n' "$BACKUP_DB_PATH"
printf 'Kindle services resumed.\n'
}

on_install() { :; }
on_remove() { :; }
on_run() { synchronize; }
