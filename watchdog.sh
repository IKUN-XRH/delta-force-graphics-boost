#!/system/bin/sh
# 看护循环：游戏一出现就应用，之后每 3 秒重写一次（防止 PerfGear 重新下发覆盖）
MODDIR=$(cd "$(dirname "$0")" && pwd)
PKG=com.tencent.tmgp.dfm
LOG=/data/local/tmp/dfm_cvar_tweak.log
OFF=/data/local/tmp/dfm_cvar_tweak.off
INTERVAL=3

echo "[$(date)] watchdog start, moddir=$MODDIR" >> "$LOG"

LAST=""
while true; do
    if [ -f "$OFF" ]; then
        sleep 5
        continue
    fi
    P=$(pidof $PKG)
    if [ -n "$P" ]; then
        if [ "$P" != "$LAST" ]; then
            echo "[$(date)] game pid=$P, applying" >> "$LOG"
            LAST="$P"
            sh "$MODDIR/apply.sh"
        else
            sh "$MODDIR/apply.sh"
        fi
    else
        if [ -n "$LAST" ]; then
            echo "[$(date)] game exited" >> "$LOG"
            LAST=""
        fi
    fi
    sleep $INTERVAL
done
