# 已提交到上游的内容

## 0. 每条提交都带的身份声明

所有 issue、issue 评论和 PR 正文末尾都统一加了这一段（英文，原文如此）：

> **About this report:** I am a university student, not a developer. I installed Linux on my own laptop to use it for study; I am reporting what the commands printed, and I do not understand how these subsystems work internally, so nothing below is a diagnosis. English is not my first language: I chose the observations and used an assistant to phrase them, so please trust the logs over the wording. If something is wrong or too vague, tell me what to run and I will run it and report back.

第二段（同样加在每条提交里）：

> **If these reports get in the way of normal project work:** comment here and I will close them myself, no discussion needed. I would rather lose the report than slow the project down.

关于联系方式：GitHub 资料里没有公开邮箱（`gh api user` 的 `email` 为 `null`），本机 git 用的是 `wyr1028@users.noreply.github.com`，那是归属标记、不是能收信的邮箱。所以承诺写在**线程里留言**这一种方式上——别人在他的 issue/PR 下评论时，GitHub 会自动发通知邮件给他，效果等同于"发邮件叫我"。如果要写真实邮箱，把那一段换成邮箱地址即可（3 处 issue/评论模板 + PR 正文 + 本文件）。

两点说明：

- **只写"用助手润色了英文"，不写具体模型/工具名。** Aurora 的 `agent-guidelines` 有一条硬规则（`policy/pr-structure.md` 第 3 条，由 `pr-text` 检查强制）：PR 标题、正文、评论和 commit 里不能出现工具/模型署名、`Assisted-by:`、`Generated with` 之类。现在这样写，`pr-text.sh` 在本地跑过是通过的（输出 `PR text follows ... policy/pr-structure.md`），读者也能知道英文不是本人写的。
- **commit message 里不能加这段**：同一条硬规则要求 commit 只带人类作者和 `Signed-off-by`，所以声明只放在 issue / 评论 / PR 正文里。


按 Aurora 的规则（`agent-guidelines`：一个问题一个 issue、先搜重复、证据公开、标题与正文不写工具/模型署名、不含序列号/ECID/校准数据）提交的清单。

## 1. 新 issue

| 位置 | 标题 | 内容 |
|---|---|---|
| [linux#4496](https://github.com/aurora-silicon/linux/issues/4496) | `apple_sep: aurora-touchid-setup fails on T8142-J704 (M5) where the SEP node and device identity are absent` | 本机无 SEP 节点、无设备身份（`chosen` 里没有任何身份属性），`aurora-touchid-setup` 每次启动退出码 2，应该在无 SEP 的板子上跳过；附带 `pam_fprintd` 的副作用日志 |
| [linux#4499](https://github.com/aurora-silicon/linux/issues/4499) | `usb: T8142-J704 enumerates no USB bus (dwc3_apple binds three controllers, no xhci HCD or UDC)` | 三个控制器都绑到 `dwc3_apple`，但 `usb-role-switch` 没有 role、没有 `usb_host`/`udc`、`lsusb` 空；同时 `usb@* ↔ phy@* ↔ usb-pd@*/connector ↔ dcp/typec-routes` 之间全是 `Fixed dependency cycle(s)` |

## 2. 在已有 issue 下补数据点

| 位置 | 追加的内容 |
|---|---|
| [linux#4107](https://github.com/aurora-silicon/linux/issues/4107#issuecomment-7437007115) — `apple-aes: enable T6050 and T8142-J704` | `/proc/crypto` 无 `apple-aes`，实际走 `xts-aes-ce`（priority 300），aes-xts-256 2950/2995 MiB/s。这条 issue 落地后本机是可复测的 J704 用例 |
| [linux#4094](https://github.com/aurora-silicon/linux/issues/4094#issuecomment-7437007470) — 媒体引擎各行 | J704 上 AVD 解码正常、AVE 的 h264/hevc 编码正常；ProRes `EINVAL`；JPEG 节点在但 `mjpeg_vaapi` 返回 `ENOSYS`；scaler 未跑 |
| [linux#4110](https://github.com/aurora-silicon/linux/issues/4110#issuecomment-7437007898) — M5 家族 AOP accel/gyro DT 节点 | 环境光 869 lux、色温 4017 K、开合角 117° 正常；accel/gyro 节点确实缺失 |
| [linux#1633](https://github.com/aurora-silicon/linux/issues/1633#issuecomment-7437008316) — 14.7 内屏只有一个模式 | 反向数据点：本机 mini-LED 内屏有 6 档模式（120/60/59.94/50/48/47.95），120↔60 往返切换无 DCP assert；`modetest` 显示该 connector 的 `vrr_capable=1`、`max bpc=12`，但 KWin 6.8.2 没有设置入口 |
| [linux#4117](https://github.com/aurora-silicon/linux/issues/4117#issuecomment-7437069124) — HDMI-CEC connector-type | 本机没有 `/dev/cec*`；并提示 USB 侧同样卡在 devlink 循环里（#4499），可能要一起看 |
| [linux#4111](https://github.com/aurora-silicon/linux/issues/4111#issuecomment-7437069446) — 摄像头隐私指示灯 | `/sys/class/leds/` 里没有任何 camera indicator 设备；而 ISP 是绑定的、能抓帧，缺的只是指示灯那一段 |

## 3. 硬件验证板 PR

| 位置 | 内容 |
|---|---|
| [hardware-validation#6](https://github.com/aurora-silicon/hardware-validation/pull/6) | `j704: first validation pass on linux-aurora 7.3.0-1-53 / aura 1.0.0b19`：填 **41 行（22 ✅ / 13 ⚠️ / 6 ❌）**，并把 `boards.yml` 的 `tester` 设为 `wyr1028`。每行都带本仓库的公开证据链接、内核版本、aura 版本；`tools/hv check` 通过 |

## 4. 有意没有提交的

| 内容 | 原因 |
|---|---|
| `speakerguardd` 被 mask | 这是内核互锁下的**安全默认行为**，不是驱动 bug；已在 `findings/02` 记录并指向 omarchy-aurora#10 / speakerguardd#274 |
| `fstrim` 不支持 | dm-crypt 没开 `allow_discards` 是安装时的安全默认值，属于配置选择；已在 `findings/05` 记录 |
| 仅"扩展暴露"的光追/mesh、仅"设备绑定"的 ANE | 已在板子 PR 里标 `partial` 并写明"未跑实际负载"，不单独开 issue |
| Geekbench 6 分数 | Preview 版会强制上传公开成绩，本机没有代为决定；需要人自己跑 |
