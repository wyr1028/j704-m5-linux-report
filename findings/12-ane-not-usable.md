# 能不能用 ANE？内核能，用户态还不能

**结论（2026-12-05，J704 / T8142）**：**现在用不了**。设备在、内核驱动绑上了，但用户态工具没有这个芯片的驱动。

## 内核侧：就绪

```
$ ls -l /dev/accel/accel0
crw-rw----+ 1 root accel 261, 0 /dev/accel/accel0

$ aurora-diag ane
driver          : ane_t6021        (driver_bound: true)
compatible      : ['apple,t8142-ane']
dt_status       : okay            (soc/ane@420000000)
generation      : null
firmware_version: null
client_count    : 0               clients_complete: true
power_state     : suspended       wedged: 0
counters        : {busy_ns: 0, jobs: 0}
```

内核日志里 ANE 那条链都建起来了：

```
OF: reserved mem: ... ane-firmware-data@1000207c000 (2752 KiB) nomap non-reusable
OF: reserved mem: ... ane-firmware-text@10000c44000 (752 KiB) nomap non-reusable
apple-dart 421800000.iommu: cold ANE DART: inherited streams preserved; SID0 only
apple-dart 421820000.iommu: cold ANE DART: inherited streams preserved; SID0 only
apple-dart 421840000.iommu: cold ANE DART: inherited streams preserved; SID0 only
platform 420000000.ane: Adding to iommu group 12
```

## 用户态：直接拒绝

```
$ omarchy-ane-smoke
omarchy-ane-smoke: unavailable: t8142: no omarchy-ane driver for this chip
{"name": "add-fixture", "chip": "t8142", "die": 0,
 "available": false, "reason": "t8142: no omarchy-ane driver for this chip"}
```

工具内置的芯片表里没有 T8142：

```
t6000 t6001 t6002 t6020 t6021 t6022 t6030 t6031 t6034 t8103 t8112 t8122
（没有 t8142，也没有 M5 Pro/Max 的 t6050）
```

`generation` 和 `firmware_version` 一直是 `null`（root 下也一样），和"没有这个芯片的驱动"对得上——驱动没法回答"这是第几代 / 固件什么版本"。

## 还有一层门槛

`/dev/accel/accel0` 是 `root:accel 0660`，本用户只在 `wheel` 组：

```
uid=1000(wyr) gid=1000(wyr) groups=1000(wyr),998(wheel)
```

所以将来支持了，也要把用户加进 `accel` 组（或等 udev 规则）才能直接跑，否则得 `sudo`。

## 要等什么

- **内核/DT**：M5 家族的 ANE 使能还在推进，例如 [linux#4115](https://github.com/aurora-silicon/linux/issues/4115)（t6050，M5 Pro/Max/Ultra）与 [#4113](https://github.com/aurora-silicon/linux/issues/4113)（T8122 的同类工作）。T8142 的节点已经是 `okay`，驱动也绑上了。
- **用户态**：`omarchy-ane` 需要加 t8142 的驱动（编译/调度/固件加载），`omarchy-ane-run` 的 `--dev N` 也只是选设备号。上游收集更多机器的资格数据在 [joshuaswarren/omarchy-ane#304](https://github.com/joshuaswarren/omarchy-ane/issues/304)。

## 证据

- `evidence/12-codec/ane-usability.txt`
- `evidence/12-codec/ane-detail.txt`
- `evidence/12-codec/ane.txt`
