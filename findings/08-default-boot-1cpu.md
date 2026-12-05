# 默认引导路径起不来：安装器默认入口只起 1 个 CPU、greeter 黑屏

**状态**：❌ 默认路径不可用（本机靠手工 UKI 绕开）

## 现象

这是 [#551](https://github.com/aurora-silicon/alarm-aurora/issues/551) 的实测部分。安装器（Aurora Installer 0.1.0 Alpha 27 / Nightly 频道）写出的 Limine 条目用的是 `protocol: linux`，内核被加载到 CTXR 可执行窗口之外，结果是：

- 只有 1 个 CPU 上线（`/sys/devices/system/cpu/online` = `0`）
- GPU 没有绑定，显示屏停在黑屏 / KDE greeter 不出现
- 内核日志里五种单 CPU 签名（`does not fit window` / `keeping the secondary CPUs offline` 等）

本机能进桌面，是因为改成**手工构建的 UKI**（`systemd` ARM64 stub + `.linux`/`.initrd` + 保留交接的设备树，cmdline 里 `plymouth.enable=0`），由 Limine 以 `protocol: efi` 引导。这条路径下 10 个 CPU 全部上线、GPU 绑定、greeter 正常。

**所以本仓库的所有数据都来自"手工 UKI"这次启动**，`/proc/cmdline` 也不是安装器默认 cmdline（多了 `plymouth.enable=0`、`user4k=on`、两个 `systemd.set_credential_binary=...` 诊断单元）。

## 复现

```bash
cat /proc/cmdline
cat /sys/devices/system/cpu/online
journalctl -k | grep -iE 'does not fit window|keeping the secondary CPUs offline'
```

## 说明

这一行在板子上应该记为 **broken**（默认安装路径不可用），而不是"能用"。当前"能用"依赖用户自己做的引导变通。

## 相关上游 issue

- [alarm-aurora#551](https://github.com/aurora-silicon/alarm-aurora/issues/551) — 本机报告
- [#539](https://github.com/aurora-silicon/linux/issues/539) — 同一个 CTXR 窗口约束的原始记录

## 证据

- `evidence/02-boot/cmdline.txt`
- `evidence/02-boot/limine-conf.txt`
- `evidence/02-boot/bootstrap.txt`
- `evidence/01-machine/status.txt`
