#!/system/bin/sh

PKG=org.frknkrc44.hma_oss
APK_FILE=$MODPATH/manager.apk

# pm install, printing its output; returns pm's exit status
install_pkg_raw() {
  INSTALL_OUT=$(pm install --user "$1" "$APK_FILE" 2>&1)
  INSTALL_RC=$?
  [ -n "$INSTALL_OUT" ] && ui_print "  $INSTALL_OUT"
  return $INSTALL_RC
}

install_pkg() {
  install_pkg_raw "$1" && return 0

  # The service only trusts a manager signed with the same key as this module. An installed
  # manager signed with another key (e.g. an older build made with a different key) cannot be
  # updated in place and would never be accepted, so replace it.
  if echo "$INSTALL_OUT" | grep -q "INSTALL_FAILED_UPDATE_INCOMPATIBLE"; then
    ui_print "- The installed manager app is signed with another key, replacing it"
    pm uninstall "$PKG" > /dev/null 2>&1
    install_pkg_raw "$1" && return 0
  fi

  ui_print "! Cannot install the manager app for user $1"
  return 1
}

# we need to determine the manager app was installed or not at first
if test -n "$(pm list packages --user -1 "$PKG")"
then
  INSTALLED_USERS=""

  # determine the installed users (except Xiaomi's dual app space)
  for user in $(pm list users | cut -f1 -d: | cut -f2 -d{ | tail -n +2)
  do
    if [ "$user" != "999" ] && pm path --user "$user" "$PKG" > /dev/null 2>&1
    then
      INSTALLED_USERS="$INSTALLED_USERS $user"
    fi
  done

  [ -z "$INSTALLED_USERS" ] && INSTALLED_USERS=0

  for user in $INSTALLED_USERS
  do
    ui_print "- Installing manager app update for user $user"

    install_pkg "$user"
  done
else
  ui_print "- Installing manager app for user 0"

  # install it into user 0
  install_pkg 0
fi
