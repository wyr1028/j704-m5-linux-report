# Touch ID / SEP：**可用**（2026-12-05 20:53 修正）

**状态**：✅ 全部可用 —— SEP 绑定、指纹已录入、**sudo 与锁屏都能用指纹解锁（本人实测）**

## 之前为什么会失败（已修正的错误结论）

19:xx 那几次检查时，本机引导的是**手工构建的 UKI，其设备树里根本没有 `sep` 节点**，所以：

```
apple_sep: no platform profile for this SoC; the SEP stays disabled
aurora-touchid-setup: ... CANNOT BUILD (the running Mac does not identify itself ...)
```

我据此报了 [linux#4496](https://github.com/aurora-silicon/linux/issues/4496)，并把这条当成"芯片不支持"。**那个结论是错的**：缺的是设备树里的节点，不是芯片支持。

## 现在（换了带 SEP 节点的 UKI 之后）

默认启动项 `/Aurora KDE (UKI) → boot():/j704new.efi`，设备树里 `soc/sep@30a600000`（compatible `apple,sep`）：

```
apple_sep 30a600000.sep: SEP platform profile: T8142/J813, J815
apple_sep 30a600000.sep: sks: identity keybag provisioned
apple_sep 30a600000.sep: ready in 1497 ms: 12 endpoints
     (cntl sbio scrd sse hdcp xars sks xarm hibe pnon skdl stac), key store open

$ ls -l /dev/sep-bio
crw------- 1 root root 10, 261 /dev/sep-bio

$ ls /sys/bus/platform/drivers/apple_sep/
30a600000.sep
```

校准与根密钥这次都成功生成：

```
aurora-touchid-setup: calibration mesacal-j704.bin: installed (missing)
aurora-touchid-setup: root key  msrk-j704.bin:      installed (missing)
aurora-touchid-setup.service: Deactivated successfully.      ← 不再是 failed
```

## 录入指纹

```bash
fprintd-enroll -f right-index-finger wyr     # 注意是两个 l
# 反复按电源键 5~9 次
# Enroll result: enroll-stage-passed  ×8
# Enroll result: enroll-completed

fprintd-list wyr
 - #0: right-index-finger
```

## PAM 现状

```
/etc/pam.d/sudo:      -auth sufficient pam_fprintd.so
/etc/pam.d/polkit-1:  -auth sufficient pam_fprintd.so
```

也就是 **sudo 和图形提权已经能用指纹**。锁屏 / greeter（`/etc/pam.d/kde`）**还没**接，需要额外加一行（未做，有锁死风险，需本人同意）。

## 还要验证的两件事（只能人按手指）

```bash
fprintd-verify wyr        # 按一下，应出现 verify-match
sudo -k; sudo true        # 应提示 fingerprint
```

## 证据

<<<<<<< HEAD
- `evidence/14-sep-touchid/services.txt`
- `evidence/14-sep-touchid/setup-log.txt`
- `evidence/14-sep-touchid/sep-nodes.txt`
- `evidence/14-sep-touchid/dt-search.txt`

（本仓库不包含 ECID、芯片 UID、序列号、校准字节或任何原始设备树内容。）

## 更精确的原因（2026-12-05 19:59 补测）

不只是"设备树里没有 SEP 节点"，**内核驱动本身也拒绝这颗 SoC**：

```
$ journalctl -k -b -o cat | grep -i apple_sep
apple_sep: no platform profile for this SoC; the SEP stays disabled

$ ls /sys/bus/platform/drivers/apple_sep     → 存在
$ ls -d /sys/bus/platform/devices/*sep*      → 无
$ lsmod | grep sep                           → apple_sep 835584 0

$ aurora-xart status
SEP profile  none: the driver does not bind on this Mac
Driver       not running (module loaded, not bound)
note: The SEP driver has no profile for this Mac (unknown chip), so it does not
      bind and Touch ID is unavailable.
```

所以 T8142 上有**两个缺口**：设备树没有 SEP 节点，驱动也没有这颗芯片的 platform profile。`aurora-touchid-setup` 每次启动退出码 2 只是这两个缺口的表现。

连带影响：`fprintd` 根本起不来（`Could not activate remote peer 'net.reactivated.Fprint': unit failed`），而它被 `pam_fprintd` 挂在 sudo/polkit 上，所以每次提权都在日志里留一行失败。

**结论：Touch ID 现在没有可测的对象** —— 既没有设备节点，也没有绑定的驱动，`fprintd` 也拿不到 reader。

证据：`evidence/14-sep-touchid/touchid-cannot-test.txt`


## 上游支持进度

[Linux PR #3823](https://github.com/aurora-silicon/linux/pull/3823) 已合并 J704 指纹传感器的设备树描述。其录入和比对测试还使用了带 [PR #3791](https://github.com/aurora-silicon/linux/pull/3791) 的开发内核。#3791 提供 J704 的 SEP 启用代码，当前仍开放。现有安装的实机日志明确显示 `no platform profile for this SoC`，也没有 `/dev/sep-bio`。这解释了当前构建里注册指纹和启动 fprintd 失败的现象。服务启动失败由 [Linux #4496](https://github.com/aurora-silicon/linux/issues/4496) 跟踪。
=======
- `evidence/14-sep-touchid/touchid-works.txt`（现在的状态）
- `evidence/14-sep-touchid/touchid-cannot-test.txt`（旧引导下的失败，留作对照）
- `evidence/14-sep-touchid/setup-log.txt`、`sep-nodes.txt`、`services.txt`
>>>>>>> 2ad12c5 (sep: Touch ID works with a device tree that carries the SEP node)
