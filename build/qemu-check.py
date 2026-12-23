#!/usr/bin/env python3
"""QEMU boot check for the CI-built LionRock OS ISO.

Boots the ISO's kernel/initrd directly (live-boot finds the squashfs on the
attached CD-ROM) with a serial console, waits for systemd graphical.target /
SDDM in the serial log, and takes a screendump. Success = graphical target
reached in serial log. Screenshot brightness is reported, not gated, because
CI rendering timing varies. Honest level: this verifies boot to the display
manager in QEMU only — not real hardware, not Calamares install.
"""
import os, socket, subprocess, sys, time

ISO = sys.argv[1]
KERNEL = sys.argv[2] if len(sys.argv) > 2 else ".ci-work/vmlinuz"
INITRD = sys.argv[3] if len(sys.argv) > 3 else ".ci-work/initrd.img"
OUTDIR = sys.argv[4] if len(sys.argv) > 4 else "dist"
TIMEOUT = int(os.environ.get("QEMU_TIMEOUT", "600"))
os.makedirs(OUTDIR, exist_ok=True)
serial_log = os.path.join(OUTDIR, "qemu-serial.log")
shot = os.path.join(OUTDIR, "qemu-screenshot.ppm")
sock_path = "/tmp/qemu-lionrock-ci.sock"
try:
    os.unlink(sock_path)
except FileNotFoundError:
    pass

cmd = ["qemu-system-x86_64", "-m", "4096", "-smp", "2",
       "-kernel", KERNEL, "-initrd", INITRD,
       "-append", ("boot=live components locales=zh_HK.UTF-8 "
                   "keyboard-layouts=us timezone=Asia/Hong_Kong "
                   "username=hkuser hostname=lionrock "
                   "console=tty0 console=ttyS0,115200"),
       "-cdrom", ISO, "-boot", "d", "-display", "none", "-vga", "std",
       "-net", "none", "-serial", f"file:{serial_log}",
       "-monitor", f"unix:{sock_path},server,nowait"]
if os.access("/dev/kvm", os.R_OK | os.W_OK):
    cmd += ["-enable-kvm", "-cpu", "host"]
    print("KVM: enabled")
else:
    print("KVM: unavailable, pure emulation (slower)")
print(" ".join(cmd))
proc = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)

def monitor(command):
    s = socket.socket(socket.AF_UNIX)
    s.connect(sock_path)
    s.settimeout(5)
    s.recv(4096)
    s.sendall((command + "\n").encode())
    time.sleep(2)
    s.close()

markers = ("Reached target graphical.target", "graphical.target",
           "Started sddm", "sddm.service")
deadline = time.time() + TIMEOUT
reached = False
while time.time() < deadline:
    if proc.poll() is not None:
        print(f"QEMU exited early: {proc.returncode}")
        break
    try:
        with open(serial_log, errors="ignore") as f:
            log = f.read()
    except FileNotFoundError:
        log = ""
    if any(m in log for m in markers):
        reached = True
        print("Serial log reached graphical target / SDDM")
        break
    time.sleep(10)

# Give the desktop a moment, then screendump regardless of outcome.
time.sleep(30 if reached else 0)
try:
    monitor(f"screendump {os.path.abspath(shot)}")
    if os.path.exists(shot):
        data = open(shot, "rb").read()
        pix = data.split(b"\n", 3)[3] if data.count(b"\n") >= 3 else b""
        bright = sum(1 for b in pix[::997] if b > 30)
        total = max(1, len(pix[::997]))
        print(f"Screenshot: {shot} size={len(data)} bright_samples={bright}/{total}")
except Exception as e:  # screenshot is evidence, not the gate
    print(f"Screenshot failed (non-fatal): {e}")

try:
    monitor("quit")
except Exception:
    proc.kill()

print("QEMU CHECK:", "PASS (graphical.target/SDDM in serial log)" if reached
      else "FAIL (graphical target not seen before timeout)")
sys.exit(0 if reached else 1)
