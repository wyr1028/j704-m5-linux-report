# 发现清单

| 文件 | 内容 | 状态 | 上游 |
|---|---|---|---|
| [01-touchid-sep.md](01-touchid-sep.md) | Touch ID/SEP：**可用**（之前是引导用的设备树没有 sep 节点，非芯片不支持） | ✅ | linux#4496（已关闭） |
| [02-speakers-locked.md](02-speakers-locked.md) | `speakerguardd` 被 gate 拦住 → 内核互锁锁住扬声器（**已通过 aurora-speaker-upgrade 解决**） | ✅ | omarchy-aurora#10, speakerguardd#274 |
| [03-apple-aes.md](03-apple-aes.md) | 没有 `apple-aes`，加密走 ARM CE（2.9 GB/s） | ❌ | linux#4107 |
| [04-prores-encode.md](04-prores-encode.md) | `prores_v4l2m2m` 打不开（EINVAL），H264/HEVC 正常 | ⚠️ | linux#4094 |
| [05-nvme-trim.md](05-nvme-trim.md) | 加密根分区 `fstrim` 不支持；旧 fio 目标是 `/tmp`，不能证明 NVMe 吞吐 | ⚠️ | — |
| [06-touchpad-touch-jump.md](06-touchpad-touch-jump.md) | 触摸板偶发 `Touch jump detected and discarded` | ⚠️ | linux#3723（已关闭，后续数据点） |
| [07-cpuidle-wfi-only.md](07-cpuidle-wfi-only.md) | CPU idle 只有 WFI 两档，没有深度 idle | ⚠️ | — |
| [08-default-boot-1cpu.md](08-default-boot-1cpu.md) | 修复前安装器入口只起 1 个 CPU；`aurora-boot -29` 已生成并验证官方 UKI 默认入口 | ✅（保留旧复现） | [ALARM #551](https://github.com/aurora-silicon/alarm-aurora/issues/551)、[ALARM PR #539](https://github.com/aurora-silicon/alarm-aurora/pull/539) |
| [09-vrr-not-exposed.md](09-vrr-not-exposed.md) | 内屏 6 档刷新率可切；VRR 桌面侧没有开关 | ⚠️ | linux#1633, #4405, #3107 |
| [10-usb-not-enumerated.md](10-usb-not-enumerated.md) | USB：插上手机 xHCI 才注册（原报告错误，已撤回）；附 usbmuxd 权限规则 | ✅ | linux#4499（已关闭） |
| [11-speaker-upgrade-accept-ranges.md](11-speaker-upgrade-accept-ranges.md) | `aurora-speaker-upgrade` 因 CDN 不再发 `Accept-Ranges` 而拒绝；已绕过并成功 | ❌→✅ | speakerguardd |
| [12-ane-not-usable.md](12-ane-not-usable.md) | ANE：内核侧就绪，用户态没有 t8142 驱动 → 现在用不了 | ⚠️ | omarchy-ane#304 |
| [06-camera-verified.md](06-camera-verified.md) | 摄像头抓帧 + 实时预览都正常（用户目视确认）；指示灯与 Center Stage 未验证 | ✅ | linux#4111, #4398 |
| [13-sleep-and-sep-experiments.md](13-sleep-and-sep-experiments.md) | 旧 release 内核嫁接 sleep DT 的失败试验；匹配 ff41 内核/DTB 的后续通过结果见 14、15 | ❌ / ⚠️ | [linux#3791](https://github.com/aurora-silicon/linux/pull/3791), [linux#4531](https://github.com/aurora-silicon/linux/issues/4531) |
| [14-ff41-deep-sleep-manual-wake.md](14-ff41-deep-sleep-manual-wake.md) | ff41 + #3791：deep 挂起/恢复成功一次，电源键唤醒（`SMC.OutboxNotEmpty`）；当时无可用 RTC 闹钟 | ✅ | linux#3791 |
| [15-ff41-rtc-alarm-wake.md](15-ff41-rtc-alarm-wake.md) | 加上已合并的 #4365 PMU RTC 后：8 s / 15 s RTC 闹钟唤醒均在闹钟同一秒返回，`NUB.SPMI0.SW3`；触控板活动时会被 `MTP.DOCK.CHANNELS.AP0.IRQ` 抢醒 | ✅ | linux#3791, linux#4365 |

新增原始证据目录：[USB-C→DP 提交与 GPU trace](../evidence/display-20261206/README.txt)、[CPU 拓扑基线与引导包回归测试](../evidence/followup-20261206/README.txt)、[release -56 的 J704 DTB 检查](../evidence/followup-20261207/README.txt)。
