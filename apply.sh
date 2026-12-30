#!/system/bin/sh
# 应用一次 cvar 覆盖表
MODDIR=$(cd "$(dirname "$0")" && pwd)
PKG=com.tencent.tmgp.dfm
R=$MODDIR/rwtest
CFG=$MODDIR/tweak.cfg

P=$(pidof $PKG)
[ -z "$P" ] && exit 0
[ -x "$R" ] || { chmod 755 "$R" 2>/dev/null; }
[ -x "$R" ] || exit 0
[ -f "$CFG" ] || exit 0

while IFS='=' read -r VA VAL; do
    case "$VA" in
        ''|\#*) continue ;;
    esac
    "$R" "$P" cvarvaset "$VA" "$VAL" >/dev/null 2>&1
done < "$CFG"
