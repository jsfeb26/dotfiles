#!/bin/zsh
# Copies new Superwhisper recordings (audio + transcripts) into Dropbox, grouped by month.
# Never deletes or overwrites anything. Runs only if the latest Sunday 9 AM backup hasn't happened yet.
#   --force    run now even if not due
#   --dry-run  show what would be copied, change nothing
setopt null_glob pipe_fail
zmodload zsh/datetime
PATH=/usr/bin:/bin:/usr/sbin:/sbin
# Superwhisper's folder can be moved in its settings, and older installs keep it in Documents
app_folder=$(defaults read com.superduper.superwhisper appFolderDirectory 2>/dev/null)
SRC="${app_folder:-$HOME}/superwhisper/recordings"
DST="$HOME/Dropbox/Superwhisper Recordings"
STATE="$HOME/Library/Application Support/superwhisper-backup"
LOG="$HOME/Library/Logs/superwhisper-backup.log"
STAGE="$STATE/staging.$$"

log()  { print -r -- "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; [[ -t 1 ]] && print -r -- "$*"; return 0 }
fail() { log "FAILED: $*"; osascript -e 'display notification "See ~/Library/Logs/superwhisper-backup.log" with title "Superwhisper backup failed"' >/dev/null 2>&1; exit 1 }

mkdir -p "$STATE" || exit 1
now=$(date +%s)
due=$(date -v-sun -v9H -v0M -v0S +%s); (( due > now )) && due=$(date -v-sun -v9H -v0M -v0S -v-7d +%s)
last=0; [[ -f "$STATE/last-success" ]] && last=$(<"$STATE/last-success")
[[ "$1" == "" ]] && (( last >= due )) && exit 0

ls "$SRC" >/dev/null 2>&1 || fail "cannot read $SRC (missing, or macOS has not allowed access to it)"
ls "$DST" >/dev/null 2>&1 || fail "cannot read $DST (missing, or macOS has not allowed access to it)"

typeset -A have
for d in "$DST"/*/*(/); do have[${d:t}]=1; done

copied=0 recent=0 errors=0
for d in "$SRC"/<->(/); do
  id=${d:t}
  [[ -n ${have[$id]} ]] && continue
  files=("$d"/*(.)); (( ${#files} )) || continue
  # still being recorded or processed: leave it for the next run
  [[ -n "$(find "$d" -mmin -10 -print 2>/dev/null | head -1)" ]] && { (( recent++ )); continue }
  strftime -s month '%Y-%m' $id
  if [[ "$1" == "--dry-run" ]]; then print -r -- "would copy $month/$id"; (( copied++ )); continue; fi
  mkdir -p "$STAGE" "$DST/$month"
  # copy to staging and compare before it appears in Dropbox
  if cp -cRp "$d" "$STAGE/" && diff -rq "$d" "$STAGE/$id" >/dev/null && mv -n "$STAGE/$id" "$DST/$month/" && [[ -d "$DST/$month/$id" ]]; then
    (( copied++ ))
  else
    (( errors++ )); log "could not copy $id"
  fi
done
rmdir "$STAGE" 2>/dev/null
[[ "$1" == "--dry-run" ]] && { print "dry run: $copied to copy, $recent too recent"; exit 0 }
(( errors )) && fail "$errors recordings not copied ($copied copied)"
print -r -- $now > "$STATE/last-success"
log "OK: copied $copied new recordings, $recent too recent (next run)"
