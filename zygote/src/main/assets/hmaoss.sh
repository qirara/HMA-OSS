#!/system/bin/sh

# ref: https://github.com/PerformanC/ReZygisk/blob/main/module/src/rezygisk.sh

set -e

# INFO: This script gets moved to /data/adb/boot-completed.d/hmaoss.sh

# INFO: This script is utilized so that when HMA-OSS is disabled, it still can clean up its
#         module.prop, making it not have traces of its old status.

MODDIR=/data/adb/modules/hma_oss_zygisk
ACTION="$MODDIR/action.sh"
ACTION_BAK="$MODDIR/action.sh.bak"
DISABLE="$MODDIR/disable"

# INFO: The module was removed without running uninstall.sh, nothing to do.
[ -d "$MODDIR" ] || exit 0

# INFO: Resets HMA-OSS's module.prop to its default state which is saved upon installation.
#       A missing backup must not abort the script (set -e) before the action.sh handling.
if [ -f "$MODDIR/module.prop.bak" ]; then
    cp "$MODDIR/module.prop.bak" "$MODDIR/module.prop"
fi

if [ -f "$DISABLE" ]; then
    if [ -f "$ACTION" ] && [ ! -f "$ACTION_BAK" ]; then
        mv "$ACTION" "$ACTION_BAK"
    fi
else
    if [ -f "$ACTION_BAK" ] && [ ! -f "$ACTION" ]; then
        mv "$ACTION_BAK" "$ACTION"
    fi

    (
        sleep 5

        try=1
        while [ "$try" -le 10 ]; do
            FOUND=""
            for f in /data/misc/hide_my_applist_*/status.json; do
                [ -s "$f" ] && FOUND="$f" && break
            done
            [ -n "$FOUND" ] && break
            sleep 1
            try=$((try + 1))
        done

        sh "$MODDIR/update_desc.sh"
    ) &
fi

true
