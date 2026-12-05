# USB 能不能用？能 —— 插上手机就起来了（原先的报告是错的，已撤回）

**结论（2026-12-05 19:40，J704 / T8142）**：**USB 数据通路可用**。手机插在 USB-C 口上，xHCI 主机才注册，总线随即出现。

## 实测

```
$ lsusb -t
/:  Bus 001.Port 001: Dev 001, Class=root_hub, Driver=xhci-hcd/1p, 480M
    |__ Port 001: Dev 002, If 0, Class=Imaging, Driver=[none], 480M
/:  Bus 002.Port 001: Dev 001, Class=root_hub, Driver=xhci-hcd/1p, 10000M

$ lsusb
Bus 001 Device 002: ID 05ac:12a8 Apple, Inc. iPhone

$ cat /sys/bus/usb/devices/1-1/speed
480
```

`usbmuxd` + `libimobiledevice` 之后设备可被识别：

```
$ idevice_id -l
<手机 UDID，本仓库不留存>
```

## 之前为什么判断成"没有 USB 总线"

之前几次检查时机器上只插着充电线（或什么都没插），此时：

```
/sys/bus/usb/devices       → 空
/sys/class/usb_host        → 不存在
/sys/class/udc             → 空
/sys/class/typec/port*/partner → 空
/sys/class/usb_role/*/role → 没有 role 文件（只有 waiting_for_supplier）
```

所以不是坏了，而是 **host 侧按需注册**：Type-C 口上没有带 data role 的 partner 时，角色切换器没有 role，xHCI 也就不会注册。插上手机以后三样都出现了。

**已据此撤回上游报告**：[linux#4499](https://github.com/aurora-silicon/linux/issues/4499) 以 `not planned` 关闭，并附了更正说明。

## 需要补的一条系统配置（本机改动，已记录）

`usbmuxd` 以 `usbmux` 用户运行，默认拿不到 `/dev/bus/usb/...` 的写权限：

```
usbmuxd: libusb: error [get_usbfs_fd] ... errno=13
usbmuxd: libusb requires write access to USB device nodes
usbmuxd: Could not open device 1-2: LIBUSB_ERROR_ACCESS
```

Arch 自带的 `39-usbmuxd.rules` 只加了 `TAG+="systemd"`，没有给 `usbmux` 组权限。新增规则（`scripts/40-usbmuxd-access.rules`）：

```
SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ENV{PRODUCT}=="5ac/12[9a][0-9a-f]/*|5ac/8600/*", GROUP="usbmux", MODE="0660"
```

装法：

```bash
sudo install -m644 scripts/40-usbmuxd-access.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=usb --action=change
sudo systemctl restart usbmuxd
```

之后 `ls -l /dev/bus/usb/001/002` → `crw-rw----+ 1 usbmux usbmux`，`idevice_id -l` 能列出手机。

## 下一步（需要手机上操作）

```
$ idevicepair pair
ERROR: Please accept the trust dialog on the screen of device <UDID>, then attempt to pair again.
```

手机上点"信任 / Trust"并输入锁屏密码后，再跑 `idevicepair pair` → `ideviceinfo` 就能读到设备信息（文件名、型号、电量等）。这一步只能人来做。

## 证据

- `evidence/07-wireless/usb-with-phone.txt`（插上手机后的总线、速度、接口、供电）
- `evidence/07-wireless/usb-topology.txt`（插手机之前：无总线，作为对照）
- `scripts/40-usbmuxd-access.rules`

## 信任之后：整条数据通路验证通过

手机上点"信任"并输入密码后：

```
$ idevicepair validate
SUCCESS: Validated pairing with device <UDID>

$ ideviceinfo
DeviceName:  <device-id-redacted>
ProductType: iPhone18,1
ProductVersion: 27.2
BuildVersion: 24B119
HardwareModel: V53AP
CPUArchitecture: arm64e
RegionInfo: CH/A
```

USB 网络共享的 `ipheth` 也绑上了（热点没开，所以接口是 DOWN）：

```
$ sudo modprobe ipheth
$ ip -br link
lo    UNKNOWN
wld0  UP
enu1c4i2  DOWN
```

所以这块板子的 USB-C 数据通路是**完整可用**的：主机注册 → 枚举 → usbmuxd/lockdown 配对 → ipheth 建接口。

### 没测到的

- 文件访问要 `ifuse`（libfuse2），没装；
- 截屏要先把 Developer Disk Image 挂到手机上（`Could not start screenshotr service: Invalid service`），没做；
- USB4/雷电扩展坞仍然没有硬件可测。

### 证据

- `evidence/07-wireless/phone-data-path.txt`（UDID 已替换为 `<UDID>`）

## 三个 Type-C 口逐个测过：都能用

每个口对应一个独立的 dwc3 控制器（从 `/sys/class/typec/port*/supplier:*usb*` 读出来的）：

| 口 | 控制器 | 结果 |
|---|---|---|
| port0 | `40a280000.usb` | ✅ host 注册 + 手机枚举（19:42:53 → 19:43:19） |
| port1 | `402280000.usb` | ✅ host 注册 + 手机枚举（19:43:28 → 19:43:53） |
| port2 | `41a280000.usb` | ✅ host 注册 + 手机枚举（19:43:59 → 19:44:05，之后一直保持） |

换口后配对不需要重做：在 port2 上 `idevicepair validate` 仍然 `SUCCESS`，`ideviceinfo` 照常读到机型与 iOS 版本。

两次插拔之间的空档（19:43:22–19:43:27、19:43:56–19:43:57）三个控制器都是 `0` 条总线，说明 host 是真的随 partner 注册/注销，而不是缓存的。

**注意**：这轮测试期间充电器没插，`macsmc-battery` 一直是 `Discharging`，也就是笔记本在给手机供电（−2.3 … −2.8 A）。"每个口能不能给笔记本充电"没有测。

### 证据

- `evidence/07-wireless/typec-three-ports.txt`（逐秒状态表与结论）
- `evidence/07-wireless/phone-data-path.txt`（配对与 `ideviceinfo`）

## 三个口到底对应机器哪一侧（从内核 DT 读出来的）

`arch/arm64/boot/dts/apple/t8142-j704-usb.dtsi` 开头写着：

```
* Type-C ports: left-front (ATC0) and left-rear (ATC1) on nub SPMI A0,
* right (ATC3) on nub SPMI A1. ATC2 has no connector: it drives the HDMI
* port through a DisplayPort to HDMI converter.
```

节点标签与控制器地址：

| 我们的编号 | 控制器 | DT 里的 ATC | DT 里的 label | 机身位置 |
|---|---|---|---|---|
| typec `port0` | `usb@40a280000` (dwc3_1) | ATC1 | `USB-C Left-rear` | 左侧靠 **MagSafe** 那个 |
| typec `port1` | `usb@402280000` (dwc3_0) | ATC0 | `USB-C Left-front` | 左侧靠 **耳机孔** 那个 |
| typec `port2` | `usb@41a280000` (dwc3_3) | ATC3 | `USB-C Right` | **右侧**那个 |

另外 ATC2 **没有连接器**，它通过 DisplayPort→HDMI 转换器驱动 HDMI 口——这解释了为什么 HDMI 走的是 DCP 那条路，而不是 USB-C 的 ATC 通路。

对照本次插拔顺序（先左后=port0、再左前=port1、最后右=port2），三段的实测时间与位置完全对应，结论不变：**三个口都能用**。
