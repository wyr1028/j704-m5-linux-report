# MacBook Pro 14" M5 (J704) — Linux/Aurora 逐项验证记录

在这台机器上跑出来的 Linux 硬件验证数据，每一步都有原始输出。

**身份声明**：作者**一名大学生、Linux 初学者**，装 Linux 只是自用；下面所有结论都是“命令打印了什么就写什么”，不是诊断，也不懂这些子系统的内部实现。英文不是母语，**所有英文提交（issue / 评论 / PR）里都写明了：观测和判断是本人做的、英文措辞由助手润色**，请以上游日志为准而不是文字。我不懂内核、设备树、GPU 驱动、启动链这些内部机制。本仓库里的每个结论都来自"运行命令 + 看输出 + 对照上游文档"，判断标准是"命令输出显示什么就写什么"，看不懂的地方直接标"未验证"。所有命令和输出都在 `evidence/`，可以自己复跑。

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
| `scripts/collect.sh` | 一次性收集全部证据（只读） |
| `scripts/portwatch.sh` | 三个 USB-C 口的插拔观测器 + `--summarise` 摘要 |
| `scripts/40-usbmuxd-access.rules` | 让 usbmuxd 能打开 iPhone 设备的 udev 规则 |
| `scripts/spk-accept-ranges-shim.py` | 绕过 Apple CDN 缺失 `Accept-Ranges` 的扬声器升级 shim |
| `scripts/scrub.sh` | 发布前抹掉序列号/MAC/SSID/IP/UUID |

## 结论速览

**能用**：内屏 3024x1964@120Hz（6 档刷新率可切）、亮度、刘海避让、HDR 开关（DCP LTM 块加载）、GPU（Vulkan 1.4 / GL 4.6，vkmark 16640）、硬件解码 **H264 + VP9 + AV1**（都走 `/dev/video15` avd，AV1 解码时还自动用上 scaler）、硬件编码 H264/HEVC、摄像头（1280x720 / 1440x1080 抓帧）、麦克风阵列、Wi-Fi 5GHz、蓝牙适配器、键盘/触摸板、键盘背光、SMC 传感器/风扇/电池（含充电上限接口）、电源三档、CPU 两簇 DVFS（满载 4608/3048，空闲 300/1992）、perf 十核全通、**SME/SME2 指令、MTE 内核检测到并保留 tag storage**、NVMe（读 10.4 / 写 15.6 GiB/s）、CPU-X。

**不行**：Touch ID 与 SEP（M5 设备树里没有 SEP 节点，`aurora-touchid-setup` 直接 failed）、专用 AES 引擎（没有 `apple-aes` 驱动，走 ARM CE）、**USB 总线完全没有枚举**（`lsusb` 空、无 `usb_host`/`udc`，所以 USB-C 数据/雷电全部不可用）、HDMI-CEC（无 `/dev/cec*`）、安装器默认引导（只起 1 个 CPU）。

**部分**：内置扬声器（`speakerguardd` 被 mask，内核锁着）、ProRes 编码（`prores_v4l2m2m` EINVAL）、TRIM（加密根分区没有 `allow_discards`）、6 GHz 未实测关联（phy 有 Band 4）、深度 idle（只有 WFI）、VRR（驱动 `vrr_capable=1`，KWin 6.8.2 没有开关）、JPEG 编码、Center Stage 全分辨率。

**没条件测**：外接屏 / HDMI / MagSafe LED / SD 卡 / 高阻耳机 / 雷电扩展坞 / 睡眠唤醒 / 12MP Center Stage 全分辨率。

## 上游提交

- 新 issue：[linux#4496](https://github.com/aurora-silicon/linux/issues/4496)（Touch ID/SEP setup 不跳过）、[linux#4499](https://github.com/aurora-silicon/linux/issues/4499)（没有任何 USB 总线）
- 数据点评论：[#4107](https://github.com/aurora-silicon/linux/issues/4107#issuecomment-7437007115)（AES）、[#4094](https://github.com/aurora-silicon/linux/issues/4094#issuecomment-7437007470)（媒体引擎）、[#4110](https://github.com/aurora-silicon/linux/issues/4110#issuecomment-7437007898)（AOP 传感器）、[#1633](https://github.com/aurora-silicon/linux/issues/1633#issuecomment-7437008316)（内屏模式）
- 验证板 PR：[hardware-validation#6](https://github.com/aurora-silicon/hardware-validation/pull/6)（39 行 + 认领 board）

## 复现

```bash
git clone https://github.com/<you>/j704-m5-linux-report && cd j704-m5-linux-report
./scripts/collect.sh ~/j704-evidence     # ~3 分钟，只读
./scripts/scrub.sh ~/j704-evidence       # 发布前必跑
```

依赖：`aurora-diag cpu-x vulkan-tools mesa-utils v4l2-utils libva-utils alsa-utils fio nvme-cli vkmark perf libinput`（Arch Linux ARM + aurora 仓库）。

## 说明

- 本仓库是**证据仓库**，不是补丁。发现的问题按 Aurora 的 issue 规则提交到上游对应仓库（链接见 `docs/status.md`）。
- 不包含任何序列号、ECID、UDID、密钥、校准数据、原始设备树或 Apple 二进制/固件/调音内容。
- 未做逆向工程；结论仅来自运行公开工具后的输出。
