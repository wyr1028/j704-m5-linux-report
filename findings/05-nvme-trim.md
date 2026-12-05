# 加密根分区上 `fstrim` 不支持：dm-crypt 没开 `allow_discards`

**状态**：⚠️ 吞吐正常，TRIM 不可用

## 现象

```
$ sudo fstrim -v /
fstrim: /: the discard operation is not supported

$ cat /sys/block/dm-0/queue/discard_max_bytes
0

$ cat /sys/block/nvme0n1/queue/discard_max_bytes
2199023255040          ← 下层盘是支持的

$ sudo dmsetup table root | grep -o allow_discards
(无)                   ← dm-crypt 表里没有 allow_discards
```

吞吐（fio，512 MiB，direct，libaio）：

| 项目 | 结果 |
|---|---|
| 顺序写 1M qd16 | **15.6 GiB/s** |
| 顺序读 1M qd16 | **10.4 GiB/s** |
| 随机写 4K qd32 | 3.4 GiB/s |
| 随机读 4K qd32 | 2.3 GiB/s |

## 复现

```bash
sudo fstrim -v /
cat /sys/block/dm-0/queue/discard_max_bytes
sudo dmsetup table root | tr ' ' '\n' | grep -c allow_discards
```

## 说明

`allow_discards` 默认不开是常见的**安全默认值**（会泄露哪些块是空闲的信息），所以这可能不是 bug，而是这台机器安装时的加密配置选择。记在这里是因为 `hardware-validation` 的 `Internal NVMe storage (ANS): throughput, TRIM, flush across sleep` 这一行包含 TRIM，而本机这一项是"不支持"，需要有数据点说明原因。

## 证据

- `evidence/11-storage/fio-summary.txt`
- `evidence/11-storage/discard.txt`
- `evidence/11-storage/nvme-id.txt`
