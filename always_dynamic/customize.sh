#!/system/bin/sh

MODDIR=${MODPATH:-${0%/*}}
PKG=com.always.dynamicbar
TMP=/data/local/tmp/alwaysdynamicbar.apk
LEGACY_PKG=com.senza.alwaysisland
LEGACY_PID=/data/local/tmp/alwaysisland.pid
LOG=/data/local/tmp/alwaysdynamicbar.log

. "$MODDIR/configlib.sh"

ui_print "- Always Dynamic Bar (XOS 17)"

cleanup_legacy() {
  # Hentikan watchdog
  if [ -f "$LEGACY_PID" ]; then
    kill "$(cat "$LEGACY_PID")" >/dev/null 2>&1 || true
    rm -f "$LEGACY_PID"
  fi
  am stopservice -n "$LEGACY_PKG/.IslandService" >/dev/null 2>&1 || true
  pm uninstall "$LEGACY_PKG" >/dev/null 2>&1 || true

  for _old in /data/adb/modules/alwaysisland /data/adb/modules_update/alwaysisland; do
    if [ -d "$_old" ] && [ "$_old" != "$MODDIR" ]; then
      touch "$_old/remove" 2>/dev/null || true
    fi
  done
  rm -rf /data/adb/modules_update/alwaysisland 2>/dev/null || true
}

cleanup_legacy

if [ -f "$MODDIR/AlwaysDynamicBar.apk" ] && command -v pm >/dev/null 2>&1; then
  ui_print "- Memasang companion APK..."
  cp -f "$MODDIR/AlwaysDynamicBar.apk" "$TMP"
  chmod 0644 "$TMP"
  pm install -r -g "$TMP" >>"$LOG" 2>&1 || true
  appops set "$PKG" SYSTEM_ALERT_WINDOW allow >/dev/null 2>&1 || true
  appops set "$PKG" RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
  install_dynamicbar_config >/dev/null 2>&1 || true
  disable_dynamicbar_accessibility >/dev/null 2>&1 || true
  am start-foreground-service -n "$PKG/.IslandService" >/dev/null 2>&1 || true
fi

ui_print "- Selesai, reboot mbut atau di hytamkan"
