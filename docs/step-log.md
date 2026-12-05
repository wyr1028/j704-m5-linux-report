# 逐步记录（step log）

所有操作按时间顺序。日期 2026-12-05，时区 UTC。命令按原样记录；输出摘要见 `evidence/` 对应文件。

## 0. 动机

一台 2025 款 MacBook Pro 14" M5（`apple,j704`）装 Arch Linux ARM + Aurora 内核。`aurora-silicon/hardware-validation` 里这块板子的 65 个功能行**全部是"未测"**，`tester` 字段为空。本机是社区里第一台提交完整数据点的 J704，所以把能测的都测一遍、按上游要求报上去。

## 1. 环境准备

| 步骤 | 命令 | 结果 |
|---|---|---|
| 修 pacman 镜像 | `pacman -Sy` 报 `core.db 404` | 镜像列表里清华 `archlinux/$repo/os/$arch` 对 aarch64 不存在；改为中科大/北外 `archlinuxarm/$arch/$repo`，`/etc/pacman.d/mirrorlist.bak` 备份 |
| 装诊断工具 | `pacman -S aurora-diag cpu-x python-yaml vulkan-tools mesa-utils v4l2-utils libva-utils alsa-utils fio nvme-cli vkmark perf libinput` | 全部成功；`aurora-diag` 来自 `aurora` 仓库 0.5.0-3 |
| 机器身份确认 | `aurora-diag machine` | `apple,j704` / `apple,t8142` / stub `27.2` (`26B123`) / m1n1 `1.0.0b19` |
| 全局体检 | `aurora-diag check` | 126 pass / 10 warn / **1 fail** / 19 skip |
| 子系统清单 | `aurora-diag status` | 34 works，6 absent |

## 2. 证据收集

初版采集器跑了 15 组（后续补录证据）。当时还包含磁盘写入基准和 TRIM，现版采集器已经移除这两项。分组：机器/启动/显示/GPU/音频/摄像头/无线/输入/SMC 电源/CPU/存储/编解码/加密/SEP/基准。

```bash
./scripts/j704-collect.sh ~/j704-evidence
# done: 98 files, 708K
```

## 3. 主动实验（会改变状态，跑完已复原）

| 实验 | 命令 | 结果 | 证据 |
|---|---|---|---|
| 亮度 | `kscreen-doctor output.eDP-1.brightness.{30,100,75}` | `apple-panel-bl` 181 / 600 / 450（max 600） | `03-display/hdr-vrr.txt` |
| 刷新率切换 | `kscreen-doctor output.eDP-1.mode.3024x1964@{120,60}` | 120 ↔ 60 两次往返成功，DCP 重新使能背光，无报错 | `03-display/refresh-switch.txt` |
| HDR | `output.eDP-1.hdr.enable` / `.disable` | 接受并切换成功；DCP 加载 LTM 的 IMem/DMem，`ltm_en 1`（局部调光通路） | `03-display/hdr-vrr.txt` |
| VRR | `output.eDP-1.vrrPolicy.always` | KWin 6.8.2 不认识该参数；DCP mode_set 日志 `VRR=NO` | `03-display/hdr-vrr.txt` |
| 键盘背光 | `echo N > /sys/class/leds/kbd_backlight/brightness` | 0 / 128 / 255 三档可写（max 255） | `08-input/kbd-backlight-test.txt` |
| 摄像头 | `ffmpeg -f v4l2 -i /dev/video0 -frames:v 1` | 1280x720 MJPEG，61 KB，YAVG 40.8 / YMAX 255 / SATAVG 4.9（不是黑帧） | `06-camera/frame-stats.txt` |
| 麦克风 | `arecord -D plughw:0,0 -f S16_LE -r 48000 -c 2 -d 3` | 3 s 正常录完，mean -73.5 dB / max -45.5 dB（只有环境噪声，未对着说话） | `05-audio/mic-record.txt` |
| 硬件解码 | `ffmpeg -hwaccel vaapi -hwaccel_device /dev/dri/renderD128` | `libva-v4l2request: decoding h264 via /dev/video15 [avd]`，0.12 s | `12-codec/decode-vaapi.txt` |
| 硬件编码 | `-c:v h264_v4l2m2m` / `hevc_v4l2m2m`（必须先 `format=nv12`） | 两个 1.0 MB 文件，`ffprobe` 读回 60 帧正常 | `12-codec/encode.txt` |
| ProRes 编码 | `-c:v prores_v4l2m2m` | `Invalid argument`，`yuv422p10le` 也一样 | `12-codec/encode.txt`, `encode-extra.txt` |
| 存储吞吐 | `fio` 顺序写/读、随机写/读，512 MiB，direct | 15.6 / 10.4 GiB/s 顺序，3.4 GiB/s 随机写，2.3 GiB/s 随机读 | `11-storage/fio-summary.txt` |
| TRIM | `fstrim -v /` | `the discard operation is not supported`；`dm-0 discard_max_bytes=0`，dm 表里没有 `allow_discards`（下层 nvme 支持） | `11-storage/discard.txt` |
| CPU 加密 | `cryptsetup benchmark --cipher aes-xts --key-size 256` | 2950 / 2995 MiB/s；`/proc/crypto` 里没有 `apple-aes`，实际走 `xts-aes-ce` | `13-crypto/aes-bench.txt`, `aes-driver.txt` |
| GPU 基准 | `vkmark --winsys=wayland -b :duration=5` | **Score 16640**（各场景 15.8k–17.8k FPS） | `15-bench/vkmark-wayland.txt` |
| perf 计数器 | `perf stat -e cycles,instructions`，`taskset -c {0,8}` | 两个簇都能读（`apple_t8142_pmu`），cpu0 102k cycles / cpu8 92k cycles | `10-cpu/perf.txt` |

## 4. 关键结论的产生方式

| 结论 | 依据 |
|---|---|
| Touch ID / SEP 不可用 | `ls /dev/sep*` 无设备；`/proc/device-tree` 里没有 SEP 节点；`aurora-touchid-setup` 退出码 2，日志：`the running Mac does not identify itself (CHIP, ECID and serial number)`（证据只引用这一行，不含任何标识数据） |
| 扬声器被锁 | `systemctl status speakerguardd` → `masked`，`/etc/systemd/system/speakerguardd.service -> /dev/null`；`aurora-diag status`：`speakers stay locked by the kernel` |
| 专用 AES 未启用 | `/proc/crypto` 无 `apple-aes`；`xts-aes-ce` priority 300 在实际使用；`cryptsetup benchmark` 数字与 ARM CE 相符 |
| 深度 idle 缺失 | `cpu*/cpuidle/state*` 只有 state0/state1，名字都是 `WFI`，latency 1 µs |
| 6 GHz 存在但未关联 | `iw phy` 有 `Band 4`，列出 6105/6115 MHz；当前关联 5180 MHz（5 GHz） |
| accel/gyro 缺失 | `aurora-diag status`：`no accel/gyro node under /soc/aop@390c00000 in the live device tree` |
| 触摸板偶发跳点 | `journalctl -b -p err`：`Libinput: event5 - Apple MTP multi-touch: kernel bug: Touch jump detected and discarded.` |

## 5. 归档与提交

| 步骤 | 说明 |
|---|---|
| 证据脱敏 | `scripts/j704-scrub.sh`：当前主分支文本已重新脱敏；公开摄像头证据保留帧统计 |
| 建仓库 | `gh repo create j704-m5-linux-report --public`（本仓库） |
| 报上游 | 先读 `agent-guidelines`（issue 结构、PR 结构、无工具/模型署名、不含序列号/ECID/校准数据），再搜重复：新开 1 个 issue（linux#4496）、在 4 个已有 issue 下补数据点、给 `hardware-validation` 提 1 个 PR（39 行 + `tester`）。清单见 `docs/upstream.md` |
| 板子 PR 校验 | `python3 tools/hv check` → `ok`；提交信息带 `Signed-off-by`，正文按 What / Tested / Risk / Not yet + 折叠 Details/Evidence 写 |

## 6. 第二轮：把"未测"再往前推（同日稍晚）

| 实验 | 命令 | 结果 | 证据 |
|---|---|---|---|
| VP9 硬件解码 | `ffmpeg -hwaccel vaapi ... /tmp/t_vp9.webm` | `decoding vp9 via /dev/video15 [avd]` | `12-codec/decode-vp9-av1.txt` |
| AV1 硬件解码 | `ffmpeg ... -c:v libaom-av1` 生成码流后用 vaapi 解 | `decoding av1 via /dev/video15 [avd]`，并且 libva 自动选中 `/dev/video16 [Apple scaler/CSC]` 做格式转换 | 同上 |
| perf 全核 | `taskset -c N perf stat -e cycles,instructions`，N=0..9 | **10 个核全部可读** | `10-cpu/perf-all-cores.txt` |
| 频率爬升 | 12 个 `while :` 占满后读 `scaling_cur_freq` | policy0 → 4608000（max）、policy1 → 3048000（max）；空闲回 300000 / 1992000 | `10-cpu/cpufreq-load.txt` |
| MTE | `journalctl -k | grep -i mte`、`/proc/kallsyms`、`chosen/aurora,mte-tag-storage` | `detected: Memory Tagging Extension` + `Store Only MTE Tag Check`；保留 1 GB `mte-tag-storage`；`mte_allocate_tag_storage` 存在 | `10-cpu/mte-support.txt` |
| USB 现状 | `lsusb -t`、`ls /sys/bus/usb/devices`、`/sys/class/usb_host`、`/sys/class/udc`、`usb_role` | **完全没有 USB 总线**；`dwc3_apple` 绑定 3 个控制器但 `usb-role-switch` 没有 role、`typec port*/partner` 为空；日志只有 `Fixed dependency cycle(s)` | `07-wireless/usb-*.txt` |
| HDMI-CEC | `ls /dev/cec*` | 不存在 | `07-wireless/usb-cec-typec.txt` |
| 摄像头档位 | `v4l2-ctl -d /dev/video0 --list-formats-ext` | 1280x720 与 1440x1080，30/25/24/20/15 fps | `06-camera/formats.txt` |
| 指示灯 | `ls /sys/class/leds/` | 只有键盘背光与 input LED，没有 camera indicator | `07-wireless/usb-cec-typec.txt` |
| 充电接口 | `charge_control_end_threshold` / `charge_behaviour` | 100 / auto、inhibit-charge、force-discharge、auto-discharge 都在 | `07-wireless/usb-cec-typec.txt` |
| 待机功耗 | 30 次采样 `macsmc_battery/power1_input`（2 s 间隔） | 充电中平均 **−11.44 W**（−9.35 … −17.75），屏幕 75% 空闲 | `09-smc-power/idle-power.txt` |
| 面板 VRR 能力 | `modetest -c` | eDP-1 的 `vrr_capable: value 1`、`max bpc: 8–12`；但 KWin 侧没有设置入口（未尝试强行开启，避免 M5 Pro 上 #3107 那类 DCP 崩溃） | `03-display/kscreen.txt` |

第二轮补提：新 issue [linux#4499](https://github.com/aurora-silicon/linux/issues/4499)（无 USB 总线）、评论 [#4117](https://github.com/aurora-silicon/linux/issues/4117#issuecomment-7437069124)（CEC）与 [#4111](https://github.com/aurora-silicon/linux/issues/4111#issuecomment-7437069446)（摄像头指示灯）、板子 PR 行数从 39 增到 41 并把 AV1/VP9/MTE/scaler/USB/CEC 改判。

## 7. 身份与语言声明

要求：所有上游提交都说明"只是大学生、自用测试、不懂内部实现、英文不好（英文由助手写成）"。

做法：写一段固定英文声明，追加到 2 个 issue 正文、6 条 issue 评论和 PR 正文的可见部分（不是折叠区）。

```bash
# issue：读回正文 -> 追加 -> 改
gh issue view <N> --json body -q .body > /tmp/body.md && cat /tmp/body.md note.md > /tmp/new.md
gh issue edit <N> --body-file /tmp/new.md

# 评论：gh 没有编辑命令，走 REST
gh api -X PATCH repos/aurora-silicon/linux/issues/comments/<ID> -F body=@/tmp/new.md

# 本地用上游脚本验一遍 PR 正文
curl -sL https://raw.githubusercontent.com/aurora-silicon/.github/main/.github/aurora/pr-text.sh -o /tmp/pr-text.sh
PR_TITLE=... PR_BODY=... PR_CREATED=... PR_DRAFT=false bash /tmp/pr-text.sh
# -> PR text follows https://github.com/aurora-silicon/agent-guidelines/blob/main/policy/pr-structure.md
```

约束：`agent-guidelines` 硬规则不允许提交里出现工具/模型署名，所以声明里只写"英文措辞用了助手"，不写模型名；commit message 不放这段（硬规则要求 commit 只有人类作者 + `Signed-off-by`）。

## 8. "如果影响项目推进就请关掉"

要求在每条提交里加上"如果我这些提交/工作影响了项目正常进展，请发邮件给我，我自己关掉"。

实际情况：GitHub 资料没有公开邮箱（`gh api user` → `email: null`），`git config` 里是 `@users.noreply.github.com` 这种不可收信地址。所以用等价的、能真正生效的写法：

> **If these reports get in the way of normal project work:** comment here and I will close them myself, no discussion needed.

因为别人在他的 issue / PR 下留言时 GitHub 会给他发邮件通知，等于"发邮件叫他"，而地址不外露。

**决定：不公开邮箱。** 仓库正文、证据文件、issue、评论、PR 正文里都不出现任何邮箱地址（已用 `grep -rInE` 复查：仓库里只有 systemd unit 名比如 `dmodprobe@drm.service` 这类误匹配，没有真实地址；上游正文里 0 个）。

## 9. 按评审机器人要求修 PR（同日）

```
# 1) 41 行的 kernel 字段换成 ALARM release 53 的 Linux pin（逐行 tools/hv set ... --kernel 1675a623...）
python3 (遍历 status/j704.yml 重放 hv set)  -> rows 41 failed 0
python3 tools/hv check                      -> ok
git commit + git push -f fork j704-m5-validation

# 2) 三行改判 partial，两行换 tracker，一行改 untested
rows: gpu-rt-mesh/sme/mte -> partial；sep/touchid-internal -> linux#4496；hdmi-cec -> untested

# 3) PR 正文去掉"英文由助手润色"那句致谢
gh pr edit 6 --body-file pr-new.md
PR_TITLE=... PR_BODY=... PR_CREATED=... bash /tmp/pr-text.sh
# -> PR text follows https://github.com/aurora-silicon/agent-guidelines/blob/main/policy/pr-structure.md
```

结果：板上记录变成 `20 ✅ / 15 ⚠️ / 5 ❌ / 1 ⬜`，`tools/hv check` 与 `pr-text` 都通过，并在 PR 下回了一条说明。

**冲突说明**：上游 `pre-pr-checklist` 把 no AI attribution 列为硬规则，所以 PR 正文里关于"英文由助手润色"的那句被要求删除；issue 和评论里的身份说明（不含工具名）保留。

## 10. USB 判断修正（同日 19:38）

用户插上手机后复查，发现总线正常出现：

```
lsusb -t   -> Bus 001 xhci-hcd 480M root hub + Dev 002 05ac:12a8 (Imaging)
              Bus 002 xhci-hcd 10000M root hub
```

结论修正：**host 侧是按需注册**，没有 data-role partner 时不注册，之前几次检查只插着充电线，因此误判。处理：

```bash
# 撤回上游报告
gh issue comment 4499 --repo aurora-silicon/linux --body-file c4499.md   # 更正说明
gh issue close   4499 --repo aurora-silicon/linux --reason 'not planned'

# 板子上 usb 行 broken -> working
python3 tools/hv set j704 usb working --evidence .../usb-with-phone.txt --note "..."

# usbmuxd 拿不到设备节点权限：补 udev 规则
sudo install -m644 scripts/40-usbmuxd-access.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=usb --action=change
sudo systemctl restart usbmuxd
# -> /dev/bus/usb/001/002  crw-rw----+ usbmux usbmux；idevice_id -l 列出手机
# -> idevicepair pair 目前停在手机上的"信任此电脑"对话框，需要人点
```

### 10.1 信任后的完整验证

```
idevicepair validate   -> SUCCESS
ideviceinfo            -> iPhone 17 Pro / iPhone18,1 / iOS 27.2 (24B119) / V53AP / arm64e / CH/A
sudo modprobe ipheth   -> 建出 enu1c4i2（DOWN，手机热点未开）
```

没做：`ifuse` 文件浏览（缺 libfuse2）、`idevicescreenshot`（需 Developer Disk Image）、雷电坞站。

### 10.2 三个 Type-C 口逐个验证

口与控制器（`/sys/class/typec/port*/supplier:*usb*`）：port0→`40a280000.usb`、port1→`402280000.usb`、port2→`41a280000.usb`。

用 `setsid` 起一个每秒采样的后台监视器（`/tmp/portwatch2.sh`，避免被工具中断杀掉）：

```
19:42:53→19:43:19  p0=2 p1=0 p2=0  iphone_on=40a280000.usb
19:43:28→19:43:53  p0=0 p1=2 p2=0  iphone_on=402280000.usb
19:43:59→19:44:05  p0=0 p1=0 p2=2  iphone_on=41a280000.usb
```

三个口全部通过；换口后 `idevicepair validate` 仍 SUCCESS。测试期间充电器没插，笔记本一直在给手机供电。

注意点：这一轮 `port*/partner` 在 sysfs 里始终是空的（之前 19:38 出现过一次），所以判断"插在哪个口"可靠的办法是**看哪个控制器的 xHCI 注册了、手机挂在哪个控制器**，而不是看 partner 目录。

### 10.3 把口编号对应到机身位置

从 `aurora-silicon/linux` 的 `t8142-j704-usb.dtsi` 头部注释与节点 label 得到映射：

| typec | 控制器 | DT ATC | DT label | 位置 |
|---|---|---|---|---|
| port0 | `usb@40a280000` | ATC1 | `USB-C Left-rear` | 左、靠 MagSafe |
| port1 | `usb@402280000` | ATC0 | `USB-C Left-front` | 左、靠耳机孔 |
| port2 | `usb@41a280000` | ATC3 | `USB-C Right` | 右 |

ATC2 无连接器，经 DP→HDMI 转换器驱动 HDMI 口。用户描述的插拔顺序（左后 → 左前 → 右）与监视器记录的三段完全一致。

### 10.4 摄像头目视确认

用户要求看实时画面，用 `ffplay -f v4l2 -video_size 1280x720 -framerate 30 -i /dev/video0` 起预览窗口（`setsid` 后台启动，避免工具中断带走窗口）。用户确认"画面完全没问题"，因此板子上 camera 一行加注：抓帧 + 目视都通过。

## 11. 键盘背光改成自动（类似 macOS）

`aurora-kbd-light.service` 本来就是"跟随环境光 + 30 秒无按键变暗"的守护进程（`enabled`、active），默认阈值在明亮房间里会判定为 0%，所以看起来"没亮"。

加了 `/etc/default/aurora-kbd-light`（服务和 preset 都支持这个 EnvironmentFile）：

```
AURORA_KBD_LIGHT_ON_LUX=800      # 低于 800 lux 点亮
AURORA_KBD_LIGHT_OFF_LUX=1500    # 高于 1500 lux 熄灭
AURORA_KBD_LIGHT_FULL_LUX=50     # 低于 50 lux 全亮
AURORA_KBD_LIGHT_MIN_PERCENT=5
AURORA_KBD_LIGHT_MAX_PERCENT=100
AURORA_KBD_LIGHT_IDLE_PERCENT=0  # 30 秒无按键降到的亮度
AURORA_KBD_LIGHT_IDLE_SECONDS=30
```

重启服务后实测：`lux=205.9` → `brightness=132/255`（自动算出来的）。配置文件副本存在 `configs/aurora-kbd-light`。

### 10.5 Touch ID 可测性确认

用户问能不能测 Touch ID。结论：**没有可测对象**。

```
ls /dev/sep*                                 → 不存在
ls -d /sys/bus/platform/devices/*sep*        → 无
journalctl -k | grep apple_sep               → "no platform profile for this SoC; the SEP stays disabled"
lsmod | grep sep                             → apple_sep 已加载，但未绑定
fprintd-list wyr                             → net.reactivated.Fprint unit failed
aurora-xart status                           → "SEP profile none: the driver does not bind on this Mac"
```

即两个缺口：DT 无 SEP 节点 + 驱动无 T8142 的 platform profile。已在 linux#4496 补了这条评论。

## 12. Touch ID 其实能用（20:47 换 UKI 后）

用户把启动项换成 `/Aurora KDE (UKI) → boot():/j704new.efi`，该 UKI 的设备树带 `soc/sep@30a600000`（compatible `apple,sep`）。同一个内核包（7.3.0-1-53）立刻绑定：

```
apple_sep 30a600000.sep: SEP platform profile: T8142/J813, J815
apple_sep 30a600000.sep: ready in 1497 ms: 12 endpoints (cntl sbio ... stac), key store open
/usr/bin/aurora-touchid-setup: calibration mesacal-j704.bin: installed (missing)
                               root key  msrk-j704.bin:      installed (missing)
```

于是：

```bash
fprintd-enroll -f right-index-finger wyr
# enroll-stage-passed ×8 → enroll-completed
fprintd-list wyr
 - #0: right-index-finger
```

**修正**：linux#4496 的前提不成立（不是"驱动没有 T8142 profile"，而是我引导用的设备树没有 sep 节点），已在该 issue 下更正并关闭。

### 10.6 剩下两行 ❌ 的核实

**crypto-aes**：
```
# release DTB 里有节点，但被禁用
crypto@3a500c000 { compatible = "apple,t8142-aes", "apple,aes"; ... status = "disabled"; }
# 本机这次启动的 DT
ls /proc/device-tree/soc | grep -i aes   → 无
# 模块存在却能绑不上
ls /lib/modules/7.3.0-1-53-ARCH/kernel/drivers/crypto/apple-aes.ko
modprobe apple-aes; grep -c apple-aes /proc/crypto → 0
cryptsetup benchmark aes-xts-256 → 4695 / 4684 MiB/s（ARM CE）
```
结论：❌ 成立，且原因从"没有驱动"细化为"DT 节点 status=disabled"。已在 linux#4107 补评论。

**boot**：
```
/boot/efi/Aurora/j704boot.log: ctxr-execmem: kernel image [...] does not fit window [...]
                              ctxr-execmem: unusable window: keeping the secondary CPUs offline
本机（efi/UKI）:              execmem-confine: window ... enforcing; ... PASS；CPU 0-9 在线
```
结论：❌ 成立（安装器默认 `protocol: linux` 路径仍只起 1 个 CPU）。

## 13. 睡眠测试（s2idle）与脚本

平台能力（`/sys/power/mem_sleep`）：**只有 `[s2idle]`**，没有 `deep`，所以 macOS 那种"深度睡眠/断电睡眠"在这里**没法测**（上游 [linux#4397](https://github.com/aurora-silicon/linux/issues/4397) 一类的工作在推进）。能测的是 s2idle：
- `/sys/power/suspend_stats`: success=1, fail=0 → 之前已经成功睡醒过一次
- 新增 `scripts/sleep-test.sh`：记录时间/电量 → `rtcwake -m mem -s N`（自动唤醒）→ 输出睡了多久、掉了多少电、每小时功耗、挂起统计、内核日志

用法：

    ./scripts/sleep-test.sh 120     # 睡 2 分钟自动唤醒

注意：屏幕会锁，用密码或指纹解锁；万一不醒，长按电源 10 秒重开（默认项是能用的 UKI）。
