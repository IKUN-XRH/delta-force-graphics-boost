# 三角洲画质提升（Delta Force Graphics Boost）· IKUN

《三角洲行动》手游（`com.tencent.tmgp.dfm`）的 UE4 cvar 画面优化模块：把草、灌木、装饰物剔除，保留会挡子弹的树和石块。

**原理**：直接修改 `libUE4.so` 中的 cvar 常量字节（纯数据写入，不注入、不扫内存）。

## 效果（tweak.cfg 当前策略）

| 类型 | 处理 |
| --- | --- |
| 草 Grass | 剔除 |
| 灌木 Bush | 剔除 |
| 装饰物 Decoration | 剔除 |
| 树 Tree | **保留**（挡子弹） |
| 中石块 MiddleStone | **保留**（挡子弹） |
| 小石块 SmallStone | **保留**（挡子弹） |

## 文件

| 文件 | 说明 |
| --- | --- |
| `tweak.cfg` | 覆盖表：`<libUE4.so 内相对 VA>=<小端十六进制字节>` |
| `apply.sh` | 应用一次 cvar 覆盖表（对当前游戏 pid 调 `rwtest cvarvaset`） |
| `watchdog.sh` | 看护循环：游戏一出现就 apply，之后每 3 秒重写一次（防 PerfGear 重新覆盖） |
| `service.sh` | 开机等 boot_completed，拷贝 rwtest 到 /data/local/tmp，拉起 watchdog |
| `precheck.sh` | 内存操作前检查（可用内存 ≥3GB、预计读取 ≤8MB 等） |
| `rwtest` | aarch64 小工具（`rwtest <pid> cvarvaset <VA> <VAL>`） |
| `module.prop` | 模块信息 |

## 安装 / 使用

- KernelSU（或 Magisk）刷入模块 zip → 重启
- 游戏启动后自动生效（**改完要重启游戏**，这些值在关卡加载时读取）
- 日志：`/data/local/tmp/dfm_cvar_tweak.log`
- 临时关闭：`touch /data/local/tmp/dfm_cvar_tweak.off`（恢复时删除该文件并重启游戏）

## 注意

- 只针对 `com.tencent.tmgp.dfm`（三角洲行动）
- `tweak.cfg` 里的偏移对应当时版本的 `libUE4.so`；**游戏版本更新后偏移可能失效**，需重新定位
- 请先确认已在游戏里关闭 HD 资源/阴影等易冲突选项（按需）

## License

MIT © 2026 IKUN