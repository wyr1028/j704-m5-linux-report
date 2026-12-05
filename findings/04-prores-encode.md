# ProRes 硬件编码打不开：`prores_v4l2m2m` 返回 EINVAL

**状态**：⚠️ 设备在、用户态打不开

## 现象

设备节点存在：

```
$ grep -H . /sys/class/video4linux/*/name | grep -i prores
/sys/class/video4linux/video10/name:apple-prores
/sys/class/video4linux/video11/name:apple-prores-decode
```

`aurora-diag status` 里 ProRes 是 `WORKS ... 1/1 bound (apple-prores)`。

但 ffmpeg 打开编码器失败：

```
$ ffmpeg -f lavfi -i testsrc2=size=1280x720:rate=30 -frames:v 30 \
         -vf format=nv12 -c:v prores_v4l2m2m /tmp/enc-prores.mov
[vost#0:0/prores_v4l2m2m] Could not open encoder before EOF
[vost#0:0/prores_v4l2m2m] Task finished with error: Invalid argument
```

试过 `format=nv12`（默认）和 `format=yuv422p10le`，都是 `Invalid argument`。

同一组测试里 **H264 和 HEVC 硬件编码是好的**：

```
$ ffmpeg ... -vf format=nv12 -c:v h264_v4l2m2m /tmp/enc-h264.mp4   → 1.0 MB, ffprobe 60 帧正常
$ ffmpeg ... -vf format=nv12 -c:v hevc_v4l2m2m /tmp/enc-hevc.mp4   → 1.0 MB, ffprobe 60 帧正常
```

## 复现

```bash
v4l2-ctl -d /dev/video10 --list-formats-out      # apple-prores 支持哪些输出格式
v4l2-ctl -d /dev/video10 --info
ffmpeg -f lavfi -i testsrc2=size=640x480:rate=30 -frames:v 10 \
       -vf format=nv12 -c:v prores_v4l2m2m -y /tmp/p.mov
```

## 期望 vs 实际

- 期望：`prores_v4l2m2m` 能完成 10 帧编码（同 `h264_v4l2m2m`）。
- 实际：`VIDIOC_STREAMON`/格式协商阶段 `EINVAL`，输出 0 字节。

## 相关上游 issue

- [#4094](https://github.com/aurora-silicon/linux/issues/4094) — `Media engine rows: MacBook Neo, M4 Pro and M5 Pro (AVD, AVE, MCTF, ProRes, JPEG, scaler, camera)`
- [#4091](https://github.com/aurora-silicon/linux/issues/4091) — ProRes DT/驱动在 T602x 上的启用方式（参考）

## 证据

- `evidence/12-codec/encode.txt`
- `evidence/12-codec/encode-extra.txt`
- `evidence/12-codec/video-nodes.txt`
