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
