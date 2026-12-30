#!/system/bin/sh
# Magisk 开机脚本
MODDIR=${0%/*}

# 等系统启动完成
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ $i -lt 60 ]; do
    sleep 2
    i=$((i+1))
done

# 拷贝工具到 tmp（保证可执行）
cp -f "$MODDIR/rwtest" /data/local/tmp/rwtest 2>/dev/null
chmod 755 /data/local/tmp/rwtest 2>/dev/null

# 启动看护（脱离父进程）
setsid sh "$MODDIR/watchdog.sh" >/dev/null 2>&1 &

echo "[$(date)] service.sh started watchdog" >> /data/local/tmp/dfm_cvar_tweak.log
