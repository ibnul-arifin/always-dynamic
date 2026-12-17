#!/system/bin/sh
#   su -c 'sh /data/adb/modules/always_dynamic_bar/apply.sh'

MODDIR=${MODPATH:-${0%/*}}
PKG=com.always.dynamicbar
LOG=/data/local/tmp/alwaysdynamicbar.log

. "$MODDIR/configlib.sh"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG" 2>/dev/null
}

if install_dynamicbar_config; then
  log "apply: config disalin"
else
  log "apply: config gagal disalin"
  echo "Gagal menyalin config. Pastikan modul terpasang dan app sudah terinstall."
  exit 1
fi

disable_dynamicbar_accessibility >>"$LOG" 2>&1 || log "apply: accessibility lama gagal dinonaktifkan"

# onStartCommand membaca ulang dynamicbar.conf dan menerapkan perubahan.
am start-foreground-service -n "$PKG/.IslandService" >>"$LOG" 2>&1
echo "Config diterapkan. Always Dynamic Bar menyesuaikan tanpa reboot."
exit 0
