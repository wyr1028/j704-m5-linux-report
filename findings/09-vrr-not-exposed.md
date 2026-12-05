# 内屏 VRR：面板声称支持，但桌面侧打不开

**状态**：⚠️ 无法验证

## 现象

- `aurora-diag status`：`WORKS eDP-1 ... 3024x1964@120Hz, VRR capable, HDR via dcp`
- `kscreen-doctor -o`：`Vrr: Never`，且没有设置入口：
  ```
  $ kscreen-doctor output.eDP-1.vrrPolicy.always
  Unable to parse arguments: output.eDP-1.vrrPolicy.always
  ```
- 切换刷新率时 DCP 的 mode_set 日志明确写 `VRR=NO`：
  ```
  apple-dcp ...: mode_set_gated(uint32_t, uint32_t): 3024x1964@120 Hz DSC=NO VRR=NO link: 1
  ```
- `/sys/class/drm/*/vrr_range`、`vrr_enabled` 都不存在。

顺带一个**与 [#1633](https://github.com/aurora-silicon/linux/issues/1633) 相反的数据点**：该 issue 说 14.7 内屏只暴露一个模式、没有 60 Hz；本机（14.2" M5 mini-LED）暴露 **6 个模式**：120 / 60 / 59.94 / 50 / 48 / 47.95，并且 120↔60 往返切换两次都成功、DCP 无 assert。

## 复现

```bash
kscreen-doctor -o | grep -E 'Modes|Vrr|HDR'
kscreen-doctor output.eDP-1.mode.3024x1964@60
kscreen-doctor output.eDP-1.mode.3024x1964@120
journalctl -k | grep -i 'mode_set_gated' | tail -3
ls /sys/class/drm/*/vrr_range
```

## 相关上游 issue

- [#1633](https://github.com/aurora-silicon/linux/issues/1633) — 14.7 内屏模式/VRR（本机数据与之相反：有多档模式）
- [#4405](https://github.com/aurora-silicon/linux/issues/4405) — J616s 上 VRR 开关改变不了 swap pacing
- [#3107](https://github.com/aurora-silicon/linux/issues/3107) — K114s（M5 Pro）打开 VRR 会让 DCP 崩

## 证据

- `evidence/03-display/hdr-vrr.txt`
- `evidence/03-display/refresh-switch.txt`
- `evidence/03-display/kscreen.txt`
- `evidence/03-display/vrr.txt`
