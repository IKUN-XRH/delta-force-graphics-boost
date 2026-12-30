#!/system/bin/sh
# 内存操作前检查 —— 跑任何内存工具前先执行这个
# 用法: precheck.sh <预计读取MB>
PKG=com.tencent.tmgp.dfm
EXPECT=${1:-8}

P=$(pidof $PKG)
if [ -z "$P" ]; then
    echo "✗ 游戏未运行"
    exit 1
fi
echo "游戏 pid = $P"

MEMAVAIL=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
MEMFREE=$(grep MemFree /proc/meminfo | awk '{print $2}')
echo "MemAvailable = ${MEMAVAIL} kB ( $(awk "BEGIN{printf \"%.2f\", $MEMAVAIL/1048576}") GB )"
echo "MemFree      = ${MEMFREE} kB"

FAIL=0
if [ "$MEMAVAIL" -lt 3145728 ]; then
    echo "✗ 可用内存低于 3GB"
    FAIL=1
fi
if [ "$EXPECT" -gt 8 ]; then
    echo "✗ 预计读取 ${EXPECT}MB 超过 8MB 上限"
    FAIL=1
fi

# 记录 pid 供下次比对
LAST=$(cat /data/local/tmp/.last_game_pid 2>/dev/null)
if [ -n "$LAST" ] && [ "$LAST" != "$P" ]; then
    echo "⚠ 游戏 pid 变了（$LAST -> $P），说明重启过，旧地址全部失效"
fi
echo "$P" > /data/local/tmp/.last_game_pid

if [ "$FAIL" -eq 1 ]; then
    echo "✗ 检查未通过，不要运行内存工具"
    exit 2
fi
echo "✓ 通过（预计读取 ${EXPECT}MB ≤ 8MB，可用内存充足）"
