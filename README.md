# MacBook Pro 14" M5 (J704) — Linux/Aurora 逐项验证记录

在这台机器上跑出来的 Linux 硬件验证数据，每一步都有原始输出。

作者是大学生和 Linux 初学者，在自己的 Mac 上测试。开机、登录和使用体验来自机主，安装、引导修复、日志分析和文档整理有 AI 协助。每项结果以链接的实机证据为准。

| 项目 | 值 |
|---|---|
| 机器 | Apple MacBook Pro (14-inch, M5, 2025)，Mac17,2，board `apple,j704`，SoC T8142，GPU G17G (AGX3C, 10 核) |
| 内存 / 存储 | 32 GB 统一内存 / APPLE SSD AP1024Z (1 TB) |
| 系统 | Arch Linux ARM (aarch64)，KDE Plasma 6.8.3，KWin 6.8.2 (Wayland) |
| 内核 | `linux-aurora` 7.3.0-1-53 (`7.3.0-1-53-ARCH`) |
| 启动链 | aura `1.0.0b19` (m1n1 stage1/stage2)、U-Boot `2026.07-g0eb95ea82e8a`、stub `27.2` (`26B123`) |
| Mesa | `mesa-aurora` 26.3.0-devel (`git-d1c183b2c3`)，Vulkan 驱动 Borealis |
| 诊断工具 | `aurora-diag` 0.5.0 |
| `aurora-diag check` | **126 pass / 10 warn / 1 fail / 19 skip** |

## 目录

| 路径 | 内容 |
|---|---|
| `docs/step-log.md` | 每一步做了什么、命令、结果（时间顺序） |
| `docs/status.md` | 对照 `hardware-validation` 的 65 个功能行：结论 + 证据文件 + 上游 issue |
| `findings/` | 每个有意义的发现单独一篇（含复现步骤和上游对应 issue） |
| `docs/upstream.md` | 已经提交到上游的 issue / 评论 / PR 清单 |
| `evidence/NN-*/` | 原始输出，按子系统分目录 |
| `scripts/j704-collect.sh` | 收集诊断和 GPU 测试输出 |
| `scripts/portwatch.sh` | 三个 USB-C 口的插拔观测器 + `--summarise` 摘要 |
| `scripts/40-usbmuxd-access.rules` | 让 usbmuxd 能打开 iPhone 设备的 udev 规则 |
| `scripts/spk-accept-ranges-shim.py` | 绕过 Apple CDN 缺失 `Accept-Ranges` 的扬声器升级 shim |
| `scripts/j704-scrub.sh` | 脱敏文本证据，图片和二进制文件需单独检查 |

## 结论速览

**已实测可用**。手工 UKI 启动 KDE 和全部 10 个 CPU 核心，内屏可切换刷新率。OpenGL 4.6 和 Vulkan 1.4 均识别 Apple M5，Wayland vkmark 得分 16640。内置扬声器在 speakerguardd-v2 升级及自检后有声，三个 USB-C 口插入数据设备时都能枚举。

**已知故障**。默认 Limine 直接引导只启用一个 CPU，菜单在刷新 initramfs 时还能覆盖手工 UKI 入口。当前内核无法使用 Touch ID 或 SEP，专用 AES 引擎也未绑定。

**部分验证**。HDR、VRR、SME、MTE 和光追/网格着色有对应的能力或检测记录。硬件 ProRes 编码仍报错，当前加密根分区不开放 TRIM。键盘和触控板能操作，触控板偶有输入跳变。

**仍待验证**。外接屏、HDMI-CEC、MagSafe LED、SD、USB4/雷电链路和休眠唤醒。完整清单见 [硬件状态](docs/status.md)。

## 上游提交

- 工单：[启动黑屏 #551](https://github.com/aurora-silicon/alarm-aurora/issues/551)（含 [菜单覆盖复现](https://github.com/aurora-silicon/alarm-aurora/issues/551#issuecomment-7437788264)）、[Touch ID #4496](https://github.com/aurora-silicon/linux/issues/4496)、[USB #4499](https://github.com/aurora-silicon/linux/issues/4499)（已更正并关闭）、[扬声器升级 #346](https://github.com/aurora-silicon/speakerguardd/issues/346)。
- 数据点评论：[#4107](https://github.com/aurora-silicon/linux/issues/4107#issuecomment-7437007115)（AES）、[#4094](https://github.com/aurora-silicon/linux/issues/4094#issuecomment-7437007470)（媒体引擎）、[#4110](https://github.com/aurora-silicon/linux/issues/4110#issuecomment-7437007898)（AOP 传感器）、[#1633](https://github.com/aurora-silicon/linux/issues/1633#issuecomment-7437008316)（内屏模式）
- 验证板 [PR #6](https://github.com/aurora-silicon/hardware-validation/pull/6) 已合并。41 项中 21 项可用、15 项部分可用、4 项故障、1 项未测。

## 复现

```bash
git clone https://github.com/wyr1028/j704-m5-linux-report.git && cd j704-m5-linux-report
./scripts/j704-collect.sh ~/j704-evidence
./scripts/j704-scrub.sh ~/j704-evidence
```

依赖包含 Python 3、aurora-diag、cpu-x、vulkan-tools、mesa-utils、v4l2-utils、libva-utils、alsa-utils、nvme-cli、vkmark、perf 和 libinput。采集器会运行测试并写入指定输出目录。此前的 fio 和 TRIM 实验结果保留在证据目录。

## 说明

- 本仓库是**证据仓库**，不是补丁。发现的问题按 Aurora 的 issue 规则提交到上游对应仓库（链接见 `docs/status.md`）。
- 当前目录的文本证据已脱敏，摄像头只保留测试统计。发布新的抓帧、日志或设备信息前，检查个人信息和设备标识。
- 未做逆向工程；结论仅来自运行公开工具后的输出。
