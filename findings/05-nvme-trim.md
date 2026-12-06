# 加密根分区上 `fstrim` 不支持：dm-crypt 没开 `allow_discards`

**状态**：⚠️ TRIM 不可用；原 fio 输出不能证明 NVMe 吞吐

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

原始 fio 输出（512 MiB，direct，libaio；**不是已验证的 NVMe 吞吐**）：

命令使用 `--filename=/tmp/fio-test`，而本机 `/tmp` 是 tmpfs。旧记录没有提供当时目标文件位于 NVMe 文件系统的证据，`direct=1` 也不能把 tmpfs 变成磁盘。因此下面数字只作为历史输出保留，不能引用为 SSD 速度；需要另做位于实际 NVMe 文件系统上的受控测试，本轮没有重跑。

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
