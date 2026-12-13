# Quyndal Build Plan — Phase 2: Bootable Prototype

**Status:** Draft · **Depends on:** spec v0.1 (§8 Phase 2), component matrix (P0 rows)
**Goal:** A minimal, reproducible Debian live ISO that boots to a usable XFCE desktop
on the reference hardware, with working graphics, audio, networking, and a captured
performance baseline.

---

## 0. Phase 2 definition & acceptance criteria

Phase 2 is done when an ISO boots on the reference hardware (Intel i5-8350U / UHD 620)
and satisfies all of the following:

- [ ] Boots to a graphical LightDM → XFCE session (BIOS and UEFI).
- [ ] Intel UHD 620 modesetting works; `glxinfo` shows a Mesa renderer; `vulkaninfo` lists ANV.
- [ ] Audio plays/records via PipeWire (ALSA device enumerated).
- [ ] Wired + Wi-Fi (WPA2/WPA3) + DNS work via NetworkManager.
- [ ] Default-deny inbound firewall active (nftables).
- [ ] Browser launches and plays video.
- [ ] Baseline numbers recorded: idle RAM, idle CPU, boot time, background service count.
- [ ] ISO rebuilds from a clean checkout of the build config (reproducible).

No performance or compatibility promises are made in Phase 2 — this phase establishes
the **working baseline** that later phases measure against (spec §6, §10).

## 1. Locked decisions (resolves matrix open questions 1, 5, 6)

| Decision | Choice | Rationale |
|---|---|---|
| Display stack | **X11-first (XFCE)** | Best overlay/Wine/Proton compatibility; lowest integration risk on UHD 620. Wayland deferred. |
| Image strategy | **Slim base + post-install fetch** | Smaller ISO, faster iteration; keeps within disk budget. |
| Kernel | **Debian kernel first** | Get a bootable baseline; compare against a pinned upstream LTS later. |
| Debian release | **trixie (13), amd64** | Current stable; 6.12 LTS kernel fully supports the reference CPU/GPU. |
| Firmware | main + non-free-firmware | iwlwifi/GPU firmware required; license reviewed (see matrix K-02). |

Still open (not blocking Phase 2): license for original code (Q7), Proton delivery (Q2),
AI backend scope (Q3), shell toolkit (Q4).

## 2. Host prerequisites & disk budget (read first)

The build host is the reference machine, currently at **~4.0 GB free on `/`** (99% full).
A full live-build with XFCE needs **roughly 10–18 GB** of working space.

**Therefore Phase 2 cannot start until ~15 GB is freed or the workdir is relocated.**

Options (pick one):

1. Free space on the build volume to ≥ 20 GB, **or**
2. Put the entire build directory on external storage, e.g. `/mnt/ext/quyndal-build`, and run everything there.

Host packages (build tooling only):

```bash
sudo apt update
sudo apt install live-build xorriso squashfs-tools qemu-system-x86 qemu-utils \
                 debootstrap git rsync
```

## 3. Baseline target

- Base: Debian `trixie`, `amd64`, `iso-hybrid` image, live system (no installer in Phase 2).
- Desktop: LightDM + XFCE (`xfwm4`, `xfdesktop4`, `xfce4-panel`, `thunar`, `xfce4-terminal`).
- Graphics: Mesa (DRI + `mesa-vulkan-drivers`/ANV), X.Org server with modesetting.
- Bootloader: GRUB (BIOS + UEFI), Secure Boot **disabled** for the prototype.

## 4. ISO composition

### 4a. Baked into the image (`config/package-lists/base.list.chroot`)

```text
# Kernel, firmware, microcode
linux-image-amd64
linux-headers-amd64
firmware-linux
firmware-iwlwifi
firmware-misc-nonfree
intel-microcode

# Init / core system
systemd
systemd-sysv
dbus
util-linux
e2fsprogs
iproute2
ca-certificates
curl
wget

# Networking
network-manager
wpasupplicant

# Audio
pipewire
pipewire-pulse
wireplumber
alsa-utils

# Graphics + X11
xserver-xorg
xserver-xorg-video-intel
mesa-utils
libgl1-mesa-dri
mesa-vulkan-drivers
vulkan-tools

# Desktop
lightdm
lightdm-gtk-greeter
xfce4
xfwm4
xfdesktop4
xfce4-panel
thunar
xfce4-terminal
fonts-noto-core
fonts-dejavu-core

# Security
nftables
polkitd
sudo
```

### 4b. Fetched on first run (`config/includes.chroot/usr/local/sbin/quyndal-firstboot`)

Kept out of the ISO to keep it slim; pulled at first boot / first run on demand:

- `firefox-esr` (browser), Flatpak + Flathub setup.
- **Phase 4+ (deferred):** Wine, Proton, DXVK, VKD3D-Proton, GameMode, MangoHud, llama.cpp.

The first-boot script must be idempotent and fail safe (no network → skip, log, continue).

## 5. Build pipeline (live-build layout)

```text
quyndal-build/
├── auto/config                 # single source of lb config flags
└── config/
    ├── package-lists/
    │   ├── base.list.chroot
    │   └── browser.list.chroot.postinstall   # fetched, not baked
    ├── includes.chroot/
    │   ├── etc/nftables.conf                 # default-deny inbound
    │   └── usr/local/sbin/quyndal-firstboot
    └── hooks/
        └── live/0100-enable-services.hook.chroot
```

`auto/config` (pinned; see §6 for snapshotting):

```bash
lb config noauto \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --debian-installer none \
  --archive-areas "main contrib non-free-firmware" \
  --bootappend-live "boot=live components quiet" \
  --firmware-chroot false \
  --bootloader grub-efi \
  "${@}"
```

Build and clean:

```bash
cd quyndal-build
sudo lb clean --purge
lb config
sudo lb build            # produces live-image-amd64.hybrid.iso
```

Smoke test in QEMU before touching hardware:

```bash
qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 \
  -drive file=live-image-amd64.hybrid.iso,format=raw,media=cdrom -boot d
```

Write to USB (hardware test):

```bash
sudo dd if=live-image-amd64.hybrid.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

## 6. Reproducibility & pinning

- Pin the Debian archive to a snapshot for repeatable builds, e.g.:
  `--mirror-bootstrap https://snapshot.debian.org/archive/debian/20261201T000000Z/`
  and the same for `--mirror-chroot` / `--mirror-binary`.
- Export `SOURCE_DATE_EPOCH` before build; record it in the build notes.
- Commit `auto/` + `config/` (not the generated tree). Every ISO records the git
  revision + snapshot date it was built from.
- Note: live-build ISOs are *approximately* reproducible; document known variance
  (timestamps in squashfs, package ordering) rather than claiming byte-identity.

## 7. Validation plan (maps to matrix P0 + spec §6)

| Area | Check | Matrix IDs | Result |
|---|---|---|---|
| Kernel/drivers | Boots ref HW; i915 modeset; suspend/resume | K-01, K-03 | ☐ |
| Firmware | Wi-Fi + GPU firmware loads (`dmesg`) | K-02 | ☐ |
| Audio | Play/record; low-latency path | K-06, K-07 | ☐ |
| Networking | DHCP, Wi-Fi WPA2/3, DNS | K-08, S-09 | ☐ |
| Base | Minimal rootfs; no stray services | S-01, S-02 | ☐ |
| Firewall | Default-deny inbound; established allowed | S-04 | ☐ |
| Updates | Signed repo update; no downgrade | S-06 | ☐ |
| Storage/priv | mkfs/fsck; polkit/sudo least privilege | S-07, S-10 | ☐ |
| Graphics | `glxinfo` renderer; `vulkaninfo` ANV | D-01, A-05, A-06 | ☐ |
| X11/Desktop | Session starts; DRI; tearing check | D-02, D-03, D-05, D-08 | ☐ |
| Login/fonts | LightDM login; Noto/DejaVu render | D-09, D-07 | ☐ |
| Browser | Launch + video playback + update | A-07 | ☐ |
| ISO build | Reproducible ISO from clean config | B-01..B-04 | ☐ |
| **Baseline** | idle RAM, idle CPU, boot time, service count | spec §6 | ☐ |

Record every number; the baseline is the yardstick for Phases 5–8.

## 8. Risks & mitigations

| Risk | Mitigation |
|---|---|
| Disk full (4 GB free) | Free ≥15 GB or build on external volume (§2). Default path. |
| non-free firmware licensing | Redistribute only what live-build/non-free-firmware permits; document per package. |
| Secure Boot signing | Prototype ships unsigned; Boot disabled. shim signing deferred to Phase 7. |
| Intel GPU driver pick | Use kernel modesetting; avoid deprecated `xserver-xorg-video-intel` DDX if it regresses — have fallback to `modesetting`. |
| live-build churn | Pin snapshot + commit config; keep `lb clean --purge` in loop. |
| Wi-Fi firmware missing | `firmware-iwlwifi` is baked; verify in QEMU lacks Wi-Fi, so confirm on real HW. |

## 9. Deliverables / definition of done

1. `quyndal-build/` config committed (auto/ + config/).
2. `live-image-amd64.hybrid.iso` that boots to XFCE on the reference HW.
3. Completed validation table (§7) with recorded baseline numbers.
4. Short build notes: Debian release, snapshot date, `SOURCE_DATE_EPOCH`, known issues.

## 10. Next steps after Phase 2

- Phase 3: begin the Windows-like custom shell (toolkit decision Q4).
- Feed the §7 baseline into the benchmark harness (matrix P-05) for Phases 5–8.
- Revisit open decisions Q2 (Proton delivery) and Q3 (AI backend scope) before Phase 4/6.
