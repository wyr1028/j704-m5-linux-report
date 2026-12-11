# Touch ID / SEP：**可用**（2026-12-05 20:53 修正，2026-12-06 补测）

**状态**：✅ 可用 —— SEP 绑定、指纹已录入，`sudo` 与图形提权能用指纹；`fprintd-verify` 返回 `verify-match`

## 之前为什么会失败（已撤回的错误结论）

19:xx 那几次检查时，本机引导的是手工构建的 UKI，其设备树里根本没有 `sep` 节点：

```
apple_sep: no platform profile for this SoC; the SEP stays disabled
aurora-touchid-setup: ... CANNOT BUILD (the running Mac does not identify itself ...)
```

我据此报了 [linux#4496](https://github.com/aurora-silicon/linux/issues/4496)，并把这条当成"芯片不支持"。**那个结论是错的**：缺的是设备树里的节点和启动链，不是芯片支持。#4496 已关闭。

## 现在（带 SEP 节点的 UKI）

设备树里 `soc/sep@30a600000`（compatible `apple,sep`）：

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

## 录入与验证

```bash
fprintd-enroll -f right-index-finger wyr     # 注意是两个 l
# 反复按电源键 5~9 次
# Enroll result: enroll-stage-passed  ×8
# Enroll result: enroll-completed

fprintd-list wyr
 - #0: right-index-finger

fprintd-verify wyr
Verify result: verify-match (done)
```

## PAM 现状

```
/etc/pam.d/sudo:      -auth sufficient pam_fprintd.so
/etc/pam.d/polkit-1:  -auth sufficient pam_fprintd.so
```

锁屏 / greeter（`/etc/pam.d/kde`）**还没**接，需要额外加一行（未做，有锁死风险，需本人同意）。

## 2026-12-06 补测：冷启动后的第一个提示会被传感器重注册吃掉

在 `7.3.0-j704-s2rtest`（本地构建 `main ff4104ce635` + #3791）上，`aurora-sep status` 为 PASS 22 / warn 0 / fail 0。冷启动后的**第一个** Touch ID 提示会先做一次传感器重注册：

```
sbio: identity count 1 before CLEAR_STATE for sensor re-registration
sbio: identity count 1 after CLEAR_STATE for sensor re-registration
sbio: identity count 1 after sensor serial registration
verify: match operation opened (OPERATION_DEVICE_LIST, 1 device(s))
...
verify: match operation ended (MATCH_CANCEL)
```

这个窗口里按下的手指不被匹配，调用方（`sudo`）看到的是 `验证超时`；第二个提示就正常 `verify-match`。deep suspend/resume 之后**第一次按压即可匹配**，所以这不是恢复路径的问题，而是冷启动 bring-up 的窗口。已单独报 [linux#4706](https://github.com/aurora-silicon/linux/issues/4706)。

## 2026-12-11 补测：冷启动 trace 复现，warm boot 不复现

- 关机再开机后的第一个 `fprintd-verify`（18.4 s uptime）：`CLEAR_STATE` 后 142.9 ms 打开 match，但 16.4 s 后 `MATCH_CANCEL`，窗口内没有 `enclave matched`。重试（47.4 s）在 126.8 ms 后打开 match，49.1 s 匹配成功，`satisfied true`。
- 同一天更早的 warm reboot，第一个提示在 198 s 才触发，匹配成功。说明失败与“启动后第一次认证”的时序有关，而不一定是冷/热启动的区别；SEP diag 的 `boot=warm` 在本次断电开机后仍为 warm，不能单独当冷启动标记。
- 完整 trace：`evidence/14-sep-touchid/20261211-cold-septrace/README.txt`；上游回复：[#4706 comment](https://github.com/aurora-silicon/linux/issues/4706#issuecomment-7622243795)。

## 证据

- `evidence/14-sep-touchid/touchid-works.txt`（现在的状态）
- `evidence/14-sep-touchid/touchid-cannot-test.txt`（旧引导下的失败，留作对照）
- `evidence/14-sep-touchid/setup-log.txt`、`sep-nodes.txt`、`services.txt`

（本仓库不包含 ECID、芯片 UID、序列号、校准字节或任何原始设备树内容。）

## 上游支持进度

[Linux PR #3823](https://github.com/aurora-silicon/linux/pull/3823) 已合并 J704 指纹传感器的设备树描述。[PR #3791](https://github.com/aurora-silicon/linux/pull/3791) 提供 J704 的 SEP 与 suspend-to-RAM 节点，已于 2026-12-07 合并为 `0d8f857`。发布包 -58 的 pin `84734bd0` 早于该合并，所以官方 -58 内核仍不会绑定 SEP；需要等 12-08 之后 pin 的版本，或者继续用当前自定义 stage2。
