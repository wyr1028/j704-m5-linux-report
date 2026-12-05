# Touch ID / SEP 在 M5 (J704) 上不可用，且 `aurora-touchid-setup` 直接失败

**状态**：❌ 不可用（服务失败，不是"跳过"）

## 现象

`aurora-touchid-setup.service` 每启动一次就失败一次，`systemctl --failed` 里永远有一条红：

```
× aurora-touchid-setup.service - Set up the Touch ID calibration when it is missing or refused
     Active: failed (Result: exit-code)
   Main PID: 862 (code=exited, status=2)

Calibration /usr/lib/firmware/apple/mesacal-j704.bin: CANNOT BUILD
  (the running Mac does not identify itself (CHIP, ECID and serial number))
Root key /usr/lib/firmware/apple/msrk-j704.bin: CANNOT BUILD (same reason)
Failed to start Set up the Touch ID calibration when it is missing or refused.
```

`aurora-diag status`：

```
ABSENT   SEP (Secure Enclave, Touch ID)   no  no  -   no SEP node in the device tree
ABSENT   Touch ID                          no  no  -   no /dev/sep-bio (no SEP biometric driver bound)
FAIL     aurora-touchid-setup.service      failed/failed
```

`ls /dev/sep*` → 不存在；设备树里没有 SEP 节点。

## 复现

```bash
systemctl status aurora-touchid-setup.service
journalctl -u aurora-touchid-setup.service -b
ls /dev/sep*                      # → No such file or directory
aurora-diag status | grep -i sep
```

## 期望 vs 实际

- 期望：M5 上 SEP/生物识别尚未支持时，安装产物**不安装或 mask** 这个 unit（或让它 `skip` 并以 `ConditionPathExists` 退出 0），系统不带红字启动。
- 实际：unit 是 `static`，每次启动都跑，每次失败；`fprintd` 相关的 `/etc/pam.d` 调用还会在 sudo/polkit 认证时打出 `GetDevices failed: Could not activate remote peer 'net.reactivated.Fprint'`。

## 相关上游 issue

- [#3698](https://github.com/aurora-silicon/linux/issues/3698) — T6030 J514s：sep 节点被禁用，同类状态
- [aurora-installer#38](https://github.com/aurora-silicon/aurora-installer/issues/38) — J713 上采集 Touch ID 根密钥/校准

## 证据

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
