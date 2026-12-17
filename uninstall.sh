#!/system/bin/sh
# Bersihkan companion app dan sisa versi lama saat modul di-uninstall.

PKG=com.always.dynamicbar
LEGACY_PKG=com.senza.alwaysisland
TMP=/data/local/tmp/alwaysdynamicbar.apk
LOG=/data/local/tmp/alwaysdynamicbar.log
PIDFILE=/data/local/tmp/alwaysdynamicbar.pid
LEGACY_PID=/data/local/tmp/alwaysisland.pid
MODDIR=${MODPATH:-${0%/*}}

. "$MODDIR/configlib.sh"

if [ -f "$PIDFILE" ]; then
  kill "$(cat "$PIDFILE")" >/dev/null 2>&1 || true
fi
if [ -f "$LEGACY_PID" ]; then
  kill "$(cat "$LEGACY_PID")" >/dev/null 2>&1 || true
fi

am stopservice -n "$PKG/.IslandService" >/dev/null 2>&1
am stopservice -n "$LEGACY_PKG/.IslandService" >/dev/null 2>&1
disable_dynamicbar_accessibility >/dev/null 2>&1 || true
pm uninstall "$PKG" >/dev/null 2>&1
pm uninstall "$LEGACY_PKG" >/dev/null 2>&1

rm -f "$TMP" "$LOG" "$PIDFILE" "$LEGACY_PID"
exit 0
