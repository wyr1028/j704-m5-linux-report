#!/bin/bash
# j704 (MacBook Pro 14" M5) Linux validation evidence collector
# Read-only by default. Every command's output goes to its own file.
# Run:  ./j704-collect.sh [outdir]
OUT=${1:-$HOME/j704-evidence}
mkdir -p "$OUT"/{01-machine,02-boot,03-display,04-gpu,05-audio,06-camera,07-wireless,08-input,09-smc-power,10-cpu,11-storage,12-codec,13-crypto,14-sep-touchid,15-bench}
cd "$OUT" || exit 1

run() { # run <file> <cmd...>
  local f=$1; shift
  { echo "\$ $*"; echo; "$@" 2>&1; } > "$f"
}

echo "collecting into $OUT ..."

# ---------- 01 machine ----------
run 01-machine/machine.txt          aurora-diag machine
run 01-machine/status.txt           aurora-diag status
run 01-machine/check.txt            aurora-diag check
run 01-machine/report.txt           aurora-diag report
run 01-machine/os-release.txt       cat /etc/os-release
run 01-machine/uname.txt            uname -a
run 01-machine/packages.txt         pacman -Q
run 01-machine/q-aurora.txt         bash -c 'pacman -Q | grep -Ei "aurora|aura|mesa|linux|firmware|sep|fprint"'

# ---------- 02 boot ----------
run 02-boot/cmdline.txt             cat /proc/cmdline
run 02-boot/limine-conf.txt         cat /boot/efi/limine.conf
run 02-boot/bootstrap.txt           ls -l /boot/efi /boot/efi/EFI /boot/efi/EFI/BOOT /boot/efi/aurora
run 02-boot/journal-err.txt         journalctl -b -p err --no-pager -o short-monotonic
run 02-boot/journal-warn.txt        journalctl -b -p warning --no-pager -o short-monotonic
run 02-boot/prev-boot-err.txt       journalctl -b -1 -p err --no-pager -o short-monotonic
run 02-boot/systemd-failed.txt      systemctl --failed --no-pager
run 02-boot/systemd-units.txt       systemctl list-units --type=service --all --no-pager
run 02-boot/plymouth.txt            bash -c 'plymouth --version 2>&1; echo; ls /usr/share/plymouth/themes 2>/dev/null'

# ---------- 03 display ----------
run 03-display/diag-display.txt     aurora-diag display status
run 03-display/diag-notch.txt       aurora-diag display notch
run 03-display/kscreen.txt          kscreen-doctor -o
run 03-display/drm-modes.txt        bash -c 'for f in /sys/class/drm/*/modes; do echo "== $f"; cat "$f"; done'
run 03-display/drm-status.txt       bash -c 'for f in /sys/class/drm/*/status /sys/class/drm/*/enabled; do echo -n "$f: "; cat "$f"; done'
run 03-display/vrr.txt              bash -c 'for f in /sys/class/drm/*/vrr_range /sys/class/drm/*/vrr_enabled; do echo -n "$f: "; cat "$f" 2>/dev/null; echo; done'
run 03-display/backlight.txt        bash -c 'for d in /sys/class/backlight/*; do echo "== $d"; for f in brightness max_brightness actual_brightness; do echo -n "$f: "; cat "$d/$f" 2>/dev/null; done; done'
run 03-display/panel.txt            bash -c 'cat /sys/class/drm/card*-eDP-*/edid 2>/dev/null | edid-decode 2>/dev/null || cat /sys/class/drm/card*-eDP-*/edid 2>/dev/null | xxd | head -40'
run 03-display/hdr-connector.txt    bash -c 'for f in /sys/class/drm/*/hdr_output_metadata /sys/class/drm/*/hdr_sink_metadata; do echo -n "$f: "; ls -l "$f" 2>/dev/null; done'

# ---------- 04 GPU ----------
run 04-gpu/diag-gpu.txt             aurora-diag gpu
run 04-gpu/diag-clocks.txt          aurora-diag clocks
run 04-gpu/vulkan-summary.txt       vulkaninfo --summary
run 04-gpu/vulkan-extensions.txt    bash -c 'vulkaninfo 2>/dev/null | grep -E "^VK_|deviceExtension" | sort -u'
run 04-gpu/vulkan-ray-mesh.txt      bash -c 'vulkaninfo 2>/dev/null | grep -iE "ray_query|ray_tracing|mesh_shader|acceleration_structure" | sort -u'
run 04-gpu/gl.txt                   glxinfo -B
run 04-gpu/drm-nodes.txt            bash -c 'ls -l /dev/dri; echo; for d in /dev/dri/card*; do echo "== $d"; cat /sys/class/drm/$(basename $d)/device/uevent 2>/dev/null; done'
run 04-gpu/devfreq.txt              bash -c 'for f in /sys/class/devfreq/*/*; do case "$f" in *name*|*cur_freq*|*min_freq*|*max_freq*|*available_frequencies*) echo -n "$f: "; cat "$f" 2>/dev/null;; esac; done'
run 04-gpu/firmware-gpu.txt         bash -c 'journalctl -b -o cat | grep -i "aurora .*gpu" | head -40'

# ---------- 05 audio ----------
run 05-audio/diag-audio.txt         aurora-diag audio
run 05-audio/cards.txt              cat /proc/asound/cards
run 05-audio/pcm.txt                bash -c 'aplay -l; echo; arecord -l'
run 05-audio/controls.txt           bash -c 'for c in /proc/asound/card*/; do echo "== $c"; amixer -c $(basename $c | tr -dc 0-9) controls 2>/dev/null | head -60; done'
run 05-audio/speakerguardd.txt      bash -c 'systemctl status speakerguardd --no-pager; echo; ls -l /etc/systemd/system/speakerguardd.service; echo; journalctl -u speakerguardd -b --no-pager | tail -20'
run 05-audio/amp-temps.txt          bash -c 'grep -r . /sys/class/hwmon/hwmon*/name | grep -i amp; for d in /sys/class/hwmon/hwmon*; do if grep -qi amp "$d/name" 2>/dev/null; then echo "== $d"; for t in "$d"/temp*_input; do echo -n "$(basename $t): "; cat "$t"; done; fi; done'
run 05-audio/pipewire.txt           bash -c 'pw-cli info 0 2>/dev/null | head; echo; wpctl status 2>/dev/null | head -40'

# ---------- 06 camera ----------
run 06-camera/v4l2-devices.txt      v4l2-ctl --list-devices
run 06-camera/formats.txt           bash -c 'for d in /dev/video*; do echo "== $d"; v4l2-ctl -d $d --list-formats-ext 2>&1 | head -30; done'
run 06-camera/relevent-nodes.txt    bash -c 'grep -H . /sys/class/video4linux/*/name'

# ---------- 07 wireless ----------
run 07-wireless/nmcli.txt           bash -c 'nmcli -f DEVICE,TYPE,STATE,CONNECTION dev; echo; nmcli -f GENERAL.DRIVER,GENERAL.HWADDR dev show wld0'
run 07-wireless/iw-link.txt         bash -c 'iw dev wld0 link; echo; iw dev wld0 info'
run 07-wireless/iw-bands.txt        bash -c 'iw phy | grep -E "Band|MHz|HT|VHT|HE|EHT" | head -80'
run 07-wireless/iw-6ghz.txt         bash -c 'iw phy | awk "/Band 4/,/Band 5/" | head -40'
run 07-wireless/bt.txt              bash -c 'bluetoothctl show; echo; bluetoothctl devices; echo; rfkill list'
run 07-wireless/regdom.txt          bash -c 'iw reg get'

# ---------- 08 input ----------
run 08-input/input-devices.txt      bash -c 'grep -A4 -i "Name=" /proc/bus/input/devices'
run 08-input/libinput.txt           bash -c 'libinput list-devices 2>/dev/null || echo "libinput list-devices needs root"'
run 08-input/mtp.txt                bash -c 'dmesg | grep -iE "mtp|dockchannel|haptic" | head -20'
run 08-input/diag-haptic.txt        aurora-diag haptic
run 08-input/diag-kbd.txt           aurora-diag kbd status
run 08-input/kbd-backlight.txt      bash -c 'for d in /sys/class/leds/*kbd* /sys/class/leds/*::kbd_backlight; do [ -e "$d" ] || continue; echo "== $d"; for f in brightness max_brightness; do echo -n "$f: "; cat "$d/$f" 2>/dev/null; done; done'

# ---------- 09 SMC / power ----------
run 09-smc-power/diag-sensors.txt   aurora-diag sensors
run 09-smc-power/diag-fan.txt       aurora-diag fan list
run 09-smc-power/upower.txt         bash -c 'for d in $(upower -e); do echo "== $d"; upower -i "$d"; done'
run 09-smc-power/psu.txt            bash -c 'for d in /sys/class/power_supply/*; do echo "== $d"; for f in type status capacity voltage_now current_now power_now online cycle_count charge_full charge_full_design; do [ -e "$d/$f" ] && { echo -n "$f: "; cat "$d/$f"; }; done; done'
run 09-smc-power/hwmon.txt          bash -c 'for d in /sys/class/hwmon/hwmon*; do echo "== $d ($(cat $d/name 2>/dev/null))"; for t in "$d"/temp*_input; do [ -e "$t" ] && echo -n "$(basename $t): $(cat $t) "; done; echo; done'
run 09-smc-power/powerprofiles.txt  powerprofilesctl list
run 09-smc-power/power-meters.txt   bash -c 'cat /sys/class/powercap/*/name 2>/dev/null; echo; for f in /sys/class/powercap/*/energy_uj; do echo -n "$f: "; cat $f; done'
run 09-smc-power/thermal.txt        bash -c 'ls /sys/class/thermal; echo; for z in /sys/class/thermal/thermal_zone*; do echo -n "$(cat $z/type): "; cat $z/temp; done'
run 09-smc-power/sleep-state.txt    bash -c 'cat /sys/power/mem_sleep /sys/power/state; echo; systemctl status systemd-suspend.service --no-pager | head -5'

# ---------- 10 CPU ----------
run 10-cpu/lscpu.txt                lscpu
run 10-cpu/cpuinfo-features.txt     bash -c 'grep -m1 -E "^Features|^flags" /proc/cpuinfo'
run 10-cpu/sme-mte.txt              bash -c 'echo "== features"; grep -m1 -E "^Features" /proc/cpuinfo | tr " " "\n" | grep -iE "sme|mte|bf16|i8mm|sve|fhm" ; echo; echo "== kernel config"; zcat /proc/config.gz 2>/dev/null | grep -E "ARM64_MTE|ARM64_SME|ARM64_SVE" || grep -E "ARM64_MTE|ARM64_SME|ARM64_SVE" /boot/config-* 2>/dev/null'
run 10-cpu/cpu-x.txt                cpu-x --dump
run 10-cpu/cpufreq.txt              bash -c 'for p in /sys/devices/system/cpu/cpufreq/policy*; do echo "== $p"; for f in affected_cpus related_cpus scaling_driver scaling_governor scaling_cur_freq cpuinfo_min_freq cpuinfo_max_freq; do [ -e "$p/$f" ] && { echo -n "$f: "; cat "$p/$f"; }; done; done'
run 10-cpu/cpuidle.txt              bash -c 'for c in 0 6 7 8; do echo "== cpu$c"; for s in /sys/devices/system/cpu/cpu$c/cpuidle/state*; do [ -e "$s" ] || continue; echo -n "$(basename $s) $(cat $s/name): latency=$(cat $s/latency) usage=$(cat $s/usage) time=$(cat $s/time) "; echo; done; done'
run 10-cpu/online.txt               bash -c 'cat /sys/devices/system/cpu/online; cat /sys/devices/system/cpu/offline 2>/dev/null'
run 10-cpu/perf.txt                 bash -c 'for e in cycles instructions branches branch-misses; do echo "== $e"; perf stat -e $e -- sleep 0.2 2>&1 | tail -4; done'
run 10-cpu/perf-bigcore.txt         bash -c 'echo "== pinned to cpu8"; taskset -c 8 perf stat -e cycles -- sleep 0.2 2>&1 | tail -4; echo "== pinned to cpu0"; taskset -c 0 perf stat -e cycles -- sleep 0.2 2>&1 | tail -4'

# ---------- 11 storage ----------
run 11-storage/nvme.txt             bash -c 'lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT; echo; nvme list 2>/dev/null'
run 11-storage/nvme-id.txt          bash -c 'sudo -n nvme id-ctrl /dev/nvme0 2>&1 | head -40; echo "---"; sudo -n smartctl -a /dev/nvme0 2>&1 | head -40'
run 11-storage/fio.txt              fio --name=seqwrite --filename=/tmp/fio-test --size=512M --bs=1M --rw=write --direct=1 --ioengine=libaio --iodepth=16 --output-format=terse 2>&1 | tail -3
run 11-storage/fio-read.txt         fio --name=seqread --filename=/tmp/fio-test --size=512M --bs=1M --rw=read --direct=1 --ioengine=libaio --iodepth=16 --output-format=terse 2>&1 | tail -3
run 11-storage/fio-randread.txt     fio --name=randread --filename=/tmp/fio-test --size=512M --bs=4k --rw=randread --direct=1 --ioengine=libaio --iodepth=32 --output-format=terse 2>&1 | tail -3
run 11-storage/trim.txt             bash -c 'sudo -n fstrim -v / 2>&1'

# ---------- 12 codec ----------
run 12-codec/vainfo.txt             bash -c 'vainfo 2>&1 | head -60'
run 12-codec/vainfo-profiles.txt    bash -c 'vainfo 2>&1 | grep -iE "VAProfile" | sort -u'
run 12-codec/video-nodes.txt        bash -c 'grep -H . /sys/class/video4linux/*/name | sort'
run 12-codec/v4l2-m2m.txt           bash -c 'for d in /dev/video*; do n=$(cat /sys/class/video4linux/$(basename $d)/name 2>/dev/null); echo -n "$d $n: "; v4l2-ctl -d $d --info 2>&1 | grep -oE "Driver name *: .*" | head -1; done'
run 12-codec/ffmpeg-hwaccels.txt    bash -c 'ffmpeg -hide_banner -hwaccels; echo; ffmpeg -hide_banner -encoders | grep -iE "v4l2|h264|hevc|av1|prores" | head -20'
run 12-codec/ane.txt                aurora-diag ane

# ---------- 13 crypto ----------
run 13-crypto/aes-in-proc.txt       bash -c 'grep -iE "^(name|driver)" /proc/crypto | paste - - | grep -i aes | sort -u | head -30'
run 13-crypto/cryptsetup-bench.txt  bash -c 'cryptsetup benchmark --cipher aes-xts --key-size 256 2>&1 | tail -6; echo; cryptsetup benchmark --cipher aes-cbc --key-size 256 2>&1 | tail -4'
run 13-crypto/aes-modules.txt       bash -c 'lsmod | grep -iE "aes|crypto"; echo; dmesg | grep -iE "apple-aes|aes" | head -10'

# ---------- 14 SEP / Touch ID ----------
run 14-sep-touchid/services.txt     bash -c 'for u in aurora-sep.service aurora-sep.timer aurora-touchid-boot.service aurora-touchid-setup.service aurora-touchid-rearm.service fprintd.service; do echo "== $u"; systemctl status $u --no-pager 2>&1 | head -8; done'
run 14-sep-touchid/setup-log.txt    bash -c 'journalctl -u aurora-touchid-setup.service -b --no-pager'
run 14-sep-touchid/sep-nodes.txt    bash -c 'ls -l /dev/sep* 2>&1; echo; find /sys/firmware/devicetree -iname "*sep*" 2>/dev/null | head; echo; grep -i sep /proc/device-tree/compatible 2>/dev/null'
run 14-sep-touchid/dt-search.txt    bash -c 'grep -rl "sep" /proc/device-tree 2>/dev/null | head -10; echo "---"; ls /proc/device-tree | head -40'
run 14-sep-touchid/xart.txt         bash -c 'aurora-xart --help 2>&1 | head -20; echo; aurora-xart list 2>&1 | head -30'
run 14-sep-touchid/fprintd.txt      bash -c 'fprintd-list $(whoami) 2>&1 | head -10'

# ---------- 15 benchmarks ----------
run 15-bench/vkmark.txt             bash -c 'timeout 240 vkmark --duration=5 2>&1 | tail -30'
run 15-bench/vkmark-wayland.txt     bash -c 'timeout 240 vkmark --winsys=wayland --duration=5 2>&1 | tail -30'

rm -f /tmp/fio-test
echo "done: $(find "$OUT" -type f | wc -l) files, $(du -sh "$OUT" | cut -f1)"
