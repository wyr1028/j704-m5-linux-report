# 已提交到上游的内容

按 Aurora 的规则（`agent-guidelines`：一个问题一个 issue、先搜重复、证据公开、标题与正文不写工具/模型署名、不含序列号/ECID/校准数据）提交的清单。

## 1. 新 issue

| 位置 | 标题 | 内容 |
|---|---|---|
| [linux#4496](https://github.com/aurora-silicon/linux/issues/4496) | `apple_sep: aurora-touchid-setup fails on T8142-J704 (M5) where the SEP node and device identity are absent` | 本机无 SEP 节点、无设备身份（`chosen` 里没有任何身份属性），`aurora-touchid-setup` 每次启动退出码 2，应该在无 SEP 的板子上跳过；附带 `pam_fprintd` 的副作用日志 |

## 2. 在已有 issue 下补数据点

| 位置 | 追加的内容 |
|---|---|
| [linux#4107](https://github.com/aurora-silicon/linux/issues/4107#issuecomment-7437007115) — `apple-aes: enable T6050 and T8142-J704` | `/proc/crypto` 无 `apple-aes`，实际走 `xts-aes-ce`（priority 300），aes-xts-256 2950/2995 MiB/s。这条 issue 落地后本机是可复测的 J704 用例 |
| [linux#4094](https://github.com/aurora-silicon/linux/issues/4094#issuecomment-7437007470) — 媒体引擎各行 | J704 上 AVD 解码正常、AVE 的 h264/hevc 编码正常；ProRes `EINVAL`；JPEG 节点在但 `mjpeg_vaapi` 返回 `ENOSYS`；scaler 未跑 |
| [linux#4110](https://github.com/aurora-silicon/linux/issues/4110#issuecomment-7437007898) — M5 家族 AOP accel/gyro DT 节点 | 环境光 869 lux、色温 4017 K、开合角 117° 正常；accel/gyro 节点确实缺失 |
| [linux#1633](https://github.com/aurora-silicon/linux/issues/1633#issuecomment-7437008316) — 14.7 内屏只有一个模式 | 反向数据点：本机 mini-LED 内屏有 6 档模式（120/60/59.94/50/48/47.95），120↔60 往返切换无 DCP assert；VRR 是另一个独立缺口 |

## 3. 硬件验证板 PR

| 位置 | 内容 |
|---|---|
| [hardware-validation#6](https://github.com/aurora-silicon/hardware-validation/pull/6) | `j704: 39 rows from a first validation pass on linux-aurora 7.3.0-1-53`：填 39 行（19 ✅ / 16 ⚠️ / 4 ❌），并把 `boards.yml` 的 `tester` 设为 `wyr1028`。每行都带本仓库的公开证据链接、内核版本、aura 版本 |

## 4. 有意没有提交的

| 内容 | 原因 |
|---|---|
| `speakerguardd` 被 mask | 这是内核互锁下的**安全默认行为**，不是驱动 bug；已在 `findings/02` 记录并指向 omarchy-aurora#10 / speakerguardd#274 |
| `fstrim` 不支持 | dm-crypt 没开 `allow_discards` 是安装时的安全默认值，属于配置选择；已在 `findings/05` 记录 |
| 仅"扩展暴露"的光追/mesh、仅"设备绑定"的 ANE | 已在板子 PR 里标 `partial` 并写明"未跑实际负载"，不单独开 issue |
| Geekbench 6 分数 | Preview 版会强制上传公开成绩，本机没有代为决定；需要人自己跑 |
