#!/system/bin/sh
# Watchdog Always Dynamic Bar.

MODDIR=${MODPATH:-${0%/*}}
PKG=com.always.dynamicbar
LOG=/data/local/tmp/alwaysdynamicbar.log
PIDFILE=/data/local/tmp/alwaysdynamicbar.pid

. "$MODDIR/configlib.sh"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG" 2>/dev/null
}

echo $$ > "$PIDFILE"

while true; do
  if [ -f "$MODDIR/remove" ] || [ -f "$MODDIR/disable" ]; then
    am stopservice -n "$PKG/.IslandService" >/dev/null 2>&1
    log "module disabled/removed, watchdog stop"
    rm -f "$PIDFILE"
    exit 0
  fi

  if ! pidof "$PKG" >/dev/null 2>&1; then
    log "process gone, restarting"
    if [ ! -f "/data/user_de/0/$PKG/files/dynamicbar.conf" ]; then
      install_dynamicbar_config >>"$LOG" 2>&1 || log "config gagal disalin"
    fi
    am start-foreground-service -n "$PKG/.IslandService" >>"$LOG" 2>&1
  fi

  sleep 15
done
