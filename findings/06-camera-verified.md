# 摄像头：抓帧正常，用户目视确认画面正常

**状态**：✅

## 实测

设备与格式（`v4l2-ctl -d /dev/video0 --list-formats-ext`）：

```
/tmp$ v4l2-ctl -d /dev/video0 --list-formats-ext
	[0]: 'NV12' (Y/UV 4:2:0)
		Size: Discrete 1280x720
			Interval: Discrete 0.033s (30.000 fps)  ... 0.067s (15.000 fps)
		Size: Discrete 1440x1080
```

抓帧（离线文件，`evidence/06-camera/frame.jpg`）：

```
$ ffmpeg -f v4l2 -i /dev/video0 -frames:v 1 frame.jpg
$ ffprobe frame.jpg          -> mjpeg 1280x720
$ signalstats                -> YAVG 40.8  YMAX 255  SATAVG 4.9   （非黑帧）
```

实时预览：

```bash
setsid nohup ffplay -f v4l2 -video_size 1280x720 -framerate 30 -i /dev/video0 \
  </dev/null >/tmp/ffplay-cam.log 2>&1 &
```

窗口正常出图，**用户目视确认画面正常**（2026-12-05 19:51）。

## 仍未验证

- **摄像头隐私指示灯**：`/sys/class/leds/` 里没有任何 camera indicator 设备（见 [linux#4111](https://github.com/aurora-silicon/linux/issues/4111)）。灯是否物理点亮只能人眼看——预览开着的时候看一眼就知道。
- **12MP Center Stage / Desk View**：ISP 目前只暴露 1280x720 与 1440x1080 两档，全分辨率与自动构图未验证（见 [linux#4398](https://github.com/aurora-silicon/linux/issues/4398)）。

## 证据

- `evidence/06-camera/frame.jpg`、`frame-stats.txt`、`formats.txt`、`v4l2-devices.txt`、`relevent-nodes.txt`
