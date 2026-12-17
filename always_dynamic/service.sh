#!/system/bin/sh
# Always Dynamic Bar - late_start service.

MODDIR=${MODPATH:-${0%/*}}
PKG=com.always.dynamicbar
TMP=/data/local/tmp/alwaysdynamicbar.apk
LOG=/data/local/tmp/alwaysdynamicbar.log
PIDFILE=/data/local/tmp/alwaysdynamicbar.pid
LEGACY_PKG=com.senza.alwaysisland
LEGACY_PID=/data/local/tmp/alwaysisland.pid

. "$MODDIR/configlib.sh"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG" 2>/dev/null
}

# Tunggu Android selesai boot.
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ $i -lt 180 ]; do
  sleep 2
  i=$((i + 1))
done

# Tunggu package manager
i=0
while ! pm path android >/dev/null 2>&1 && [ $i -lt 60 ]; do
  sleep 2
  i=$((i + 1))
done

if [ -f "$LEGACY_PID" ]; then
  kill "$(cat "$LEGACY_PID")" >/dev/null 2>&1 || true
  rm -f "$LEGACY_PID"
fi
if pm path "$LEGACY_PKG" >/dev/null 2>&1; then
  am stopservice -n "$LEGACY_PKG/.IslandService" >/dev/null 2>&1 || true
  pm uninstall "$LEGACY_PKG" >>"$LOG" 2>&1 || true
fi

# Salin APK ke lokasi yang bisa dibaca system_server, lalu pasang.
if [ -f "$MODDIR/AlwaysDynamicBar.apk" ]; then
  cp -f "$MODDIR/AlwaysDynamicBar.apk" "$TMP"
  chmod 0644 "$TMP"
  log "installing APK"
  pm install -r -g "$TMP" >>"$LOG" 2>&1
fi

appops set "$PKG" SYSTEM_ALERT_WINDOW allow >>"$LOG" 2>&1
appops set "$PKG" RUN_IN_BACKGROUND allow >>"$LOG" 2>&1
dumpsys deviceidle whitelist "+$PKG" >/dev/null 2>&1 || true

# Salin config posisi/ukuran/fitur ke data privat app sebelum service jalan.
install_dynamicbar_config >>"$LOG" 2>&1 || log "config gagal disalin"
disable_dynamicbar_accessibility >>"$LOG" 2>&1 || log "gagal menonaktifkan accessibility lama"

log "starting service"
am start-foreground-service -n "$PKG/.IslandService" >>"$LOG" 2>&1

# Penjaga terpisah: kalau proses dibunuh OEM/SystemUI, hidupkan lagi.
if [ -f "$PIDFILE" ]; then
  kill "$(cat "$PIDFILE")" >/dev/null 2>&1 || true
  rm -f "$PIDFILE"
fi
setsid /system/bin/sh "$MODDIR/monitor.sh" >>"$LOG" 2>&1 &
echo $! > "$PIDFILE"

log "service boot script done"
exit 0
