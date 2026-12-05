# 触摸板偶发跳点：libinput 报 `kernel bug: Touch jump detected and discarded`

**状态**：⚠️ 可用但偶发丢事件

## 现象

`journalctl -b -p err` 里反复出现（同一次启动内两次以上）：

```
kwin_wayland: Libinput: event5 - Apple MTP multi-touch: kernel bug:
  Touch jump detected and discarded.
  See https://wayland.freedesktop.org/libinput/doc/1.32.0/touchpad-jumping-cursors.html

kwin_wayland: Libinput: event5 - Apple MTP multi-touch: libinput bug:
  invalid gesture event GESTURE_EVENT_TAP_TIMEOUT in state GESTURE_STATE_HOLD
```

`aurora-diag status` 里 MTP 本身是正常的：

```
WORKS  MTP (keyboard, trackpad)  yes yes  AppleMTPFirmwareMac-...  4/4 bound
```

## 复现

```bash
journalctl -b -p err | grep -i 'touch jump\|libinput bug'
```
（日常使用一段时间后出现，非每次都有；本机在一次 ~40 分钟的会话里出现 2 次跳点 + 1 次手势状态机告警。）

## 相关上游 issue

- [#3723](https://github.com/aurora-silicon/linux/issues/3723)（已关闭）— J704 上 `394600000.mtp` 在 7.3.0-1-46 上启动崩溃；当前内核已不再崩溃，但仍有事件层告警，可作为该问题的后续数据点

## 证据

- `evidence/02-boot/journal-err.txt`
- `evidence/08-input/mtp.txt`
- `evidence/08-input/input-devices.txt`
