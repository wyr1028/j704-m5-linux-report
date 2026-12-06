# 睡眠与 SEP：J704 上 sleep 节点不能开，SEP 可以（2026-12-05 深夜实测）

## 2026-12-06 更新：ff41 启动与触控板轻档

以 `main ff4104ce635` 加 #3791 构建的 `7.3.0-j704-s2rtest`，配套同树 J704 DTB，经 Aura 一次性 stage2 启动成功。`/sys/power/mem_sleep` 显示 `s2idle [deep]`；MTP 键盘和触控板初始化完成，SEP 恢复已登记身份，未复现旧内核加 sleep DT 时的开机早期 MTP 崩溃。随后完成一次手动电源键唤醒的 deep sleep，成功计数 1、失败 0；详见 [14-ff41-deep-sleep-manual-wake.md](14-ff41-deep-sleep-manual-wake.md)。同一棵树再加上已合并的 #4365 PMU RTC 节点后，两次 `rtcwake -d rtc0 -m mem`（8 s / 15 s）**都在闹钟同一秒返回**（wake source `NUB.SPMI0.SW3`，`suspend_stats` 到 7/0），详见 [15-ff41-rtc-alarm-wake.md](15-ff41-rtc-alarm-wake.md)。因此下文“带 sleep 节点就崩”仅适用于列出的较旧内核组合。

同一内核加上已合并的 #4549 两个 J704 DT 子节点（`actuator`、`tp-accel`）后，日志出现 `host-driven click feedback active`，`haptic_press=Y`。用户在默认 `haptic_click_level=medium` 时仍感到点击脆硬；运行时改为 `light` 后反馈“明显更柔和”。随后用官方 `7.3.0-1-53-ARCH` 内核、原版 DTB 只加这两个子节点（DTB +40 字节）、initramfs 中的 `options hid_magicmouse haptic_click_level=light` 做一次性启动：回读为 `light`、`haptic_press=Y`，驱动进入 host-driven 模式，无失败服务，用户确认喜欢这个手感。验证后该 DTB 已安装为默认 stage2，并保留原镜像备份。下一次普通重启的持久性尚待再次读回。

结论先说：

- **只加 SEP 节点**：可以。SEP 绑定、`/dev/sep-bio` 出现、xART 写入开启、指纹认证通过。这台机器上它和键盘/触控板共存无问题。
- **加睡眠节点（`sleep-controller@380700000`）**：不行。不论内核有没有 #3736，MTP 协处理器在 0.9 秒内崩溃，登录界面没有键盘/触控板，SMC 随后强制关机。
- **SEP 节点 + s2idle 挂起**：挂起过程中 `apple_pmp` 协处理器崩溃，之后触控板失去震动"咔哒"手感（直到重启）。

## 试验方法（全部只用一次性 stage2，不动内核之外的系统文件）

Aura 的 `aura-try` 是一次性试引导机制（源码 `aura/rust/src/trial.rs`）：ESP 根目录的标记文件内容为

```
armed
<路径>
```

stage1 读到后先把第一行改写成 `spent`，再引导该路径；所以失败也不会陷在循环里。配置的 stage2 实际是 **`m1n1/boot-ctxr.bin`**（不是 `m1n1/boot.bin`——这一点由 `aurora-stage2-commit` 的日志暴露）。

stage2 镜像内部结构（可直接验证）：

```
[Stage1/Stage2 代码 ~3.9 MB][STACKBOT][DTB][gzip U-Boot]
```

换 DTB 就是替换中间那段，保持长度前缀与后面 gzip 负载不变。

## 三种 DTB 的结果

| DTB | 内核 | 结果 |
|---|---|---|
| release + PR #3791 的 DT（SEP + `sleep-controller`） | `7.3.0-1-53-ARCH`（早于 #3736） | `apple-sleep` probe 成功、打印 `deep sleep is the default`；MTP 0.9 s 崩溃，约 48 s 后 `macsmc-input: Triggering forced shutdown!` |
| 同上 | pin `1675a62` + #3736 本地构建（`7.3.0-1-53-j704deep`） | 同样崩，0.88 s；约 18 s 后强制关机 |
| 同上但去掉 `smc@38c600000` 上的 `apple,sleep-late-notice` | 同上 | 同样崩，0.88 s |
| release + **仅 SEP 节点** | `7.3.0-1-53-ARCH` | 正常启动；SEP 可用（见下）；s2idle 挂起时 `apple_pmp` 崩溃 |

崩溃的上下文（第三种情况，日志原文）：

```
[    0.446346] apple-sleep 380700000.sleep-controller: deep sleep is the default: boot object resumes 0
[    0.870056] rtkit-helper 394600000.mtp: RTKit: co-processor has crashed
...
[   18.698225] macsmc-input macsmc-input: Triggering forced shutdown!
```

即：睡眠驱动 probe 完成以后，MTP 固件起不来，输入设备一个都没有，SMC 随后关机。

## SEP 节点单独加时的证据

```
[    4.381879] apple_sep 30a600000.sep: SEP platform profile: T8142/J813, J815
[    4.396812] apple_sep: xART guard level 1: 11 session records exist, 0 created by Linux; the other 11 are protected
[    4.396820] apple_sep 30a600000.sep: xART: APFS-resolved .gl extent ... writes ENABLED

$ ls -l /dev/sep-bio
crw------- 1 root root 10, 261 Dec  5 23:59 /dev/sep-bio
```

`sudo` 触发了 `pam_fprintd`，日志里能看到一次完整的匹配过程（`verify: match operation opened ... match operation ended`），说明指纹链路可用。

顺带修正一处旧记录：这次启动的设备树里 **有** `sep@30a600000`，所以 `apple_sep` 能绑定；20:47 那次"指纹可用"的原因正是当时用的是带 SEP 节点的 stage2，而不是 UKI 里带 DTB（UKI 里没有 `.dtb` 段，已核对）。

## SEP 节点带来的新问题：s2idle 挂起崩 PMP

```
[   14.1] systemd-logind: Power key pressed short.
[   14.5] kernel: PM: suspend entry (s2idle)
[   14.8] kernel: apple_pmp 380500000.pmp: RTKit: co-processor has crashed
[   14.8] kernel: PM: suspend exit
```

之后触控板没有"咔哒"手感（Force Touch 的震动由马达模拟，PMP 死后就没了），其它功能正常。原版 DTB 上同样的 s2idle 曾经正常完成过（`/sys/power/suspend_stats` success=1）。

## 已提交上游的内容

- [#3791 评论：SEP 单独可用 + s2idle 崩 PMP](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7440991876)
- [#4531 评论：三种 DTB 的完整对照表](https://github.com/aurora-silicon/linux/issues/4531#issuecomment-7440991866)
- 更早两条（同 PR）：[sleep 节点崩 MTP 的首个数据点](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7440754790)、[去掉 `apple,sleep-late-notice` 仍崩](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7440867298)

## 恢复

所有试验都可回退：

- 试引导镜像：`/boot/efi/m1n1/*.bin`（原版备份 `boot.bin.pre-sep-*`、`boot-ctxr.bin.pre-sep-*`）
- 菜单：`/boot/efi/limine.conf`（备份 `limine.conf.pre-j704deep*`）
- 自建内核：`/boot/vmlinuz-j704deep`、`/boot/initramfs-j704deep.img`、`/usr/lib/modules/7.3.0-1-53-j704deep/`
- 本地内核源码树：pin `1675a62` 加 #3736 与 #3791 的本地构建（不随仓库分发）

想再复测 SEP：把 SEP-only 的 stage2 复制成 `m1n1/boot-ctxr.bin.next`，并把 `aura-try` 写成 `armed\nm1n1/boot-ctxr.bin.next\n`；启动成功后 `aurora-stage2-commit` 会把它转正（需要 `.next.json` 收据，正规生成方式是 `DTBS=<含改后 dtb 的目录> update-m1n1`）。

## 补记（12-06 上午）：actuator 节点、压力数据与固件状态

**#4549 的 actuator 节点会切换驱动模式。** 用 release DTB（pin `1675a62`）+ **只加** #4549 的 `actuator { };` 与 `tp-accel { };`（`mtp_hid` 下，总共只多 40 字节，reserved-memory 不变）：

```
magicmouse 0019:05AC:0359.0002: initialised MTP haptics
magicmouse 0019:05AC:0359.0002: host-driven click feedback active
```

并且 `haptic_press` 由驱动自动置为 `Y`（没有该节点时它一直是 `N`，手写也会被复位，所有主机侧参数被忽略）。这就是"调参数没反应"的原因。

**按压压力实测**（`evtest`，必须在文本 VT 上跑：桌面下 KWin 独占 evdev）：

| 项目 | 值 |
|---|---|
| 触发 `BTN_LEFT` 时的 `ABS_MT_PRESSURE` | 138 / 127 / 125 |
| `ABS_MT_PRESSURE` 总体 | n=271，中位数 261，最大 476（刻意重按；deep 阈值 500） |
| 触发点击时的 `ABS_MT_TOUCH_MAJOR` | 484 / 518 / 510（×2 = 968/1036/1020，均低于 palm 过滤的 1600） |
| `ABS_MT_TOUCH_MAJOR` 总体 | n=449，最大 630（×2 = 1260） |

结论：点击在**低压力**就触发、接触面积也远低于 palm 过滤阈值，所以那几天的"硬/响"不是阈值或过滤造成。

**"硬 + 响"是固件状态，不是 DT。** 该状态扛过多次重启；只有在**整夜关机**（期间机器一直在 macOS）之后才消失，之后 Linux 下与 macOS 手感一致。

**Aura 侧的一条重要事实**：`aura/src/kboot.c` 的 `dt_set_t8142_sleep_apcie()` 只有在 **DTB 里已有 `sleep-controller` 且带 `apple,apcie`** 时才发布 APCIe / 收音机端口的表；否则打印 `deep sleep stays refused`。所以 boot 链不是我们 deep 试验的阻碍，问题在"内核 + DT"组合。

**这一轮新增的上游动作：**

- [hardware-validation#9](https://github.com/aurora-silicon/hardware-validation/pull/9)：把 `s2idle` 记为 ⚠️ partial、`deep-sleep` 记为 ❌ broken（附证据与 tracker）
- [aurora-silicon.github.io#71](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/71)：J704 站点数据 PR，`build`/`pr-text` 已过，等 review（已留言问是否还需要调整）
- [linux#4560 评论](https://github.com/aurora-silicon/linux/issues/4560#issuecomment-7449098416)：把 #4549 的效果、`host-driven click feedback active` 与参数回读报了上去

