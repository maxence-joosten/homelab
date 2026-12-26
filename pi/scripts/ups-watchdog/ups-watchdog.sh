#!/usr/bin/env bash
# UPS watchdog for a UPS without a data port.
#
# The router and the Pi are on the UPS; some always-on devices elsewhere in the
# house (Wi-Fi repeaters) are not. When none of those "sensors" answers ping,
# mains power is gone. After SAFE_MODE_AFTER seconds of outage the Pi goes into
# safe mode: containers stopped, USB disks unmounted, everything synced. If the
# UPS battery then runs out, nothing is being written. When power comes back
# (sensors answer again) services are started again; if the battery did run
# out, the Pi simply boots when the UPS restores power.
set -u

CONFIG=${UPS_CONFIG:-/etc/default/ups-watchdog}
SENSORS="192.168.1.51 192.168.1.4"
CHECK_INTERVAL=30
ALERT_AFTER=180   # quiet period: a router Wi-Fi restart takes ~1 min
SAFE_MODE_AFTER=900
DATA_MOUNTS="/mnt/samsung_external /mnt/toshiba_external/Media /mnt/toshiba_external/Nextcloud"
NTFY_URL=""
DRY_RUN=0   # 1 = only log what would happen (for testing)
# shellcheck source=/dev/null
[[ -r $CONFIG ]] && . "$CONFIG"

log() { echo "$*"; }
notify() {
    log "$1: $2"
    [[ -n $NTFY_URL ]] && curl -s -m 5 -H "Title: $1" -H "Tags: zap" -d "$2" "$NTFY_URL" >/dev/null || true
}

power_ok() {
    local ip
    for ip in $SENSORS; do
        ping -c 2 -W 2 "$ip" >/dev/null 2>&1 && return 0
    done
    return 1
}

enter_safe_mode() {
    notify "Homelab: safe mode" "Power out for $((SAFE_MODE_AFTER / 60)) min. Stopping containers and unmounting disks."
    (( DRY_RUN )) && { log "DRY_RUN: would stop docker and unmount $DATA_MOUNTS"; return; }
    systemctl stop docker.service docker.socket
    sync
    local m
    for m in $DATA_MOUNTS; do
        mountpoint -q "$m" || continue
        umount "$m" 2>/dev/null || mount -o remount,ro "$m" || log "could not unmount $m"
    done
    sync
    log "safe mode active"
}

leave_safe_mode() {
    (( DRY_RUN )) && { notify "Homelab: back online" "DRY_RUN: would mount disks and start docker"; return; }
    mount -a
    systemctl start docker.service
    notify "Homelab: back online" "Power is back. Disks mounted, containers starting."
}

outage_since=0
alerted=0
safe_mode=0
log "started; sensors: $SENSORS, alert after ${ALERT_AFTER}s, safe mode after ${SAFE_MODE_AFTER}s"

# Give the network time to come up after boot, to avoid a false alarm.
sleep "$CHECK_INTERVAL"

while true; do
    now=$(date +%s)
    if power_ok; then
        if (( safe_mode )); then
            leave_safe_mode
        elif (( alerted )); then
            notify "Homelab: power restored" "Power back after $(( (now - outage_since) / 60 )) min, nothing had to be stopped."
        elif (( outage_since )); then
            log "sensors back after $(( now - outage_since ))s, no alert sent"
        fi
        outage_since=0
        alerted=0
        safe_mode=0
    else
        if (( outage_since == 0 )); then
            outage_since=$now
            log "no sensor answers, alert in ${ALERT_AFTER}s if it stays like this"
        elif (( ! alerted && now - outage_since >= ALERT_AFTER )); then
            alerted=1
            notify "Homelab: power outage?" "No sensor answers for $(( (now - outage_since) / 60 )) min. Safe mode in $(( (SAFE_MODE_AFTER - (now - outage_since)) / 60 )) min if it stays like this."
        elif (( ! safe_mode && now - outage_since >= SAFE_MODE_AFTER )); then
            enter_safe_mode
            safe_mode=1
        fi
    fi
    sleep "$CHECK_INTERVAL"
done
