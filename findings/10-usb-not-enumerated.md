# 没有任何 USB 总线：`dwc3_apple` 绑定了三个控制器，但没有 xhci HCD / UDC

**状态**：❌ USB-C 数据口不可用（供电正常）

## 现象

`lsusb` 输出为空，`/sys/bus/usb/devices` 是空目录，`/dev/bus/usb` 不存在：

```
$ lsusb -t
(空)
$ ls /sys/bus/usb/devices/
(空)
$ ls /dev/bus/usb
ls: cannot access '/dev/bus/usb': No such file or directory
```

但三个控制器**都**绑到了 `dwc3-apple`：

```
$ ls /sys/bus/platform/drivers/dwc3-apple/
402280000.usb  40a280000.usb  41a280000.usb  bind  module  uevent  unbind
```

角色切换器停在"等供应商"：

```
$ for d in /sys/class/usb_role/*; do echo -n "$(basename $d): "; cat $d/waiting_for_supplier; done
402280000.usb-role-switch: 0
40a280000.usb-role-switch: 0
41a280000.usb-role-switch: 0
$ ls /sys/class/usb_role/402280000.usb-role-switch/
device  power  subsystem  uevent  waiting_for_supplier     ← 没有 role 文件
```

Type-C 口也没有 partner，即使插着电：

```
$ for p in /sys/class/typec/port*; do echo "== $p"; ls $p/partner 2>/dev/null || echo "  (无 partner)"; done
== /sys/class/typec/port0  (无 partner)
== /sys/class/typec/port1  (无 partner)
== /sys/class/typec/port2  (无 partner)
```

也没有 host/user 侧对象：

```
$ ls /sys/class/usb_host        → 不存在
$ ls /sys/class/udc             → 空
$ lsmod | grep -E 'xhci|dwc3|udc' 
dwc3_apple 81920 3
xhci_plat_hcd 65536 0
dwc3 180224 1 dwc3_apple
udc_core 114688 1 dwc3
phy_apple_atc 229376 34 dwc3_apple
```

内核日志里唯一的 USB 相关行是一堆 `Fixed dependency cycle(s)`（`usb@402280000` ↔ `phy@403000000` ↔ `usb-pd@c/connector`、`dcp/typec-routes/route@0`），`xhci_hcd` / `dwc3` 一行 probe 日志都没有：

```
$ journalctl -k -b -o cat | grep -iE 'dwc3|xhci'
(空)
```

## 复现

```bash
lsusb -t
ls /sys/bus/usb/devices/ /sys/class/usb_host /sys/class/udc
ls -l /sys/bus/platform/drivers/dwc3-apple/
cat /sys/class/usb_role/*/waiting_for_supplier
ls /sys/class/typec/port*/partner
journalctl -k -b -o cat | grep -iE 'dwc3|xhci|Fixed dependency cycle'
```

## 期望 vs 实际

- 期望：插 U 盘/键盘到 USB-C 口时出现 xHCI 总线（`/sys/bus/usb/devices/*-0:1`），`lsusb` 能看到 root hub。
- 实际：没有 host 侧也没有 gadget 侧对象，USB 完全不可用；供电（PD）走的是 `tps6598x*`/`macsmc-ac`，不受影响。

## 影响

- `hardware-validation` 里 `USB-C data / USB4 / Thunderbolt`、`TB PCIe tunnelling`、`TB 隧道显示`、`HDMI-CEC`、外接 USB 键盘/网卡/存储 全部无法测——不是"没插设备"，是**没有总线**。
- 与本机之前报过的 [#3723](https://github.com/aurora-silicon/linux/issues/3723)（MTP 崩溃、`pcie@1cb0000000` disabled）不是同一现象：那个是 MTP/PCIe，这个是 USB 角色切换没有完成。

## 证据

- `evidence/07-wireless/usb-topology.txt`
- `evidence/07-wireless/usb-dwc3.txt`
- `evidence/07-wireless/usb-role-supplier.txt`
- `evidence/07-wireless/usb-atc.txt`
- `evidence/07-wireless/usb-controller-detail.txt`

（不包含任何 USB 设备序列号——本机没有 USB 设备可枚举。）
