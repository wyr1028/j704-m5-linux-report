# CPU 只有 WFI 两档 idle，没有更深的簇级 idle 状态

**状态**：⚠️ 只有浅睡

## 现象

```
$ for s in /sys/devices/system/cpu/cpu0/cpuidle/state*; do
    echo "$(basename $s) $(cat $s/name) latency=$(cat $s/latency)"; done
state0 WFI latency=1
state1 WFI latency=1
```

cpu0（P 簇）、cpu6、cpu7、cpu8 四颗采样结果相同，都只有两个状态、都叫 `WFI`、latency 都是 1 µs。驻留计数在涨（state1 usage ≈ 1.2–1.9M，累计时间 ≈ 2700 s），说明确实在进 WFI，但**没有更省电的层级**（例如簇断电 / SoC 级 idle）。

## 复现

```bash
for c in 0 1 6 7 8; do echo "cpu$c"; for s in /sys/devices/system/cpu/cpu$c/cpuidle/state*; do
  echo "  $(basename $s) $(cat $s/name) $(cat $s/latency)"; done; done
```

## 期望 vs 实际

- 期望：`hardware-validation` 的 `CPU idle states (deep idle, residency)` 行要求"深度 idle"。
- 实际：只暴露 WFI，没有深度状态可测。

## 证据

- `evidence/10-cpu/cpuidle.txt`
- `evidence/09-smc-power/sleep-state.txt`
