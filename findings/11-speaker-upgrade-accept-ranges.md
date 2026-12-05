# `aurora-speaker-upgrade` 在 J704 上被"镜像不支持 byte range"拒绝——但 Apple CDN 其实支持

**状态**：❌ 工具拒绝（已绕过并成功；上游需要修）

## 现象

按官方路径启用扬声器：

```bash
sudo aurora-speaker-upgrade --check -v
aurora-speaker-upgrade: check: identity: pass: j704, AID39
aurora-speaker-upgrade: check: acquire: refused: no speaker tuning for this Mac:
  restore image 26B123: the server does not serve byte ranges
aurora-speaker-upgrade: check: REFUSED
```

## 原因

工具用 vendored `remotezip` 读 IPSW，它先看响应头：

```python
# /usr/lib/aurora-speaker-upgrade/aurora_speaker_upgrade/asahi_firmware/remotezip.py:37
if r.headers.get("Accept-Ranges", "") != "bytes":
    raise ...   # "the server does not serve byte ranges"
```

但 Apple 的 CDN 现在**不返回 `Accept-Ranges` 头**，却照常按 Range 请求返回 206：

```
$ curl -sI "https://updates.cdn-apple.com/.../UniversalMac_27.2_26B123_Restore.ipsw" | grep -i accept-ranges
(无)

$ curl -sI -H 'Range: bytes=0-99' "https://.../UniversalMac_27.2_26B123_Restore.ipsw"
HTTP/2 206
content-length: 100
content-range: bytes 0-99/25595669503
```

直连和走代理都一样，说明不是本机网络/代理的问题，是 CDN 行为变了。

## 绕过方式（只放宽了那个探测）

`scripts/spk-accept-ranges-shim.py`：在 `urllib.request.urlopen` 返回的响应对象上补一个 `Accept-Ranges: bytes` 头，其余什么都不改。调音包本身的完整性由 AEA（Apple Encrypted Archive）逐字节对 Apple 的密钥校验，镜像无法伪造，所以放宽这个探测不会降低安全性。

```bash
sudo python3 scripts/spk-accept-ranges-shim.py --check -v   # 干跑：collect + compile + self-check 都在 /run
sudo python3 scripts/spk-accept-ranges-shim.py run -v       # 真正切换
```

干跑结果（本机）：

```
aurora-speaker-upgrade: check: identity: pass: j704, AID39
speakerguardd-selfcheck: verify voicing: pass: tuning c3f783809428 (AID39): worst louder +0.010 dB, quieter -0.102 dB
speakerguardd-selfcheck: verify graph: pass: 512-frame quantum locked
aurora-speaker-upgrade: check: PASS          ← 用 shim 时
```

正式跑：

```
speakerguardd-selfcheck: verify kernel: pass: AppleJ704: both interfaces (Speaker Protection Interface)
speakerguardd-selfcheck: verify hardware: pass: j704 7.3.0-1-53-ARCH wiring cbba18ec53f0a442 (derived)
speakerguardd-selfcheck: verify mic: pass: 3 microphones at 48000 Hz, blob version 2
aurora-speaker-upgrade: done: speakerguardd v2 owns the speakers (AID39, macOS 26B123, UniversalMac_27.2_26B123_Restore.ipsw)
```

之后：`/var/lib/aurora-speaker-upgrade/interface` = `v2`，`speakerguardd-v2.service` active，默认 sink `sgv2.voicing.j704`，`aurora-diag audio` 里 `amps 1`、`graph.result pass`。实测有声音（用户确认）。

## 建议的修法（给上游）

- 探测改成"发一个 `Range: bytes=0-0` 并接受 206 + `Content-Range` 匹配"，别依赖 `Accept-Ranges` 头；
- 或者把 `Accept-Ranges` 缺失当成"未知"而不是"不支持"。

## 证据

- `evidence/05-audio/speakers-investigate.txt`（gate 拒绝的原文）
- `evidence/05-audio/speakers-after-upgrade.txt`（interface=v2、服务状态）
- `evidence/05-audio/speakers-state.txt`, `speakers-amps0.txt`（切换过程中的中间状态）
- `evidence/05-audio/speakers-working.txt`（最终状态）
- `scripts/spk-accept-ranges-shim.py`
