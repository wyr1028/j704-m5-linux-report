# 专用 AES 引擎没有绑定：`apple-aes` 在 T8142-J704 上不存在，实际跑在 ARM CE 上

**状态**：❌ 专用引擎未启用（功能本身可用，只是走通用实现）

## 现象

```
$ grep -E '^(name|driver)' /proc/crypto | paste - - | grep -i apple
(空)

$ grep -A6 '^name *: xts(aes)' /proc/crypto | grep -E 'driver|priority'
driver: xts-aes-lib     priority: 110
driver: xts-aes-neonbs  priority: 250
driver: xts-aes-ce      priority: 300   ← 实际在用
```

`cryptsetup benchmark --cipher aes-xts --key-size 256` → **2950 MiB/s 加密 / 2995 MiB/s 解密**（ARMv8 加密扩展的水平，不是专用引擎的水平）。

## 复现

```bash
grep -iE 'apple' /proc/crypto
grep -A6 '^name *: xts(aes)' /proc/crypto
cryptsetup benchmark --cipher aes-xts --key-size 256
```

## 期望 vs 实际

- 期望（见 [#4107](https://github.com/aurora-silicon/linux/issues/4107)）：`T8142-J704` 的 AES 引擎在 DT 和驱动里被启用，`/proc/crypto` 出现 `apple-aes`，块加密走它。
- 实际：没有任何 `apple-aes` 条目，加密由 `xts-aes-ce` 完成。

## 相关上游 issue

- [#4107](https://github.com/aurora-silicon/linux/issues/4107) — `crypto: apple-aes: enable T6050 (M5 Pro/Max/Ultra) and T8142-J704 AES engines`（正是本机）
- [#4100](https://github.com/aurora-silicon/linux/issues/4100) — T602x 的同类工作（参考实现方式）

## 证据

- `evidence/13-crypto/aes-driver.txt`
- `evidence/13-crypto/aes-bench.txt`
- `evidence/13-crypto/aes-in-proc.txt`
