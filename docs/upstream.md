# 已提交到上游的内容

## 0. 每条提交都带的身份声明

所有 issue、issue 评论和 PR 正文末尾都统一加了这一段（英文，原文如此）：

> **About this report:** I am a university student, not a developer. I installed Linux on my own laptop to use it for study; I am reporting what the commands printed, and I do not understand how these subsystems work internally, so nothing below is a diagnosis. English is not my first language: I chose the observations and used an assistant to phrase them, so please trust the logs over the wording. If something is wrong or too vague, tell me what to run and I will run it and report back.

第二段（同样加在每条提交里）：

> **If these reports get in the way of normal project work:** comment here and I will close them myself, no discussion needed. I would rather lose the report than slow the project down.

关于联系方式：**决定不公开任何邮箱**。GitHub 资料里本来也没有公开邮箱（`gh api user` 的 `email` 为 `null`），本机 git 用的是 `wyr1028@users.noreply.github.com`，那是归属标记、不是能收信的地址。所以只承诺"在 issue/PR 里留言我就自己关掉"——别人在报告下留言时 GitHub 会发通知邮件给他，效果就是"有人叫我"，而地址不外露。

两点说明：

- **只写"用助手润色了英文"，不写具体模型/工具名。** Aurora 的 `agent-guidelines` 有一条硬规则（`policy/pr-structure.md` 第 3 条，由 `pr-text` 检查强制）：PR 标题、正文、评论和 commit 里不能出现工具/模型署名、`Assisted-by:`、`Generated with` 之类。现在这样写，`pr-text.sh` 在本地跑过是通过的（输出 `PR text follows ... policy/pr-structure.md`），读者也能知道英文不是本人写的。
- **commit message 里不能加这段**：同一条硬规则要求 commit 只带人类作者和 `Signed-off-by`，所以声明只放在 issue / 评论 / PR 正文里。


按 Aurora 的规则（`agent-guidelines`：一个问题一个 issue、先搜重复、证据公开、标题与正文不写工具/模型署名、不含序列号/ECID/校准数据）提交的清单。

## 1. 新 issue

- [ALARM #551](https://github.com/aurora-silicon/alarm-aurora/issues/551) 记录了初次黑屏、单核问题和手工 UKI 恢复。12 月 5 日追加了 [initramfs 刷新覆盖 UKI 菜单的实机证据](https://github.com/aurora-silicon/alarm-aurora/issues/551#issuecomment-7437788264)。上游 [PR #539](https://github.com/aurora-silicon/alarm-aurora/pull/539) 追踪自动生成 UKI。
- [speakerguardd #346](https://github.com/aurora-silicon/speakerguardd/issues/346) 记录了扬声器升级下载的 Range 探测问题。

| 位置 | 标题 | 内容 |
|---|---|---|
| [linux#4496](https://github.com/aurora-silicon/linux/issues/4496) | `apple_sep: aurora-touchid-setup fails on T8142-J704 (M5) where the SEP node and device identity are absent` | 本机无 SEP 节点、无设备身份（`chosen` 里没有任何身份属性），`aurora-touchid-setup` 每次启动退出码 2，应该在无 SEP 的板子上跳过；附带 `pam_fprintd` 的副作用日志 |
| [linux#4499](https://github.com/aurora-silicon/linux/issues/4499) | `usb: T8142-J704 enumerates no USB bus ...` — **已由本人以 not planned 关闭并更正** | 报告前提错了：没有 partner 时总线本来就不注册。插上手机后 xHCI 正常出现（`05ac:12a8`，High Speed 480M，另有 10000M root hub）。更正评论：[#issuecomment-7437327407](https://github.com/aurora-silicon/linux/issues/4499#issuecomment-7437327407) |

## 2. 在已有 issue 下补数据点

| 位置 | 追加的内容 |
|---|---|
| [linux#4107](https://github.com/aurora-silicon/linux/issues/4107#issuecomment-7437007115) — `apple-aes: enable T6050 and T8142-J704` | `/proc/crypto` 无 `apple-aes`，实际走 `xts-aes-ce`（priority 300），aes-xts-256 2950/2995 MiB/s。这条 issue 落地后本机是可复测的 J704 用例 |
| [linux#4094](https://github.com/aurora-silicon/linux/issues/4094#issuecomment-7437007470) — 媒体引擎各行 | J704 上 AVD 解码正常、AVE 的 h264/hevc 编码正常；ProRes `EINVAL`；JPEG 节点在但 `mjpeg_vaapi` 返回 `ENOSYS`；scaler 未跑 |
| [linux#4110](https://github.com/aurora-silicon/linux/issues/4110#issuecomment-7437007898) — M5 家族 AOP accel/gyro DT 节点 | 环境光 869 lux、色温 4017 K、开合角 117° 正常；accel/gyro 节点确实缺失 |
| [linux#1633](https://github.com/aurora-silicon/linux/issues/1633#issuecomment-7437008316) — 14.7 内屏只有一个模式 | 反向数据点：本机 mini-LED 内屏有 6 档模式（120/60/59.94/50/48/47.95），120↔60 往返切换无 DCP assert；`modetest` 显示该 connector 的 `vrr_capable=1`、`max bpc=12`，但 KWin 6.8.2 没有设置入口 |
| [linux#4117](https://github.com/aurora-silicon/linux/issues/4117#issuecomment-7437069124) — HDMI-CEC connector-type | 本机没有 `/dev/cec*`；这条审计范围不包含 J704，因此 J704 的 CEC 行保留未测 |
| [linux#4111](https://github.com/aurora-silicon/linux/issues/4111#issuecomment-7437069446) — 摄像头隐私指示灯 | `/sys/class/leds/` 里没有任何 camera indicator 设备；而 ISP 是绑定的、能抓帧，缺的只是指示灯那一段 |

## 3. 硬件验证板 PR

| 位置 | 内容 |
|---|---|
| [hardware-validation#6](https://github.com/aurora-silicon/hardware-validation/pull/6) | `j704: first validation pass on linux-aurora 7.3.0-1-53 / aura 1.0.0b19`：填 **41 行（21 可用 / 15 部分 / 4 故障 / 1 未测）**，并把 `boards.yml` 的 `tester` 设为 `wyr1028`。每行都带本仓库的公开证据链接、内核版本、aura 版本；`tools/hv check` 通过 |

## 4. 有意没有提交的

| 内容 | 原因 |
|---|---|
| `speakerguardd` 被 mask | 这是内核互锁下的**安全默认行为**，不是驱动 bug；已在 `findings/02` 记录并指向 omarchy-aurora#10 / speakerguardd#274 |
| `fstrim` 不支持 | dm-crypt 没开 `allow_discards` 是安装时的安全默认值，属于配置选择；已在 `findings/05` 记录 |
| 仅"扩展暴露"的光追/mesh、仅"设备绑定"的 ANE | 已在板子 PR 里标 `partial` 并写明"未跑实际负载"，不单独开 issue |
| Geekbench 6 分数 | Preview 版会强制上传公开成绩，本机没有代为决定；需要人自己跑 |

## 5. 第一轮评审（`aurora-silicon-review`，REQUEST_CHANGES）与处理

| 评审提出的阻塞项 | 处理 |
|---|---|
| 41 行的 `kernel` 字段是发行串 `7.3.0-1-53-ARCH`，不是能解析的 Linux commit | 全部改成 ALARM release 53 PKGBUILD 里的 pin `1675a62307d2a1033e06be35d8b2a97b06600701`；`Tested:` 行同时写明这个 pin 和本机 `linux-aurora 7.3.0.aurora1-53` 的构建时间戳 |
| `gpu-rt-mesh`、`sme`、`mte` 只证明了扩展暴露 / CPU flags / 内核检测，不该记 working | 三行都改成 `partial`，观测值留在 note |
| `sep`、`touchid-internal` 指向 J514s 的 #3698；`hdmi-cec` 指向不覆盖 J704 的审计 | 前两行改为指向 #4496（本机报告）；`hdmi-cec` 改为 `untested`，`/dev/cec*` 观测留在 note 与证据里 |
| PR 正文有一句"编辑性致谢"（把英文归功于助手） | 删除该句。`pre-pr-checklist` 的硬规则是 no AI attribution：工具/模型/致谢不能出现在 PR 正文、issue 或评论里 |

改完：`20 ✅ / 15 ⚠️ / 5 ❌ / 1 ⬜`，`tools/hv check` 通过，`pr-text.sh` 通过（输出 `PR text follows … policy/pr-structure.md`），并在 PR 下回了一条说明改动的评论：<https://github.com/aurora-silicon/hardware-validation/pull/6#issuecomment-7437296541>。

**关于"声明英文由助手润色"这件事**：这与上游硬规则直接冲突。issue 和评论里的身份说明（大学生、自用、不懂内部实现）保留——那不含工具名，没有触发规则；但 PR 正文里"英文措辞用了助手"那句被评审明确要求删掉，已经删了。**所以现在的状态是：PR 正文不再提助手，issue/评论仍保留那句话。**

## 6. 第二轮评审（`aurora-silicon-review`，11:47Z，REQUEST_CHANGES at `dcc9499`）

评审确认上一轮的 4 项都已解决（kernel pin、三项 partial、SEP/Touch ID 指向 #4496、HDMI-CEC 未测），`tools/hv check` 与 40 条证据链接都通过，只剩一处：

| 阻塞项 | 处理 |
|---|---|
| PR 正文里仍写着"USB 数据 broken、从来没有总线"，与新 USB 行（三口都能枚举）和 YAML 统计不符；要求统计对齐 YAML：21 working / 15 partial / 4 broken / 1 untested | 重写正文：USB 改成"插上数据设备时三个口都会枚举、配对跨口有效"，把"空闲时不注册"作为背景而不是故障；统计与列表改成 21/15/4/1，并逐项列出 |

改完后 `pr-text.sh` 通过，并在 PR 下留了说明评论。

## 7. 第三轮评审：通过（APPROVED，MERGE）

| 时间 (UTC) | 机器人结论 |
|---|---|
| 11:27 | REQUEST_CHANGES（4 项） |
| 11:47 | REQUEST_CHANGES（1 项：正文统计与 YAML 不符） |
| **11:53** | **APPROVED — "Verdict: MERGE at dcc9499"** |

评审原文要点（中译）：修改后的描述与 J704 的 YAML 完全一致（21 working / 15 partial / 4 broken / 1 untested）；USB-C 数据现在记录为"每个口配上数据设备即可用"，空闲观测留作背景；本地板子校验器通过，40 条证据链接全部可解析；源码 pin、仅能力探测的状态、issue 链接与之前的描述修正都保持有效。

**已合并**。2026-12-05 12:00 UTC，维护者合并为 `8c7b01eeadc16bd717c3ce88de7e2c47d872edfd`。[合并确认](https://github.com/aurora-silicon/hardware-validation/pull/6#issuecomment-7437609933) · [官方 J704 数据](https://github.com/aurora-silicon/hardware-validation/blob/main/status/j704.yml)

已在 PR 下留话：<https://github.com/aurora-silicon/hardware-validation/pull/6#issuecomment-7437585237>。

## 8. 还缺什么（不是代码，是硬件）

| 想补的行 | 需要的东西 |
|---|---|
| `ext-display` / `ext-display-max` / `hdmi-out` / `hdmi-hfr` / `display-audio` / `hdmi-cec` | 外接显示器 + HDMI 线 |
| `sdcard` | 一张 SD 卡 |
| `usb4-pcie` / `tb-display-tunnel` / `egpu` | 雷电/USB4 坞站或 NVMe 盒（j316s 已在同一内核 pin 上验证 20 Gb/s） |
| `headphones` / `headphones-hiz` | 耳机、高阻耳机 |
| `s2idle` / `deep-sleep` / `reboot` / `nvram` | 可接受挂死风险后再做 |
| `bench-cpu` / `bench-gpu` | Geekbench 6（Preview 版会强制公开上传成绩，需本人决定） |

## 9. PR #6 已合并；开了跟进 PR #7

| 时间 (UTC) | 事件 |
|---|---|
| 11:53 | 机器人 APPROVED（verdict MERGE） |
| **12:00:41** | **RyanTheTide 合并 PR #6**（merge commit `8c7b01e`）→ `status/j704.yml` 进入 main |

合并后 `https://raw.githubusercontent.com/aurora-silicon/hardware-validation/main/status/j704.yml` 返回 200，`Boards/j704.md`、`Series/M5.md` 会由 CI 重新生成。

### 跟进 PR #7

合并之后又确认了一件事：**Touch ID / SEP 在这台机器上是能用的**（见 `findings/01-touchid-sep.md`），但前提是启动用的设备树里有 `soc/sep@30a600000`；出厂 DTB `t8142-j704.dtb` 里 `apple,sep` 出现 0 次，所以原装系统仍然没有。据此：

- 开新 PR [hardware-validation#7](https://github.com/aurora-silicon/hardware-validation/pull/7)
- `sep`：broken → **working**（证据：驱动绑定、keybag、12 endpoints、keystore open、xART writes enabled）
- `touchid-internal`：broken → **partial**（`fprintd-enroll` 完成；sudo / 锁屏还没按过手指）
- j704 统计：**22 working / 16 partial / 2 broken / 1 untested**
- 两行的 note 都写明"需要设备树里的 SEP 节点，release DTB 没有，由 PR #3791 承载"

另外：linux#4496 已关闭，并在其下补了第三条评论说明"这台机器能用是因为带了 SEP 节点的启动文件，原装系统仍需 #3791"。

## 10. `boot` 那行的解药已经在上游推进：[alarm-aurora#539](https://github.com/aurora-silicon/alarm-aurora/pull/539)

`aurora-boot: boot Limine's kernels as UKIs under a CTXR exec window`（作者 term-guy，2026-12-03 开，2026-12-05 13:31 仍在更新）：

- 另一位测试者 andersonleite 在 12:33 贴了 **J604（M4）** 的 before/after：修复前同样是 `keeping the secondary CPUs offline` + `Brought up 1 node, 1 CPU`，修复后 `Brought up 1 node, 10 CPUs`、GPU admitted。
- 我贴了 **J704（M5）** 的对应数据：`protocol: linux` 失败的两行原文，以及同一内核改用 `protocol: efi` 的 UKI 后 `execmem-confine ... PASS`、`nproc`=10。
- 已发布仓库里的 `aurora-boot` 还是 `20261018-26`，main 在 `-28`，这个 PR 会推到 `-29`。**等 `-29` 发布后，默认引导项就会自动变成 UKI**，板子上 `boot` 那行 ❌ 也就可以复测改判。

## 11. 睡眠 / SEP 的实测数据点（12-05 23:00–24:00，UTC 15:00–16:00）

| 位置 | 内容 |
|---|---|
| [linux#3791 评论 1](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7440754790) | 首次数据点：-53 内核 + PR 的 DT（SEP+sleep）→ `apple-sleep` 绑定成功，但 MTP 协处理器 0.9 s 崩溃、48 s 后强制关机 |
| [linux#3791 评论 2](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7440867298) | 三种组合对照：-53 / 自建 pin+#3736 / 再去掉 `apple,sleep-late-notice`，**全部崩 MTP**；所以不是 SMC 晚通知那条属性的问题 |
| [linux#3791 评论 3](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7440991876) | **仅 SEP 节点可用**（profile T8142/J813, J815、`/dev/sep-bio`、指纹匹配通过）；但 s2idle 挂起时 `apple_pmp` 崩溃，触控板失去震动手感 |
| [linux#4531 评论](https://github.com/aurora-silicon/linux/issues/4531#issuecomment-7440991866) | 四条组合的汇总表，便于下一个人不必重复 |

同时确认的两件工具链事实（写进 `findings/13`）：

- 配置的 stage2 是 `m1n1/boot-ctxr.bin`（`aurora-stage2-commit` 日志暴露），`m1n1/boot.bin` 只是同目录的另一份镜像
- 一次性试引导标记格式是 `armed\n<ESP 相对路径>\n`（`aura/rust/src/trial.rs`）；提交为正式镜像需要 `.next.json` 收据，正规生成方式是 `DTBS=<改装后的 dtb 目录> update-m1n1`

## 12. 触控板 / 工具链 的新 issue（12-06 00:xx，UTC 12-05 16:xx）

| 位置 | 内容 |
|---|---|
| [linux#4560](https://github.com/aurora-silicon/linux/issues/4560) | **J704 触控板按压需要很大力、震动几乎无感**：驱动侧 `initialised MTP haptics` 正常，但 `haptic_press` / `haptic_strength` / `haptic_click_level` / 阈值全部调过（20/35/60、light/medium/firm）**手感没有任何变化** → 怀疑点击力度由固件决定、主机脉冲没到 actuator。附了上下文（当天做过 SEP/睡眠 DT 的一次性试引导，其中一次 s2idle 让 `apple_pmp` 崩过）和三个具体问题 |
| [alarm-aurora#563](https://github.com/aurora-silicon/alarm-aurora/issues/563) | **本地自编内核会让 `update-m1n1` 全部拒绝**：`ArchUpdate.dtb_dir()` 只认 `/usr/lib/modules/<ver>/dtbs`，而 `make modules_install` 不生成它；`plan()` 对**每个**已装内核都调用，只有 `0-rescue-*` 有兜底 → 装过一次自编内核后，每次 `aura`/`aurora-boot` 升级和 `update-m1n1` 都会被拒（"keeping the last complete Stage 2"）。附了直接调用复现的输出，并给了三种修法方向 |
| [aura#688](https://github.com/aurora-silicon/aura/issues/688) | **手写 `aura-try` 标记能引导但永远无法转正**，之后 `aurora-stage2-commit` 每次开机都失败（缺 `boot-ctxr.bin.next.json` 收据）。请对方要么在启动时明确说"这是无收据的 trial，不会提交"，要么允许从镜像本身生成收据字段 |

关于 `alarm-aurora#551`（菜单被重写）：维护者已给出完整诊断（`20261018-26` 缺 #539，`-29` 修好；本机仓库仍是 `-26`），**没有再补评论**，避免重复噪音。

## 13. rjianwei 给出的通过配置 + 我们下一步（12-06 11:23Z）

rjianwei 在 [#3791](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7450893257) 回答了他的 J704 通过时的确切配置：

- **stage 2**：Aura ESP Stage 2 **`1.0.0b17-g378497cf`**（标准 ESP stage2，把 ADT 发布的属性递进内核 DTB；不是 m1n1/`dtb=` 直启）
- **内核 + DTB**：一起从 `main ff4104ce635` + `cb2cb83078a7` 构建（`7.3.0-j704-s2r+`），不是把 DT 嫁接到 `1675a623`（-53）
- **#1847**：当时不需要它的 `mcc`/`actuator` 节点；只需要本 PR 的 `ps_pmp/apple,always-on` 与 `smc/apple,sleep-late-notice`

也就是说，和我们复现结果相比只有两处差异：**stage2 b17 vs b19**、**内核 `1675a623` vs `ff4104ce635`**。

我们的回复（[#3791 comment](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7451116155)）：用 **b19 stage2 + `ff4104ce635` 内核/DTB** 做一次能区分两个变量的试引导，并问 b17 的 stage2 是否还能拿到。

另外这期间上游状态变化：

- **#4365（PMU RTC 唤醒）已合并** → deep sleep 的两半里，只剩 #3791 没合
- #4549（MTP actuator / tp-accel）已合并 → 下一个内核包会自带 `host-driven click feedback active`
- hv#9（我们的 s2idle / deep-sleep 两行）open 等 review；站点数据 PR #71 `blocked` 等 review

## 14. #551 菜单问题已在 `aurora-boot 20261018-29` 修复（12-06 12:00Z 验证）

仓库今天把 `aurora-boot` 从 `-26` 更新到 **`-29`**（本机已 `pacman -S aurora-boot`），`mkinitcpio` 触发的 `aurora-limine-update` 现在会：

- 为每个内核生成 `ESP/Aurora/limine/<pkgbase>/linux.efi`（本机 62,804,992 B，段齐全 `.osrel/.uname/.cmdline/.linux/.initrd`）
- 在 `limine.conf` 里把 `protocol: efi` 的 UKI 条目放在**第一项**（`default_entry: 1`），`protocol: linux` 条目保留为回退

所以 20:06 那个手搓 UKI（`j704new.efi`）不再需要了。已把 before/after 菜单、UKI 段、以及两条注意点（`GRUB_TIMEOUT=1` 只有 1 秒选择时间；旧的手搓 UKI 占 63 MB 无人清理）发到 [#551](https://github.com/aurora-silicon/alarm-aurora/issues/551#issuecomment-7451137236)。

`asahi-scripts` 仓库里到 `20261023-13`，而 #563 的修复在 **`-14`**（Ryan 的原话），所以那条还得等。


## 15. 2026-12-06 后续回执

- 硬件验证 [PR #10](https://github.com/aurora-silicon/hardware-validation/pull/10) 已合并 RTC 闹钟唤醒证据；网站 [PR #71](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/71) 已合并且主分支部署成功。
- 新建 [linux#4774](https://github.com/aurora-silicon/linux/issues/4774)：Type-C→DisplayPort 在 120/144Hz 模式下拖动卡顿，附 [945c80b 的 DCP/GPU trace](https://github.com/wyr1028/j704-m5-linux-report/tree/945c80b/evidence/display-20261206)。根因尚未证明，HDMI 未测。
- 网站 [PR #74](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/74) 在 `4345a6b` 修正 ProRes/JPEG/ANE 的 partial 状态，并补外屏与匹配树深睡证据。
- 硬件验证 [PR #11](https://github.com/aurora-silicon/hardware-validation/pull/11) 在 `c6f0e0b` 增加外屏 partial 行、RTC 证据链接及累计计数说明。
- [linux#4223 的新基线评论](https://github.com/aurora-silicon/linux/pull/4223#issuecomment-7455682987)：本机官方内核 10 个逻辑 CPU 全报 capacity 1024、cluster_id -1；这是未打补丁的基线，不是 PR head 通过结果。
- 在线签名仓库已发布 `asahi-scripts 20261023-15`；包内引导代码对应 198 个隔离回归测试通过，最新源码对应 199 个通过。本机仍为 `-12`，本轮未安装、更新 ESP 或重启。[证据](../evidence/followup-20261206/README.txt)。此前“仓库还只有 -13”只描述当时快照。

## 16. 2026-12-07：#4706 的 trace 要求与 release -56 检查

- [linux#4706](https://github.com/aurora-silicon/linux/issues/4706) 收到 RyanTheTide 的回复（[comment](https://github.com/aurora-silicon/linux/issues/4706#issuecomment-7472209807)）：他在 J713 上无法复现，要求本机带 `apple_sep.sensor_trace=1` 启动，做两次 `fprintd-verify`（或 `sudo true`），提交从 boot 到第二次提示的完整 `journalctl -k -b -o short-monotonic`，以及 SEP diag 的 `capture_frame_errors`、`sensor_bringup_failures`、`sensor` 前后值。已准备一次性 trace UKI 和抓取脚本，尚未重启执行。
- [linux#3791](https://github.com/aurora-silicon/linux/pull/3791#issuecomment-7473956319) 有 brunovskyoliver 的 J704 外接屏数据点：带 `apple,display-power` 时合盖会让 dcpext 崩溃，相关驱动修正在 [#4999](https://github.com/aurora-silicon/linux/pull/4999)。本机没有跑这个修改。
- 已合并/关闭回执：网站 #74 合并为 `433729f`，hv#11 合并为 `f850d6e`，linux#4560 由 #4549 修复关闭，linux#4223 已合并。
- 已签名 `linux-aurora -56` 的 J704 DTB 仍不含 SEP、sleep、PMU RTC、actuator、tp-accel、display-power、camera-indicator 节点，包内也没有 MCTF；升级本身不会替代当前自定义 stage2。检查记录：[evidence/followup-20261207/README.txt](../evidence/followup-20261207/README.txt)。
- 当前开放 issue：#4706、#4774、#4531（等 #3791）；#4774 仍无回复，#4531 的睡眠节点仍由 #3791 承载。

## 17. 2026-12-07 不重启的补测与数据 PR

- [linux#4706](https://github.com/aurora-silicon/linux/issues/4706#issuecomment-7476310490)：回看了 2026-12-06 三个带 SEP 的启动日志。J704 的第一个提示同样是 `CLEAR_STATE` 后约 143–150 ms 打开 match，再在 30 s 超时 `MATCH_CANCEL`，与 Ryan 在 J713 上看到的约 150 ms 一致；因此不是注册慢，而是第一次按压没有完成匹配。证据：[first-prompt-retrospective.txt](../evidence/14-sep-touchid/first-prompt-retrospective.txt)。
- [linux#4094](https://github.com/aurora-silicon/linux/issues/4094#issuecomment-7476340385)：在官方 -53 上用 raw V4L2 跑通 ProRes（NV16 输入，`icpf` 输出并解码回 NV16）、JPEG（NV12 输入，1280×720，ffmpeg 解码）和 scaler（1280×720→640×360）。`prores_v4l2m2m`/`mjpeg_vaapi` 包装层仍然失败，所以网站仍记 partial。证据：[raw-v4l2-prores-jpeg-scaler.txt](../evidence/12-codec/raw-v4l2-prores-jpeg-scaler.txt)。
- 网站数据 PR：[#79](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/79) 风扇手动 target 4000→4001 rpm、恢复 0→0；[#80](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/80) 摄像头 1440×1080/1920×1080 抓帧与 raw V4L2 媒体引擎；[#81](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/81) NVMe 直读 256 MiB 4.49 GiB/s（旧 fio 用的是 tmpfs）。
- 其余不重启可测项：蓝牙实时连接、麦克风说话、耳机口、SD 卡、HDMI/外接屏、USB4/雷电、HDR 目视、Center Stage 取景、摄像头指示灯目视；这些都需要对应硬件或用户在场。

## 18. 2026-12-11 当前状态：3791 已合并、4706 trace 复测、4774 等外屏

- [linux#3791](https://github.com/aurora-silicon/linux/pull/3791) 已于 2026-12-07 合并为 `0d8f8575b635`；[linux#4531](https://github.com/aurora-silicon/linux/issues/4531) 于 2026-12-08 以 completed 关闭。J704 的 sleep-controller 与 PMU RTC 已在 main；发布包 -56 仍未携带这些节点，所以当前 release DTB 上 deep 仍不会出现。
- [linux#4706](https://github.com/aurora-silicon/linux/issues/4706#issuecomment-7620726558)：2026-12-11 用 `apple_sep.sensor_trace=1` 的 warm reboot 复测。第一个提示（polkit）在 `CLEAR_STATE` 后 127 ms 打开 match，随后 `satisfied true` 匹配成功；第二个提示 129 ms 后打开并匹配；diag `capture_frame_errors=0`、`sensor_bringup_failures=0`、`sensor=online`、`boot=warm`。warm boot 没有复现“第一个提示丢失”；原始冷启动日志仍是 30 s `MATCH_CANCEL`。下一步若要验证冷启动，需要重新武装 trace UKI 后断电再开机，而不是 reboot。证据：[20261211-septrace-warm](../evidence/14-sep-touchid/20261211-septrace-warm/README.txt)。
- [linux#4706](https://github.com/aurora-silicon/linux/issues/4706#issuecomment-7622243795)：2026-12-11 断电再开机后，第一个 `fprintd-verify` 在 18.4 s uptime 触发，`CLEAR_STATE` 后 142.9 ms 打开 match，但 16.4 s 后 `MATCH_CANCEL`，窗口内没有 `enclave matched`；47.4 s 的重试在 126.8 ms 后打开 match 并于 49.1 s 匹配成功。即第一次按压未被匹配、第二次正常，**复现了原报告**。SEP diag 的 `boot=warm` 在这次断电开机后仍为 warm，不能单独当冷启动标记；warm reboot 的第一次提示在 198 s 触发时匹配成功，所以更像“启动后第一次认证”的时序问题。证据：[20261211-cold-septrace](../evidence/14-sep-touchid/20261211-cold-septrace/README.txt)。
- [linux#4774](https://github.com/aurora-silicon/linux/issues/4774#issuecomment-7522336344)：Ryan 要求把同一 USB-C DP 拖动/运动 trace 在 60/120/144 Hz 各跑一次。已准备 `display-followup/capture-dp-refresh.sh`；等 HKC 接上左 USB-C 口后运行 `pkexec` 即可。
- [linux#4111](https://github.com/aurora-silicon/linux/issues/4111)：`linux#5019` 已把 `apple,camera-indicator` 接到 t8142-j704/j813/j815 和 t6050-k114c，DT wiring 已 100%；J704 的物理 LED 仍待新内核/DTB 上的目视确认。
- [linux#4117](https://github.com/aurora-silicon/linux/issues/4117)：classic `0x29` `DCPDPCECInterface` 的 CEC 注册修复已合并为 `0754472b09fb`；J704 属于 classic 布局，需要带该修复的内核 + HDMI sink 才能验证 `/dev/cec0`。
- 网站 [PR #79](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/79)（风扇）和 [PR #80](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/80)（摄像头/raw V4L2）已合并。[PR #81](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/81) 已把 4.49 改成 4491 MiB/s（4.39 GiB/s）并补 `Tested:`/`Risk:`，bot 在 `0039a18` APPROVED，等人工/CI。
- 验证板 [PR #49](https://github.com/aurora-silicon/hardware-validation/pull/49)：J704 的 camera/center-stage/jpeg/prores/scaler/nvme 行更新为 1440×1080/1920×1080 抓帧、raw V4L2 结果和 4491 MiB/s 直读；`tools/hv check` 通过，generated pages 已 render。

## 19. 2026-12-11 release pin check：-58 仍早于 3791/5019/5190

- alarm-aurora 的 `linux-aurora 7.3.0.aurora1-58` pin 为 `84734bd09c79`（main 2026-12-07T12:09:34Z）。
- 该 pin 在 `#4549`（12-05 16:38Z）和 `#4365`（12-06 01:06Z）之后，所以 J704 DT 有 `actuator`/`tp-accel` 和 `pmu_rtc`。
- 该 pin 在 `#5019`（12-07 14:39Z）、`#3791`（12-07 21:45Z）、`#5190`（12-08 22:39Z）之前，所以 J704 DT 仍没有 `sep`、`sleep-controller`、`apple,camera-indicator`、`apple,display-power`；包内也没有 MCTF。
- 因此升级到 -58 会带来触控板 haptic 节点和 PMU RTC，但 **不会替代当前自定义 stage2 的 SEP/deep sleep**，也不会让摄像头指示灯/CEC 在 J704 上出现。需要等 12-08 之后 pin 的版本。记录：[followup-20261211](../evidence/followup-20261211/README.txt)。

## 20. 2026-12-12：最新直接请求与免重启预检

- [linux#4706](https://github.com/aurora-silicon/linux/issues/4706#issuecomment-7643098509)：Ryan 确认 `boot=warm` 是 SEP bootstrap 方法、`MATCH_CANCEL` 也可能是成功结束；下一步要**同一个 `fprintd-verify` client** 在两次独立断电开机中各跑一次，一次很早、一次约 3 分钟后，记录提示、按压、`Hold still`、client 最终结果和 stop/cancel 时间。已准备 `ff41-kit/sep-single-prompt.sh` 和 `sep-mode-launch.sh`（autostart 读取 `~/j704-sep-test-mode`，`late` 等 180 s）。refresh 后生成的菜单已经没有 `/J704FF41`，`arm-septrace-trial.sh` 已改为在缺失时追加该第三项；尚未重新武装/执行。
- [alarm-aurora#551](https://github.com/aurora-silicon/alarm-aurora/issues/551#issuecomment-7643935517)：Ryan 要一次正常 KDE 登录检查（生成默认菜单、stock splash、CPU 0–9、GPU render node、可见 greeter）。已做免重启预检：第一次 `mkinitcpio -P` 因 ESP 只剩 36.3 MB 而 `95-aurora-limine` 失败；把 90.2 MB 的 trace UKI 备份后从 ESP 删除，第二次 refresh 成功，`default_entry: 1`、UKI 段齐全、`nproc=10`、`renderD128` 存在、`plasmalogin` active。重启后登录检查已完成：greeter 可见、首项 UKI、`nproc=10`、`renderD128`、无手工 ESP 编辑。证据：[followup-20261212](../evidence/followup-20261212/README.txt)、[post-reboot-login](../evidence/followup-20261212/post-reboot-login/SUMMARY.txt)。
- 复核新 UKI：`.uname=7.3.0-1-53-ARCH`、`.cmdline` 为 stock root/plymouth/quiet/splash、`.initrd` 27 MiB 且含 `etc/modprobe.d/j704-haptic-light.conf`。`#551` 登录检查脚本和桌面快捷方式已准备：`j704-work/j704-login-check.sh`、`Desktop/J704-login-check.desktop`。
- [hardware-validation#49](https://github.com/aurora-silicon/hardware-validation/pull/49)：已按 Ryan 要求 plain merge `main`，把 `Boards/j704.md`、`Platform/MacBook-Pro.md`、`Series/M5.md` 恢复为 main 版本；分支只改 `status/j704.yml`，`tools/hv check` 通过。Ryan 已于 2026-12-12 以 signed squash `556bbf7` 合并。
- 网站 PR #81 已合并为 `ea96dd6`；#79/#80 已合并。
- [linux#4110](https://github.com/aurora-silicon/linux/issues/4110#issuecomment-7642914209) 已由 Ryan 关闭（DT 与 K114s LAS 调查请求结束）。
- #4111、#4117、#1633、#4094 的新回复都是其他板子的数据/审计；J704 的物理指示灯、CEC 和 VRR 仍需更新 pin 的内核或外设，不是当前可直接做的免重启项。

## 21. 2026-12-12 GPU payload 测试：ray query + mesh shader

- 在 `7.3.0-j704-s2rtest`（`ff4104ce635e6a00b6c835c743b99194a16458d0` + #3791，Mesa 26.3.0-devel）上补了 `gpu-rt-mesh` 的实际 payload：
  - `VK_KHR_ray_query`：单三角形 BLAS/TLAS，compute 射线命中，`ray_query_result=1 (PASS)`。
  - `VK_EXT_mesh_shader`：mesh+fragment 管线渲染 64×64 红色三角形，`mesh_pixel_max_rgb=255,0,0 (PASS)`。
  - 限制：最小 payload，未跑 CTS、validation layer 或真实负载。
- 证据：[ray-mesh-payload](../evidence/04-gpu/ray-mesh-payload/README.txt)。
- 验证板 [PR #58](https://github.com/aurora-silicon/hardware-validation/pull/58) 把 `gpu-rt-mesh` 的 note/evidence 更新为实际 payload（仍保留最小测试的限制）；`tools/hv check` 通过。
- 网站 `Ray tracing` 行的同内容更新已准备在本地分支 `j704-ray`，但 push 被 GitHub OAuth App 的 `workflow` scope 限制拒绝（分支基于包含 `.github/workflows/upgrade.yml` 变化的新 main）；需要给 gh token 增加 `workflow` scope 后才能推。
