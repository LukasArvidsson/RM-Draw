#!/usr/bin/env bash
# Copy my floating toolbar onto the reMarkable and restart xovi.
# Usage: ./deploy.sh [host]   (default host: 10.11.99.1, the USB address)
# Override the firmware folder with FW=3.29 ./deploy.sh
# The tablet model is detected automatically; override with MODEL=move or
# MODEL=pro. Lines marked PRO_ONLY in the .qmd (pencil, white dot) and blocks
# between PRO_ONLY_BEGIN/END (line widths) are only kept for the Paper Pro.
set -euo pipefail

HOST="${1:-10.11.99.1}"
FW="${FW:-3.28}"
QMD_DIR=/home/root/xovi/exthome/qt-resource-rebuilder
SRC="$(dirname "$0")/$FW/floating.qmd"

[ -f "$SRC" ] || { echo "No $SRC found" >&2; exit 1; }

if [ -z "${MODEL:-}" ]; then
  MACHINE="$(ssh "root@$HOST" 'cat /sys/devices/soc0/machine 2>/dev/null' || true)"
  echo "Tablet reports: ${MACHINE:-unknown}"
  case "$MACHINE" in
    *[Cc]hiappa*|*[Mm]ove*) MODEL=move ;;
    *[Ff]errari*)           MODEL=pro ;;
    *) echo "Couldn't tell which tablet this is. Run again with MODEL=move or MODEL=pro." >&2; exit 1 ;;
  esac
fi

OUT="$(mktemp)"
trap 'rm -f "$OUT"' EXIT
case "$MODEL" in
  pro)  cp "$SRC" "$OUT" ;;
  move) sed '/PRO_ONLY_BEGIN/,/PRO_ONLY_END/d' "$SRC" | grep -v 'PRO_ONLY' > "$OUT" ;;
  *) echo "MODEL must be move or pro" >&2; exit 1 ;;
esac

echo "Copying $SRC ($MODEL version) to root@$HOST:$QMD_DIR/"
scp "$OUT" "root@$HOST:$QMD_DIR/floating.qmd"

echo "Restarting xovi..."
# xovi installs its own start script; fall back to restarting xochitl.
# Output is shown so a failed start doesn't look like a success.
ssh "root@$HOST" '
  if [ -x /home/root/xovi/start ]; then /home/root/xovi/start
  else systemctl restart xochitl; fi
' || echo "Warning: the restart command reported an error (see above)." >&2

# After a tablet reboot xovi is not loaded until its start script runs again,
# and then no addon loads. Check that the running xochitl has xovi preloaded.
sleep 5
if ssh "root@$HOST" 'tr "\0" "\n" < /proc/$(pidof xochitl)/environ | grep -q xovi'; then
  echo "Done. xovi is running; the toolbar reloads once the UI is back."
else
  echo "Warning: xochitl is running without xovi (or hasn't restarted yet), so the addon may not load." >&2
  echo "Run: ssh root@$HOST /home/root/xovi/start" >&2
  exit 1
fi
