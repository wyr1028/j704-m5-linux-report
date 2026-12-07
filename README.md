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

## 证据更新

本仓库保留不同时期、不同内核/设备树组合的试验记录。旧失败记录不是当前系统的完整状态；实时支持数据见 [Aurora 硬件验证板](https://github.com/aurora-silicon/hardware-validation/blob/main/Boards/j704.md)和网站支持数据。

- `aurora-boot -29` 自动生成官方 UKI 默认入口后的回执，见 [启动问题历史](findings/08-default-boot-1cpu.md)。
- 匹配 ff41 内核/DTB 的电源键与 RTC 闹钟深睡唤醒证据，见 [手动唤醒](findings/14-ff41-deep-sleep-manual-wake.md)和 [RTC 闹钟](findings/15-ff41-rtc-alarm-wake.md)；不能据此声称原发布 DTB 已支持 deep。
- USB-C→DisplayPort 窗口拖动卡顿的 DCP/GPU 跟踪，见 [trace 说明](evidence/display-20261206/README.txt)和 [linux#4774](https://github.com/aurora-silicon/linux/issues/4774)。
- CPU 拓扑基线、已发布引导脚本包与最新源码的隔离回归测试，见 [后续证据](evidence/followup-20261206/README.txt)。
- 已签名 `linux-aurora -56` 的 J704 DTB 仍不含 SEP／sleep／actuator／tp-accel／PMU RTC／display-power 节点，包内也没有 MCTF；见 [release -56 检查](evidence/followup-20261207/README.txt)。
- 原 fio 使用 `/tmp/fio-test`，不能证明 NVMe 速度；见 [更正说明](findings/05-nvme-trim.md)。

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
