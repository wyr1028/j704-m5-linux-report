# J704 状态表（对照 `hardware-validation/Boards/j704.md` 的 65 行）

图例：✅ 正常 · ⚠️ 部分/有缺口 · ❌ 不工作 · ⬜ 未测 · ➖ 本机无此硬件

这是按日期和内核组合保留的验证记录，不是实时支持承诺。最新硬件行见 [上游验证板](https://github.com/aurora-silicon/hardware-validation/blob/main/Boards/j704.md)；后续启动修复、匹配树的 RTC 唤醒和外屏 trace 见仓库首页的证据更新。

版本固定为：内核 `7.3.0-1-53-ARCH`（`linux-aurora 7.3.0.aurora1-53`，Linux pin `1675a62307d2a1033e06be35d8b2a97b06600701`，取自 ALARM release 53 的 PKGBUILD）、aura `1.0.0b19`、U-Boot `2026.07-g0eb95ea82e8a`、stub `27.2`（`26B123`）、Mesa `26.3.0-devel git-d1c183b2c3`、`aurora-diag 0.5.0`。表中所有"证据"路径都相对于本仓库 `evidence/`。

| # | 功能行 | 状态 | 证据 | 上游 | 备注 |
|---|---|---|---|---|---|
| 1 | Boot to desktop (default cmdline) | ❌ | `13-crypto/crypto-aes-and-boot.txt` | [alarm-aurora#551](https://github.com/aurora-silicon/alarm-aurora/issues/551) | **已核实**：安装器的 `protocol: linux` 条目仍报 `ctxr-execmem: kernel image [...] does not fit window` 与 `unusable window: keeping the secondary CPUs offline`（ESP 上的 `j704boot.log`/`j704kern.log`）；本机走 `protocol: efi` 的 UKI 则 `execmem-confine ... enforcing`、CPU 0-9 全在线 |
| 2 | On the 27.2 stub | ✅ | `01-machine/machine.txt` | — | `os-fw-version` / `system-fw-version` 都是 27.2，桌面正常 |
| 3 | Internal display + brightness | ✅ | `03-display/backlight.txt`, `hdr-vrr.txt` | — | 3024x1964，`apple-panel-bl` max 600；30/100/75% → 181/600/450 |
| 4 | Panel refresh rates | ✅ | `03-display/refresh-switch.txt` | 参考 [#1633](https://github.com/aurora-silicon/linux/issues/1633)（本机不适用） | 6 档模式：120 / 60 / 59.94 / 50 / 48 / 47.95；120↔60 往返两次无 DCP 崩溃 |
| 5 | VRR（内屏自适应同步） | ⚠️ | `03-display/hdr-vrr.txt` | [#1633](https://github.com/aurora-silicon/linux/issues/1633), [#4405](https://github.com/aurora-silicon/linux/issues/4405) | `aurora-diag status` 说面板 VRR capable；但 KWin 6.8.2 的 `kscreen-doctor` 没有 vrrPolicy 参数，DCP mode_set 日志 `VRR=NO`。**无法从桌面开启，是否真支持未验证** |
| 6 | HDR（内屏 XDR / 局部调光） | ⚠️ | `03-display/hdr-vrr.txt` | — | `hdr.enable` 接受并切换成功，DCP 加载 LTM 的 IMem/DMem、`ltm_en 1`。**没有用参考片源做视觉验证**，亮度/色域是否达标未知 |
| 7 | Notch / 刘海避让 | ✅ | `03-display/diag-notch.txt` | — | `notch 74 px (apple,notch-height)`，桌面区域不被相机区压住 |
| 8 | External display (USB-C/TB/HDMI) | ⬜ | — | — | 没有线/显示器 |
| 9 | Multiple external displays（最大数） | ⬜ | — | — | 同上；板子写最大 2 台 |
| 10 | HDMI port: native output | ⬜ | `05-audio/cards.txt` | [#4117](https://github.com/aurora-silicon/linux/issues/4117) | 无 HDMI 设备；但 ALSA 里 `HDMI` 声卡已枚举 |
| 11 | HDMI 8K60 / 4K240 / VRR | ⬜ | — | — | 无条件 |
| 12 | Audio over HDMI / DP（含多声道） | ⬜ | `05-audio/cards.txt` | — | `HDMI`、`USBC` 两个 DCP 音频卡已出现（card 8/9），无接收端 |
| 13 | GPU full clocks + GL/Vulkan | ✅ | `04-gpu/*`, `15-bench/*` | — | Vulkan 1.4.363 Borealis（Honeykrisp 派生）、GL 4.6 core/compat、GLES 3.2；vkmark 16640 |
| 14 | GPU 光追 + mesh shading | ⚠️ | `04-gpu/vulkan-ray-mesh.txt` | — | 扩展已公开（`VK_KHR_ray_query` rev 1、`VK_KHR_acceleration_structure` rev 13、`VK_EXT_mesh_shader` rev 1），但**只验证扩展暴露，没跑实际 payload**（上游评审据此要求记为部分） |
| 15 | GPU Neural Accelerators（每核矩阵单元） | ⬜ | — | — | 没有可用的用户态负载 |
| 16 | Speakers (speakerguardd v2) | ✅ | `05-audio/speakers-working.txt`, `speakers-investigate.txt` | [speakerguardd#346](https://github.com/aurora-silicon/speakerguardd/issues/346)（CDN 探测） | 出厂时 `speakerguardd` 被 gate 拦住（`/var/lib/aurora-speaker-upgrade/interface` 不是 `v2`），内核互锁锁住扬声器。用 `aurora-speaker-upgrade`（配一个只放宽 `Accept-Ranges` 探测的 shim）切到 v2 后：`speakerguardd-v2` running、`amps 1`、默认 sink `sgv2.voicing.j704`，**实测有声音** |
| 17 | Headphone jack | ⬜ | `05-audio/diag-audio.txt` | — | 声卡与 `Headphone Switch` 控制存在，没插耳机 |
| 18 | High-impedance headphones（1.25/3 V RMS） | ⬜ | — | — | 无高阻耳机 |
| 19 | Microphones（HQ 默认） | ✅ | `05-audio/mic-record.txt` | — | card0 `AppleJ704HPAI` 的 `Microphone Array` 3 s 录完，mean −73.5 dB / max −45.5 dB（环境噪声，未对着说话） |
| 20 | Mic 合盖硬件断开 | ⬜ | — | — | 需要合盖，未做 |
| 21 | Camera | ✅ | `06-camera/frame-stats.txt`, `formats.txt` | — | 1280x720 / 1440x1080 抓帧成功；**用户本人看着实时预览确认画面正常**（ffplay 预览，2026-12-05 19:51） |
| 22 | 12MP Center Stage / Desk View | ⚠️ | `06-camera/formats.txt` | [#4398](https://github.com/aurora-silicon/linux/issues/4398) | ISP 暴露 1280x720 与 1440x1080 两档 NV12 抓取（30/25/24/20/15 fps）；全分辨率、自动构图、Desk View 未验证 |
| 23 | Wi-Fi | ✅ | `07-wireless/iw-link.txt` | — | BCM4388/6，固件 `23.10.1042.0.41.51.242`，5 GHz 关联 |
| 24 | Wi-Fi 6 GHz 频段 | ⚠️ | `07-wireless/bands-detail.txt` | [#4371](https://github.com/aurora-silicon/linux/issues/4371)（N1，不同芯片） | `iw phy` 有 **Band 4**（6105/6115 MHz 等）；手里没有 6 GHz AP，没做关联 |
| 25 | Bluetooth | ⚠️ | `07-wireless/bt.txt` | — | `hci_bcm4377` powered，5 个已配对设备；**测试期间没有实际连接** |
| 26 | Keyboard, trackpad, Force Touch | ⚠️ | `08-input/*` | — | MTP 4/4 绑定，键位/触摸板可用；但 `journalctl -p err` 有 `Libinput: Apple MTP multi-touch: kernel bug: Touch jump detected and discarded`（偶发跳点，见 `findings/06-touchpad-touch-jump.md`） |
| 27 | Touch ID（内置） | ✅ | `14-sep-touchid/touchid-sudo-lockscreen.txt`, `touchid-works.txt` | — | **可用**：`apple_sep 30a600000.sep` 绑定（profile `T8142/J813, J815`）、`/dev/sep-bio`、校准与根密钥生成、`fprintd-enroll -f right-index-finger wyr` 完成；**本人已用指纹解锁 sudo 和锁屏**。PAM 里 `pam_fprintd` 在 `sudo`/`polkit-1`/`login`/`su`（没有 `/etc/pam.d/kde`，锁屏走其中之一）。前提：启动的设备树要带 SEP 节点（release DTB 没有，由 [PR #3791](https://github.com/aurora-silicon/linux/pull/3791) 承载） |
| 28 | Touch ID（外接妙控键盘） | ⬜ | — | — | 无外接键盘 |
| 29 | Touch ID 合盖禁用 | ⬜ | — | — | 依赖 27，未做 |
| 30 | Secure Enclave（mailbox / secure storage / TRNG） | ✅ | `14-sep-touchid/touchid-works.txt` | — | `apple_sep` 绑定 `30a600000.sep`，identity keybag provisioned，12 个 endpoint（含 sbio/sks/xars），keystore open，xART writes enabled |
| 31 | SMC：传感器/风扇/电源键/合盖/RTC 唤醒 | ✅ | `09-smc-power/*` | — | 68 路温度、风扇 1 个（空闲 0 rpm）、power/lid 事件、macsmc-rtc 都绑定；**RTC 唤醒未单独验证** |
| 32 | SMC 电池 + 充电 | ✅ | `09-smc-power/upower.txt` | — | 56% charging，61 循环，健康 96.3%；`charge_control_end_threshold` 存在（当前 100），`charge_behaviour` 支持 auto/inhibit-charge/force-discharge/auto-discharge |
| 33 | MagSafe 3 + 指示灯 | ⬜ | `09-smc-power/power-meters.txt` | — | `macsmc-ac` online；灯的颜色要人眼确认 |
| 34 | USB-C PD（各口充电/快充/供电） | ⚠️ | `07-wireless/usb-cec-typec.txt` | — | 3 个 Type-C 口都是 dual-role（host[/device]、source[/sink]），`tps6598x` 供电在线；**三个口都 `waiting_for_supplier`、没有 partner**，逐口快充未测。三个口都插过手机，都供电正常（笔记本给手机 −2.3…−2.8 A）；"每个口给笔记本充电"仍未测 |
| 35 | 电源配置档 | ✅ | `09-smc-power/powerprofiles.txt` | — | performance / balanced / power-saver 三档，`platform_profile` 驱动 |
| 36 | CPU 频率伸缩 | ✅ | `10-cpu/cpufreq.txt`, `cpufreq-load.txt` | — | policy0 = cpu 0,7,8,9（300–4608 MHz），policy1 = cpu 1–6（300–3048 MHz）；**满载实测两簇都爬到 4608000 / 3048000，空闲回落到 300000 / 1992000** |
| 37 | CPU idle（深度 idle / 驻留） | ⚠️ | `10-cpu/cpuidle.txt` | — | 只有 state0/state1，**名字都是 `WFI`**，latency 1 µs —— 没有更深的簇级 idle 状态 |
| 38 | CPU 性能计数器 | ✅ | `10-cpu/perf.txt`, `perf-all-cores.txt` | — | `apple_t8142_pmu`：**10 个核逐个都能读** cycles/instructions（cpu0 1.81M / cpu8 1.76M cycles @0.1s） |
| 39 | Arm SME 矩阵单元 | ⚠️ | `10-cpu/sme-mte.txt` | — | `/proc/cpuinfo`：`sme sme2 sme2p1 smei16i64 smef64f64 smei8i32 smef16f32 smeb16f32 smef32f32 ebf16`；**只有 CPU flags，没有跑 SME 负载**（按评审记为部分） |
| 40 | 内存标记（EMTE / MTE，M5+） | ⚠️ | `10-cpu/mte-support.txt` | — | 内核日志 `detected: Memory Tagging Extension` + `Store Only MTE Tag Check`，保留 1 GB `mte-tag-storage`，`mte_allocate_tag_storage` 符号存在；**只有检测与预留，没有跑 MTE 程序**（按评审记为部分） |
| 41 | 睡眠 s2idle + 唤醒 | ⚠️ | `09-smc-power/sleep-state.txt`, `findings/13` | [linux#3791](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7440991876) | `mem_sleep` 只有 `s2idle`。原版 DT 下完成过一次 s2idle 周期；但在带 SEP 节点的 DT 上，s2idle 挂起会让 `apple_pmp` 协处理器崩溃（`apple_pmp 380500000.pmp: RTKit: co-processor has crashed`），之后触控板失去震动咔哒手感直到重启 |
| 42 | Deep sleep（SoC 断电）+ 唤醒 | ⚠️ | `findings/15-ff41-rtc-alarm-wake.md` | [linux#4531](https://github.com/aurora-silicon/linux/issues/4531), [#3791](https://github.com/aurora-silicon/linux/pull/3791), [#4365](https://github.com/aurora-silicon/linux/pull/4365) | **发布包仍不可用**：release DTB 没有 sleep 节点，`mem_sleep` 只有 `s2idle`。用 `main ff4104ce635` + #3791（并加上已合并的 #4365 PMU RTC 节点）构建的本地内核记录了深睡恢复；明确验证的回合包含 1 次电源键唤醒和 2 次 RTC 闹钟唤醒（8 s / 15 s，均在闹钟同一秒返回，`NUB.SPMI0.SW3`，两次闹钟回合将 `suspend_stats` 从 5/0 推进至 6/0、7/0，起始累计数包含同一启动内较早回合）；无 PMP/MTP 崩溃。触控板在使用时出现过 `MTP.DOCK.CHANNELS.AP0.IRQ` 提前唤醒 |
| 43 | 重启 / 关机 / watchdog | ⬜ | — | — | 没做受控重启实验 |
| 44 | Boot NVRAM 启动盘选择 | ⬜ | — | — | 未测试（涉及 NVRAM，谨慎） |
| 45 | NVMe（吞吐 / TRIM / 睡眠后 flush） | ⚠️ | `11-storage/*` | — | 原 fio 目标为 `/tmp/fio-test`，本机 `/tmp` 是 tmpfs，不能证明 NVMe 盘速；原始输出保留，实际磁盘吞吐未测；**`fstrim` 失败**：加密层没开 `allow_discards`，`dm-0 discard_max_bytes=0`（下层 nvme 支持）。睡眠后 flush 未测 |
| 46 | Neural Engine | ⚠️ | `12-codec/ane-usability.txt`, `ane.txt` | — | 内核侧就绪（`/dev/accel/accel0`、`ane_t6021` 绑定、`apple,t8142-ane` DT `okay`、ANE 固件内存与 3 个 DART 已建）；**用户态没有 t8142 驱动**：`omarchy-ane-smoke` → `no omarchy-ane driver for this chip`，`generation`/`firmware_version` 为 null，`jobs 0`。设备是 `root:accel 0660`，用户不在 `accel` 组 |
| 47 | 视频解码（AVD：H264/HEVC/VP9） | ✅ | `12-codec/decode-vaapi.txt`, `decode-vp9-av1.txt` | — | H264、VP9 都走 `decoding ... via /dev/video15 [avd]` |
| 48 | AV1 硬件解码 | ✅ | `12-codec/decode-vp9-av1.txt` | — | `decoding av1 via /dev/video15 [avd]`，用 libaom 生成的 640x360 码流解成功 |
| 49 | 视频编码（AVE：H264/HEVC）+ MCTF | ✅ | `12-codec/encode.txt` | — | `h264_v4l2m2m` / `hevc_v4l2m2m` 各产出 1.0 MB @720p60，`ffprobe` 读回正常；MCTF 未单独验证 |
| 50 | JPEG 编解码（硬件） | ⚠️ | `12-codec/encode-extra.txt` | — | `apple-jpeg` 两个节点（video12/14），输出格式 NV12/NV16/NV24/GREY；`mjpeg_vaapi` 返回 ENOSYS，**没有成功跑通编码** |
| 51 | ProRes 编解码（硬件） | ⚠️ | `12-codec/encode.txt` | [#4094](https://github.com/aurora-silicon/linux/issues/4094) | `apple-prores` / `apple-prores-decode` 节点存在；`prores_v4l2m2m` 用 `nv12` 与 `yuv422p10le` 都返回 `Invalid argument` |
| 52 | 硬件 scaler / 色彩转换（M2M） | ✅ | `12-codec/decode-vp9-av1.txt` | — | AV1 解码时 libva 自己选中 `/dev/video16 [Apple scaler/CSC]` 做格式转换，说明 M2M 通路实际被用到 |
| 53 | USB-C 数据 | ✅ | `07-wireless/usb-with-phone.txt`, `usb-topology.txt` | — | 插上手机后 xHCI 注册：Bus 001 480M root hub + 手机 `05ac:12a8`（High Speed），Bus 002 10000M root hub。**没有 partner 时总线不出现是 host 按需注册**（原先误判为故障，已撤回 linux#4499）。USB4/TB 仍未测（无坞站）（信任后 `idevicepair validate` 成功、`ideviceinfo` 读到 iPhone 17 Pro / iOS 27.2、`ipheth` 建出 `enu1c4i2`）。**三个口逐个测过，都能注册 host 并枚举手机**（typec port0=`40a280000` 左后靠 MagSafe、port1=`402280000` 左前靠耳机孔、port2=`41a280000` 右侧，位置名取自 DT 的 `USB-C Left-rear/Left-front/Right` 标签），换口后配对仍然有效 |
| 54 | Thunderbolt PCIe 隧道（坞站/NVMe 盒） | ⬜ | — | — | 无硬件 |
| 55 | Thunderbolt 隧道显示 | ⬜ | `07-wireless/usb-topology.txt` | — | 未用外接显示器或 USB4/雷电设备验证；USB-C 数据测试见上 |
| 56 | HDMI-CEC (`/dev/cec0`) | ⬜ | `07-wireless/usb-cec-typec.txt` | [#4117](https://github.com/aurora-silicon/linux/issues/4117) | 实测没有 `/dev/cec*`，但 #4117 的审计范围不含 J704，暂无覆盖本机的 tracker，所以上游板子上按“未测”记录，观测留在证据里。另：DT 写明 HDMI 由 ATC2 经 DP→HDMI 转换器驱动（ATC2 无连接器） |
| 57 | SDXC 读卡器 | ⬜ | — | — | 无 SD 卡 |
| 58 | AOP 传感器（环境光/色温/开合角/加速度/陀螺仪） | ⚠️ | `09-smc-power/diag-sensors.txt`, `01-machine/status.txt` | [#4110](https://github.com/aurora-silicon/linux/issues/4110) | 环境光 869 lux、色温 4017 K、开合角 117° 正常；**加速度计/陀螺仪设备树里没有节点**（内核有驱动） |
| 59 | 键盘背光 | ✅ | `08-input/kbd-backlight-test.txt` | — | `/sys/class/leds/kbd_backlight`，max 255；0/128/255 写入生效 |
| 60 | 摄像头隐私指示灯 | ⬜ | `07-wireless/usb-cec-typec.txt` | [#4111](https://github.com/aurora-silicon/linux/issues/4111) | `/sys/class/leds/` 里没有任何 camera indicator 设备；灯是否物理点亮要人眼看，未验证 |
| 61 | 硬件 AES 引擎（apple-aes） | ❌ | `13-crypto/crypto-aes-and-boot.txt` | [#4107](https://github.com/aurora-silicon/linux/issues/4107) | **已核实**：release DTB 里 `crypto@3a500c000`（`apple,t8142-aes`, `apple,aes`）写着 `status = "disabled"`；本机这次启动的 DT 里干脆没有 AES 节点；`apple-aes.ko` 能加载但绑定不到任何设备，`/proc/crypto` 无 `apple-aes`，块加密走 `xts-aes-ce`（aes-xts-256 4695/4684 MiB/s） |
| 62 | NFC（Stockholm SPMI） | ⬜ | — | [#4112](https://github.com/aurora-silicon/linux/issues/4112) | 没有 NFC 节点；未验证 |
| 63 | CPU 识别（CPU-X） | ✅ | `10-cpu/cpu-x.txt`, `lscpu.txt` | — | 10 核（4P@4608 + 6E@3048），簇与最大频率可读 |
| 64 | Geekbench 6 CPU | ⬜ | — | — | Preview 版会强制上传结果，本机没做（需要人决定是否公开分数） |
| 65 | Geekbench 6 GPU（Vulkan/OpenCL） | ⬜ | — | — | 同上；OpenCL 需要 rusticl |

统计：✅ 20 · ⚠️ 15 · ❌ 5 · ⬜ 1（这是已进上游板子的 41 行；本文件列出全部 65 行待测清单）
