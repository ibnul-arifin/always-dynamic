#!/system/bin/sh

install_dynamicbar_config() {
  _pkg=com.always.dynamicbar
  _src="$MODDIR/config.prop"
  _override=/sdcard/Alarms/always.dynamic.bar.conf
  _dir="/data/user_de/0/$_pkg/files"
  _dst="$_dir/dynamicbar.conf"

  if [ -f "$_override" ]; then
    _src="$_override"
  fi
  [ -f "$_src" ] || return 1

  _uid=$(stat -c %u "/data/user_de/0/$_pkg" 2>/dev/null)
  if [ -z "$_uid" ]; then
    _uid=$(cmd package list packages -U "$_pkg" 2>/dev/null \
      | sed -n 's/.*uid:\([0-9][0-9]*\).*/\1/p' | head -n 1)
  fi
  [ -n "$_uid" ] || return 1

  mkdir -p "$_dir" || return 1
  cp -f "$_src" "$_dst" || return 1
  chown "$_uid:$_uid" "$_dir" "$_dst" 2>/dev/null || true
  chmod 0770 "$_dir" 2>/dev/null || true
  chmod 0600 "$_dst" 2>/dev/null || true

  if command -v restorecon >/dev/null 2>&1; then
    restorecon "$_dst" >/dev/null 2>&1 || true
  fi

  echo "config: $_src -> $_dst (uid $_uid)"
  return 0
}

ACCESSIBILITY_COMPONENT=com.always.dynamicbar/com.always.dynamicbar.IslandAccessibilityService

enable_dynamicbar_accessibility() {
  command -v settings >/dev/null 2>&1 || return 1

  _current=$(settings get secure enabled_accessibility_services 2>/dev/null)
  case "$_current" in
    *"$ACCESSIBILITY_COMPONENT"*) ;;
    ""|"null")
      settings put secure enabled_accessibility_services "$ACCESSIBILITY_COMPONENT" \
        >/dev/null 2>&1 || return 1
      ;;
    *)
      settings put secure enabled_accessibility_services \
        "$_current:$ACCESSIBILITY_COMPONENT" >/dev/null 2>&1 || return 1
      ;;
  esac
  settings put secure accessibility_enabled 1 >/dev/null 2>&1 || return 1
  echo "accessibility: enabled"
  return 0
}

disable_dynamicbar_accessibility() {
  command -v settings >/dev/null 2>&1 || return 1

  _current=$(settings get secure enabled_accessibility_services 2>/dev/null)
  case "$_current" in
    ""|"null") return 0 ;;
  esac

  _oldifs=$IFS
  IFS=:
  _new=""
  for _service in $_current; do
    [ -z "$_service" ] && continue
    [ "$_service" = "$ACCESSIBILITY_COMPONENT" ] && continue
    if [ -z "$_new" ]; then
      _new="$_service"
    else
      _new="$_new:$_service"
    fi
  done
  IFS=$_oldifs

  if [ -z "$_new" ]; then
    settings delete secure enabled_accessibility_services >/dev/null 2>&1 || true
    settings put secure accessibility_enabled 0 >/dev/null 2>&1 || true
  else
    settings put secure enabled_accessibility_services "$_new" >/dev/null 2>&1 || true
  fi
  echo "accessibility: disabled"
  return 0
}
