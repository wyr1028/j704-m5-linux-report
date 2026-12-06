# 默认引导路径起不来：安装器默认入口只起 1 个 CPU、greeter 黑屏

**后续结果（2026-12-06）**：`aurora-boot 20261018-29` 已自动生成 `protocol: efi` 的 UKI 默认入口，本机已通过该官方 UKI 启动，10 个 CPU 在线。菜单更新问题已解决；[验证回执](https://github.com/aurora-silicon/alarm-aurora/issues/551#issuecomment-7451137236)。下面保留修复前的复现过程，不能再据此判定当前默认 UKI 路径不可用。旧 `protocol: linux` 条目作为回退保留，其旧失败证据不等于默认 UKI 仍失败。

## 现象

这是 [#551](https://github.com/aurora-silicon/alarm-aurora/issues/551) 的实测部分。安装器（Aurora Installer 0.1.0 Alpha 27 / Nightly 频道）写出的 Limine 条目用的是 `protocol: linux`，内核被加载到 CTXR 可执行窗口之外，结果是：

- 只有 1 个 CPU 上线（`/sys/devices/system/cpu/online` = `0`）
- GPU 没有绑定，显示屏停在黑屏 / KDE greeter 不出现
- 内核日志里五种单 CPU 签名（`does not fit window` / `keeping the secondary CPUs offline` 等）

本机能进桌面，是因为改成**手工构建的 UKI**（`systemd` ARM64 stub + `.linux`/`.initrd` + 保留交接的设备树，cmdline 里 `plymouth.enable=0`），由 Limine 以 `protocol: efi` 引导。这条路径下 10 个 CPU 全部上线、GPU 绑定、greeter 正常。

硬件可用性的测试来自手工 UKI 启动。它使用 `plymouth.enable=0`，并包含用于采集日志的 systemd 参数；原版安装的命令行单独记录。

## initramfs 更新后复现

12 月 5 日 18:10（北京时间），手工 UKI 仍能启动 KDE，10 核上线并出现 `renderD128`。18:57 的 initramfs 刷新同时生成了新的 Limine 菜单，唯一的 `protocol: linux` 入口会卡在 Aurora 标志，而旧 UKI 文件依然在 EFI 分区内。内核 Image 哈希保持一致，initramfs 哈希已变化。具体触发刷新的命令没有记录。

随后在 macOS 侧用当前内核、刷新后的 initramfs 和当前参数重建 UKI，并恢复 `protocol: efi` 为默认入口。已读回核对 EFI；重建后第一次实机启动仍待验证。[回归报告](https://github.com/aurora-silicon/alarm-aurora/issues/551#issuecomment-7437788264)

## 复现

```bash
cat /proc/cmdline
cat /sys/devices/system/cpu/online
journalctl -k | grep -iE 'does not fit window|keeping the secondary CPUs offline'
```

## 说明

修复前应记录为 broken，因为当时依赖手工 UKI 变通。`aurora-boot -29` 的生成器修复及后续官方 UKI 启动回执取代这个旧状态；实时支持状态以硬件验证板为准。

## 相关上游 issue

- [alarm-aurora#551](https://github.com/aurora-silicon/alarm-aurora/issues/551) — 本机报告
- [alarm-aurora PR #539](https://github.com/aurora-silicon/alarm-aurora/pull/539) — 让菜单生成器自动使用 UKI，覆盖 CTXR 启动路径

## 证据

- `evidence/02-boot/cmdline.txt`
- `evidence/02-boot/limine-conf.txt`
- `evidence/02-boot/limine-regeneration.txt`
- `evidence/02-boot/bootstrap.txt`
- `evidence/01-machine/status.txt`
