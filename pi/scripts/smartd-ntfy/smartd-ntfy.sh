#!/bin/sh
# Called by smartd (-M exec) when a disk reports a SMART problem: failing
# health, new bad/pending sectors, failed self-test, too hot. Forwards the
# warning to ntfy. smartd passes the details in SMARTD_* variables.
NTFY_URL=${NTFY_URL:-http://127.0.0.1:8222/homelab}
curl -s -m 10 \
    -H "Title: Schijfprobleem: ${SMARTD_DEVICEINFO:-$SMARTD_DEVICE}" \
    -H "Tags: warning,floppy_disk" -H "Priority: high" \
    -d "${SMARTD_FAILTYPE:-?}: ${SMARTD_MESSAGE:-no details}" \
    "$NTFY_URL" >/dev/null
