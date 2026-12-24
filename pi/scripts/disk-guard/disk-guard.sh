#!/usr/bin/env bash
# Disk guard: keep a minimum of free space on the disks qBittorrent and the
# *arr apps write to.
#
# GUARDS is a list of "mountpoint:min_free_GB". When any of them drops below
# its minimum, every torrent that is still downloading is stopped (seeding goes
# on) and its hash is remembered. Torrents added while space is low are stopped
# too. Once every disk has min + RESUME_MARGIN GB free again, exactly the
# torrents this script stopped are started again; torrents you stopped yourself
# are left alone.
#
# Talks to the qBittorrent Web API from inside the container (docker exec), so
# it needs WebUI\LocalHostAuth=false in qBittorrent.conf; the API stays
# password-protected for everything outside the container.
set -u

CONFIG=${DISK_GUARD_CONFIG:-/etc/default/disk-guard}
GUARDS="/mnt/toshiba_external/Extra:25 /mnt/toshiba_external/Media:15"
RESUME_MARGIN=10
CHECK_INTERVAL=60
CONTAINER=qbittorrent
API=http://127.0.0.1:8081/api/v2
STATE=/var/lib/disk-guard/stopped-hashes
NTFY_URL=""
# shellcheck source=/dev/null
[[ -r $CONFIG ]] && . "$CONFIG"

log() { echo "$*"; }
notify() {
    log "$1: $2"
    [[ -n $NTFY_URL ]] && curl -s -m 5 -H "Title: $1" -H "Tags: floppy_disk" -d "$2" "$NTFY_URL" >/dev/null || true
}

qbt() {  # qbt <endpoint> [curl args...]
    local ep=$1; shift
    docker exec "$CONTAINER" curl -sf -m 10 "$@" "$API/$ep"
}

free_gb() { df -P --block-size=1G "$1" 2>/dev/null | awk 'NR==2 {print $4}'; }

# Prints "low" (some disk under its minimum), "ok" (all above min + margin)
# or "between".
space_state() {
    local g m min free state=ok
    for g in $GUARDS; do
        m=${g%:*}; min=${g##*:}
        mountpoint -q "$m" || continue
        free=$(free_gb "$m")
        [[ -z $free ]] && continue
        if (( free < min )); then echo low; return; fi
        (( free < min + RESUME_MARGIN )) && state=between
    done
    echo "$state"
}

space_report() {
    local g m out=""
    for g in $GUARDS; do
        m=${g%:*}
        out+="$m: $(free_gb "$m") GB free (min ${g##*:}). "
    done
    echo "$out"
}

downloading_hashes() {
    qbt torrents/info | python3 -c '
import json, sys
dl = {"downloading", "metaDL", "forcedMetaDL", "stalledDL", "checkingDL",
      "forcedDL", "queuedDL", "allocating"}
for t in json.load(sys.stdin):
    if t.get("state") in dl:
        print(t["hash"])'
}

stop_downloads() {
    local hashes
    hashes=$(downloading_hashes) || { log "qBittorrent API not reachable"; return; }
    [[ -z $hashes ]] && return
    qbt torrents/stop -d "hashes=$(paste -sd'|' <<<"$hashes")" >/dev/null || { log "stop failed"; return; }
    local first=0
    [[ -s $STATE ]] || first=1
    sort -u - "$STATE" <<<"$hashes" > "$STATE.tmp" && mv "$STATE.tmp" "$STATE"
    if (( first )); then
        notify "Homelab: downloads paused" "Low disk space. $(space_report)"
    else
        log "stopped $(wc -l <<<"$hashes") more torrent(s)"
    fi
}

resume_downloads() {
    [[ -s $STATE ]] || return
    qbt torrents/start -d "hashes=$(paste -sd'|' "$STATE")" >/dev/null || { log "start failed"; return; }
    notify "Homelab: downloads resumed" "Enough space again. $(space_report)"
    rm -f "$STATE"
}

mkdir -p "$(dirname "$STATE")"
touch "$STATE"
log "started; guards: $GUARDS, resume margin ${RESUME_MARGIN} GB"

while true; do
    if docker inspect -f '{{.State.Running}}' "$CONTAINER" 2>/dev/null | grep -q true; then
        case $(space_state) in
            low) stop_downloads ;;
            ok)  resume_downloads ;;
        esac
    fi
    sleep "$CHECK_INTERVAL"
done
