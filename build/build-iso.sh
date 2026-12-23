#!/usr/bin/env bash
# LionRock OS public test ISO — reproducible CI build (GitHub Actions, ubuntu runner).
# Builds Debian 13 (trixie) amd64 live ISO: debootstrap + apt in chroot +
# overlay + slimming + audit neutralisation + squashfs (zstd) + GRUB BIOS/UEFI.
# No secrets are used or embedded. Output: dist/LionRockOS-<version>-amd64.iso
set -euo pipefail

VERSION="${VERSION:-0.1-test}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
WORK="${WORK:-$ROOT/.ci-work}"
CHROOT="$WORK/chroot"
ISO_DIR="$WORK/iso"
DIST="$ROOT/dist"
ISO_NAME="LionRockOS-${VERSION}-amd64.iso"
MIRROR="${DEBIAN_MIRROR:-http://deb.debian.org/debian}"
export DEBIAN_FRONTEND=noninteractive

log() { echo "=== $* ==="; }
cleanup_mounts() {
  for m in dev/pts dev proc sys; do
    mountpoint -q "$CHROOT/$m" 2>/dev/null && sudo umount -l "$CHROOT/$m" || true
  done
}
trap cleanup_mounts EXIT

log "Host tools"
sudo apt-get update -qq
sudo apt-get install -y -qq debootstrap squashfs-tools xorriso grub-pc-bin \
  grub-efi-amd64-bin grub-common mtools dosfstools debian-archive-keyring \
  qemu-system-x86 python3 >/dev/null

log "debootstrap Debian trixie amd64"
mkdir -p "$WORK" "$DIST"
sudo rm -rf "$CHROOT" "$ISO_DIR"
# ca-certificates must be in the base: overlay apt sources are https, and
# without CA certs the first chroot apt-get update fails SSL verification
# (CI run 51308941054: no package lists -> wine32:i386 not locatable).
sudo debootstrap --arch=amd64 --include=ca-certificates \
  --components=main,contrib,non-free,non-free-firmware \
  trixie "$CHROOT" "$MIRROR"

log "Chroot mounts + policy"
sudo mount -t proc proc "$CHROOT/proc"
sudo mount -t sysfs sys "$CHROOT/sys"
sudo mount --bind /dev "$CHROOT/dev"
sudo mount -t devpts devpts "$CHROOT/dev/pts"
printf '#!/bin/sh\nexit 101\n' | sudo tee "$CHROOT/usr/sbin/policy-rc.d" >/dev/null
sudo chmod +x "$CHROOT/usr/sbin/policy-rc.d"
echo "lionrock" | sudo tee "$CHROOT/etc/hostname" >/dev/null

# Signed Debian sources incl. non-free-firmware (same as overlay hkos.sources)
sudo mkdir -p "$CHROOT/etc/apt/sources.list.d"
sudo cp "$BUILD/overlay/etc/apt/sources.list.d/hkos.sources" \
  "$CHROOT/etc/apt/sources.list.d/hkos.sources"
sudo rm -f "$CHROOT/etc/apt/sources.list"

if [ -n "${APT_CACHE_DIR:-}" ] && ls "$APT_CACHE_DIR"/*.deb >/dev/null 2>&1; then
  sudo cp "$APT_CACHE_DIR"/*.deb "$CHROOT/var/cache/apt/archives/" || true
fi
log "Install packages from build/packages.txt (apt in chroot)"
sudo chroot "$CHROOT" dpkg --add-architecture i386
sudo chroot "$CHROOT" apt-get update
# shellcheck disable=SC2046
sudo chroot "$CHROOT" apt-get install -y $(grep -vE '^\s*(#|$)' "$BUILD/packages.txt")

if [ -n "${APT_CACHE_DIR:-}" ]; then
  mkdir -p "$APT_CACHE_DIR"
  sudo cp "$CHROOT"/var/cache/apt/archives/*.deb "$APT_CACHE_DIR/" 2>/dev/null || true
  sudo chown -R "$(id -u)" "$APT_CACHE_DIR" || true
fi
log "Locales + timezone"
sudo tee "$CHROOT/etc/locale.gen" >/dev/null <<'EOF'
zh_HK.UTF-8 UTF-8
en_HK.UTF-8 UTF-8
en_US.UTF-8 UTF-8
EOF
sudo chroot "$CHROOT" locale-gen
sudo chroot "$CHROOT" update-locale LANG=zh_HK.UTF-8 LANGUAGE=zh_HK:zh:en
echo "Asia/Hong_Kong" | sudo tee "$CHROOT/etc/timezone" >/dev/null
sudo ln -sf /usr/share/zoneinfo/Asia/Hong_Kong "$CHROOT/etc/localtime"

log "Apply overlay"
sudo cp -a "$BUILD/overlay/." "$CHROOT/"
sudo chmod +x "$CHROOT"/usr/local/bin/hkos-*

log "Live user hkuser (locked password; autologin is Live-session design)"
if ! sudo chroot "$CHROOT" id hkuser >/dev/null 2>&1; then
  sudo chroot "$CHROOT" useradd -m -u 1000 -s /bin/bash \
    -G sudo,audio,video,plugdev,netdev,bluetooth hkuser
fi
sudo mkdir -p "$CHROOT/home/hkuser/Desktop"
sudo cp -a "$CHROOT/etc/skel/Desktop/." "$CHROOT/home/hkuser/Desktop/"
sudo chroot "$CHROOT" chown -R hkuser:hkuser /home/hkuser
sudo chmod +x "$CHROOT/home/hkuser/Desktop"/*.desktop 2>/dev/null || true

log "Enable services (offline)"
for svc in sddm NetworkManager bluetooth cups avahi-daemon apparmor \
           lionrock-ssl-cert; do
  sudo chroot "$CHROOT" systemctl enable "$svc" >/dev/null 2>&1 || \
    echo "warn: could not enable $svc"
done
sudo chroot "$CHROOT" systemctl set-default graphical.target >/dev/null 2>&1 || true

log "Slimming: locales/docs/man/icons (keep zh/en + copyright texts)"
sudo find "$CHROOT/usr/share/locale" -mindepth 1 -maxdepth 1 -type d \
  ! -name 'zh*' ! -name 'en' -exec rm -rf {} + 2>/dev/null || true
sudo find "$CHROOT/usr/share/doc" -type f ! -name 'copyright' -delete 2>/dev/null || true
sudo rm -rf "$CHROOT/usr/share/man" "$CHROOT/usr/share/info" \
  "$CHROOT/usr/share/help" \
  "$CHROOT/usr/share/icons/breeze-dark" "$CHROOT/usr/share/icons/Breeze_Light" \
  "$CHROOT/usr/share/icons/Adwaita" "$CHROOT/usr/share/icons/locolor"

log "Audit neutralisation (must match build/AUDIT.md)"
# Locked passwords: no known privileged password baked in.
sudo chroot "$CHROOT" usermod -L root
sudo chroot "$CHROOT" usermod -L hkuser
sudo grep -q '^root:!' "$CHROOT/etc/shadow"
sudo grep -q '^hkuser:!' "$CHROOT/etc/shadow"
# No SSH host keys, no shared snakeoil key/cert (regenerated per machine).
sudo rm -f "$CHROOT"/etc/ssh/ssh_host_* \
  "$CHROOT/etc/ssl/private/ssl-cert-snakeoil.key" \
  "$CHROOT/etc/ssl/certs/ssl-cert-snakeoil.pem"
# machine-id generated per machine.
sudo truncate -s 0 "$CHROOT/etc/machine-id"
sudo mkdir -p "$CHROOT/var/lib/dbus"
sudo ln -sf /etc/machine-id "$CHROOT/var/lib/dbus/machine-id"
# Logs, caches, apt lists, stored network connections, shell history, backups.
sudo find "$CHROOT/var/log" -type f -delete 2>/dev/null || true
sudo rm -rf "$CHROOT/var/lib/apt/lists"/* "$CHROOT/var/cache/apt/archives"/*.deb \
  "$CHROOT/home/hkuser/.cache" "$CHROOT/root/.cache" \
  "$CHROOT/etc/NetworkManager/system-connections"/* \
  "$CHROOT/root/.bash_history" "$CHROOT/home/hkuser/.bash_history"
sudo rm -f "$CHROOT/etc/passwd-" "$CHROOT/etc/group-" \
  "$CHROOT/etc/shadow-" "$CHROOT/etc/gshadow-" "$CHROOT/usr/sbin/policy-rc.d"
# Fail the build if obvious secret material slipped in.
if sudo grep -RIl --exclude-dir=ssl 'BEGIN .*PRIVATE KEY' \
     "$CHROOT/etc" "$CHROOT/home" "$CHROOT/root" "$CHROOT/usr/local" 2>/dev/null | grep -q .; then
  echo "ERROR: private key material found in image" >&2; exit 1
fi

log "Package list"
sudo chroot "$CHROOT" dpkg-query -W -f='${Package} ${Version}\n' \
  | sort > "$DIST/package-list.txt"
wc -l "$DIST/package-list.txt"

log "Squashfs + ISO (GRUB BIOS/UEFI)"
cleanup_mounts
mkdir -p "$ISO_DIR/live" "$ISO_DIR/boot/grub"
sudo cp "$CHROOT"/boot/vmlinuz-* "$ISO_DIR/live/vmlinuz"
sudo cp "$CHROOT"/boot/initrd.img-* "$ISO_DIR/live/initrd.img"
cp "$BUILD/grub.cfg" "$ISO_DIR/boot/grub/grub.cfg"
sudo mksquashfs "$CHROOT" "$ISO_DIR/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 15 -b 1M -noappend \
  -wildcards -e 'proc/*' -e 'sys/*' -e 'dev/*' -e 'run/*' -e 'tmp/*' \
  -e 'var/cache/apt/archives/*' -e 'home/hkuser/.cache/*'
# Keep kernel/initrd copies for the QEMU direct-kernel check.
cp "$ISO_DIR/live/vmlinuz" "$WORK/vmlinuz"
cp "$ISO_DIR/live/initrd.img" "$WORK/initrd.img"
grub-mkrescue -o "$DIST/$ISO_NAME" "$ISO_DIR" -- -volid LIONROCKOS

log "Size gate (<2GiB for a single GitHub Release asset) + SHA256"
SIZE=$(stat -c%s "$DIST/$ISO_NAME")
echo "$ISO_NAME: $SIZE bytes"
if [ "$SIZE" -ge 2147483648 ]; then
  echo "ERROR: ISO is >= 2GiB, cannot be a single release asset" >&2; exit 1
fi
(cd "$DIST" && sha256sum "$ISO_NAME" | tee SHA256SUMS.txt)
cp "$BUILD/RELEASE-NOTES.md" "$BUILD/AUDIT.md" "$BUILD/LICENCES.md" "$DIST/"
ls -lh "$DIST"
