# 内置扬声器被内核锁着：`speakerguardd` 在 J704 上被 mask

**状态**：⚠️ 无法出声（保护机制未运行）

## 现象

```
$ systemctl status speakerguardd
○ speakerguardd.service
     Loaded: masked (Reason: Unit speakerguardd.service is masked.)
     Active: inactive (dead)

$ ls -l /etc/systemd/system/speakerguardd.service
/etc/systemd/system/speakerguardd.service -> /dev/null
```

`aurora-diag status`：

```
ABSENT   speakerguardd      no  no  -   speakerguardd inactive, armed None, governor None, hottest coil None C
WORKS    amplifier temperatures  yes yes -  6 amps
```

包是装着的：`speakerguardd-v2 1.0.0alpha.2-20`、`aurora-audio`、`aurora-speaker-upgrade 0.1-0.36`。

## 复现

```bash
pacman -Q speakerguardd-v2 aurora-audio
systemctl status speakerguardd
readlink -f /etc/systemd/system/speakerguardd.service
aurora-diag status | grep -iE 'speaker|amplifier'
```

## 说明

这台机器的扬声器调音（LSM2 / 分频 / 限幅）需要从 macOS 一侧的东西里取，`aurora-speaker-upgrade` 负责这件事。内核互锁在 `speakerguardd` 没运行时会保持静音，所以这是**设计上的安全行为**，不是驱动 bug——但用户体验上等于"没有声音"，且 `aurora-diag check` 会把它算成 `ABSENT`。

## 相关上游 issue

- [omarchy-aurora#10](https://github.com/aurora-silicon/omarchy-aurora/issues/10) — J704 上 `aurora-audio`/`speakerguardd` 升级冲突与 overlay 运行时依赖
- [speakerguardd#274](https://github.com/aurora-silicon/speakerguardd/issues/274) — 首次启动时 `aurora-speaker-upgrade` 在首个用户存在之前就运行、被拒绝后不再重试，扬声器一直关着

## 证据

- `evidence/05-audio/speakerguardd.txt`
- `evidence/05-audio/diag-audio.txt`
- `evidence/05-audio/amp-temps.txt`
