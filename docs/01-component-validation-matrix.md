# Component Validation Matrix

> Deliverable for spec §11. Every candidate component gets its official source,
> license, maintenance status, hardware compatibility, dependencies, integration
> method, test criteria, and priority recorded here before it is adopted.

**Spec:** v0.1 · **Matrix status:** draft (initial values) · **Last updated:** 2026-12-13

## How to read this

| Symbol | Meaning |
|--------|---------|
| **Pri** | `P0` = required for the Phase 2 bootable prototype · `P1` = required for gaming/AI/desktop phases · `P2` = evaluation / optional |
| **Conf** | Confidence in the license/source data: `H` high · `M` medium · `L` low → must be confirmed |
| **Status** | `verify` (needs §11 checks) · `ok` (validated) · `eval` (evaluation candidate) · `orig` (original project code) |

**Rule:** nothing is marked `ok` until all eight §11 checks pass (repo, license,
maintenance, hardware compat, dependencies, integration method, test criteria,
priority). This file starts at `verify` by design.

> Licenses below are the upstream project's *primary* SPDX identifier. Real
> projects ship mixed licenses; the authoritative source is the repo's
> `LICENSE`/`COPYING`/`REUSE.toml` + SPDX scan, not this table. Distributing a
> derived OS image makes **license compliance a release blocker**, not a note.

---

## Layer 2 — Linux kernel & drivers

| ID | Component | Upstream | License (SPDX) | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|----------|----------------|------|-------|-------------|---------------|-----|--------|
| K-01 | Linux kernel | kernel.org | GPL-2.0-only | H | active | Debian kernel pkg, then source build | Boots ref HW; required drivers present; suspend/resume | P0 | verify |
| K-02 | linux-firmware | git.kernel.org/.../linux-firmware | **mixed** (GPL + redistrib. proprietary) | H | active | Package | Wi-Fi/GPU firmware loads, no missing-blob errors | P0 | verify |
| K-03 | Intel i915/xe DRM | in-kernel | GPL-2.0-only | H | active | Kernel config/module | UHD 620 modeset + GL/Vulkan under Mesa | P0 | verify |
| K-04 | amdgpu DRM | in-kernel | GPL-2.0 / MIT | H | active | Kernel config/module | dGPU test box: display + Vulkan | P1 | eval |
| K-05 | NVIDIA driver | nvidia.com / RPM | **proprietary** | H | active | nvidia .run / DKMS (opt-in) | dGPU test box; check license/distribution | P2 | eval |
| K-06 | PipeWire | gitlab.freedesktop.org/pipewire | MIT | H | active | Package + user session | Audio playback/record; low-latency path | P0 | verify |
| K-07 | ALSA | alsa-project.org | LGPL-2.1-or-later | H | active | Package | Device enumeration; hw mixing | P0 | verify |
| K-08 | Networking stack (NM or networkd) | NetworkManager / systemd | LGPL-2.1-or-later | H | active | system service | DHCP, Wi-Fi (wpa_supplicant), DNS | P0 | verify |
| K-09 | BlueZ | bluez.org | LGPL-2.1-or-later | H | active | system service | Pair/use a BT peripheral | P1 | verify |
| K-10 | CPU microcode | intel-microcode / amd64-microcode | **proprietary redistrib.** | H | active | Early boot update | Microcode revision applied at boot | P1 | verify |
| K-11 | zram / zswap | in-kernel | GPL-2.0-only | H | active | Kernel config | Memory-pressure test on low-RAM box | P1 | verify |

## Layer 3 — Core system & security

| ID | Component | Upstream | License (SPDX) | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|----------|----------------|------|-------|-------------|---------------|-----|--------|
| S-01 | Debian minimal base | debian.org | DFSG-free (mixed) | H | active | `debootstrap` / live-build | Minimal rootfs boots; no stray services | P0 | verify |
| S-02 | systemd | github.com/systemd/systemd | LGPL-2.1-or-later | H | active | Base init | Boot, unit management, journald | P0 | verify |
| S-03 | AppArmor | gitlab.com/apparmor/apparmor | GPL-2.0-only | H | active | Kernel + profiles | Confined app cannot read outside profile | P1 | verify |
| S-04 | nftables | netfilter.org | GPL-2.0-only | H | active | Base + default ruleset | Default-deny inbound; allow established | P0 | verify |
| S-05 | Flatpak | github.com/flatpak/flatpak | LGPL-2.1-or-later | H | active | Base + remote | Install/run a sandboxed app | P1 | verify |
| S-06 | APT / secure updates | debian.org (apt) | GPL-2.0-or-later | H | active | Base | Signed repo update; no downgrade attack | P0 | verify |
| S-07 | util-linux / e2fsprogs | kernel.org / e2fsprogs | GPL-2.0 / GPL-2.0-or-later | H | active | Base | Partition/mkfs/fsck flow | P0 | verify |
| S-08 | iproute2 | kernel.org | GPL-2.0-only | H | active | Base | `ip` link/route config | P0 | verify |
| S-09 | wpa_supplicant | w1.fi | BSD-3-Clause | H | active | Net service | WPA2/WPA3 association | P0 | verify |
| S-10 | polkit / sudo | freedesktop / sudo.ws | LGPL-2.1 / ISC | H | active | Base | Privilege prompts; least privilege | P0 | verify |
| S-11 | Snapper / Timeshift | github.com/openSUSE/snapper | GPL-2.0-or-later | H | active | Recovery layer | Snapshot + rollback of a broken update | P2 | eval |
| S-12 | earlyoom / systemd-oomd | github.com/rfjakob/earlyoom | GPL-2.0 / LGPL-2.1 | H | active | Base service | Under OOM pressure, no hard lockup | P1 | eval |

## Layer 4 — Graphics & desktop

| ID | Component | Upstream | License (SPDX) | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|----------|----------------|------|-------|-------------|---------------|-----|--------|
| D-01 | Mesa | gitlab.freedesktop.org/mesa/mesa | MIT | H | active | Package | GL + Vulkan on UHD 620 (ANV) | P0 | verify |
| D-02 | X.Org Server | x.org | MIT | H | maintained (legacy) | Session (initial) | X11 session starts; DRI works | P0 | verify |
| D-03 | XFCE | xfce.org | GPL-2.0+ / LGPL-2.1+ / BSD-2 | H | active | Desktop prototype | Full desktop usable; panel/settings | P0 | verify |
| D-04 | Wayland + compositor | wayland.freedesktop.org | MIT | H | active | Session (evaluation) | Evaluate vs X11 for gaming overlay | P2 | eval |
| D-05 | GTK (3/4) | gitlab.gnome.org/GNOME/gtk | LGPL-2.1-or-later | H | active | Shell toolkit | Custom shell widgets render | P0 | verify |
| D-06 | Qt (alt shell toolkit) | qt.io | LGPL-3.0 / GPL | M | active | Evaluation | Compare dev velocity vs GTK | P2 | eval |
| D-07 | Fonts (Noto/DejaVu) | fonts.google / dejavu | OFL-1.1 / Bitstream-Vera | H | active | Package | UI text, CJK coverage | P0 | verify |
| D-08 | xfwm4 / compositing | xfce.org | GPL-2.0-or-later | H | active | Desktop | Tearing test; compositor toggle | P0 | verify |
| D-09 | Display manager (LightDM) | freedesktop LightDM | GPL-3.0-or-later | H | active | Base | Graphical login → session | P0 | verify |
| D-10 | **Custom desktop shell** | **this project** | **TBD (orig)** | — | orig | Original code | Windows-like Start/taskbar/explorer/settings/taskmgr | P1 | orig |

## Layer 5 — Application compatibility

| ID | Component | Upstream | License (SPDX) | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|----------|----------------|------|-------|-------------|---------------|-----|--------|
| A-01 | Wine | gitlab.winehq.org/wine/wine | LGPL-2.1-or-later | H | active | Package / per-app prefix | Defined Windows apps run; regression list | P1 | verify |
| A-02 | Proton | github.com/ValveSoftware/Proton | **mixed** (LGPL-2.1 + MIT + BSD + Valve) | M | active | Steam runtime / standalone | Steam titles per tested list | P1 | verify |
| A-03 | DXVK | github.com/doitsujin/dxvk | Zlib | H | active | Wine/Proton DLL override | D3D9/10/11 → Vulkan correctness | P1 | verify |
| A-04 | VKD3D-Proton | github.com/HansKristian-Work/vkd3d-proton | LGPL-2.1-or-later | H | active | Proton | D3D12 title boots + renders | P1 | verify |
| A-05 | Vulkan Loader | github.com/KhronosGroup/Vulkan-Loader | Apache-2.0 | H | active | Runtime dep | `vulkaninfo` shows ICDs | P0 | verify |
| A-06 | Mesa Vulkan ICDs (ANV/RADV) | Mesa | MIT | H | active | Mesa package | Correct device enumeration | P0 | verify |
| A-07 | Firefox | mozilla.org | MPL-2.0 | H | active | Package / Flatpak | Browsing + video + updates | P0 | verify |
| A-08 | Chromium | chromium.org | BSD-3-Clause (+others) | M | active | Evaluation | Compare GPU/VA-API behavior | P2 | eval |
| A-09 | Steam (client) | Valve | **proprietary** | H | active | Optional install | Store/launch flow; license review | P2 | eval |

## Layer 6 — Custom performance management (original)

| ID | Component | Upstream / basis | License | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|------------------|---------|------|-------|-------------|---------------|-----|--------|
| P-01 | Hardware detection service | orig (uses hwloc / lshw) | BSD-3 / GPL-2.0 + orig TBD | H | orig | systemd service + API | Correct CPU/GPU/RAM/topo report | P1 | orig |
| P-02 | Monitoring agent | orig (lm-sensors, psutil) | LGPL-2.1+/GPL-2 + orig | H | orig | Daemon + DBus | CPU/GPU/RAM/temp/power telemetry | P1 | orig |
| P-03 | Performance profile manager | orig | TBD | — | orig | Daemon + GUI | Profiles apply/revert deterministically | P1 | orig |
| P-04 | Tuning safety guard | orig | TBD | — | orig | Wraps all tuning | Unsafe setting refused; auto-rollback | P1 | orig |
| P-05 | Benchmark harness | orig | TBD | — | orig | CLI | Produces §6 metrics reproducibly | P1 | orig |

## Layer 7 — Gaming optimization

| ID | Component | Upstream | License (SPDX) | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|----------|----------------|------|-------|-------------|---------------|-----|--------|
| G-01 | GameMode | github.com/FeralInteractive/gamemode | BSD-3-Clause | H | active | Package + hooks | Profile engages per game; CPU gov/perf | P1 | verify |
| G-02 | Gamescope | github.com/ValveSoftware/gamescope | BSD-2-Clause **?** | M | active | Optional wrapper | Nested session; scaling/VRR behavior | P2 | eval |
| G-03 | MangoHud | github.com/flightlessmango/MangoHud | MIT | H | active | Vulkan layer | FPS/frame-time overlay correct | P1 | verify |
| G-04 | vkBasalt | github.com/DadSchoorse/vkBasalt | Zlib | H | active | Eval | Post-process layer loads | P2 | eval |
| G-05 | Gamescope/VRR + FSR tooling | — | varies | M | active | Eval | Frame pacing measurements | P2 | eval |

## Layer 8 — AI inference optimization

| ID | Component | Upstream | License (SPDX) | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|----------|----------------|------|-------|-------------|---------------|-----|--------|
| AI-01 | llama.cpp | github.com/ggml-org/llama.cpp | MIT | H | very active | Package / build | Tokens/s + TTFT measured vs baseline | P1 | verify |
| AI-02 | GGUF tooling | (llama.cpp) | MIT | H | very active | CLI | Quantize/load GGUF models | P1 | verify |
| AI-03 | Vulkan compute backend | (llama.cpp) | MIT | H | active | Build flag | GPU path vs CPU path benchmarked | P1 | verify |
| AI-04 | OpenVINO | github.com/openvinotoolkit/openvino | Apache-2.0 | H | active | Eval | Compare tokens/s on Intel iGPU | P2 | eval |
| AI-05 | oneAPI DPC++ / SYCL | github.com/intel/llvm | Apache-2.0 WITH LLVM-exception | M | active | Eval | SYCL backend build + benchmark | P2 | eval |
| AI-06 | CUDA backend | NVIDIA | **proprietary** | H | active | Eval (dGPU box) | tokens/s on CUDA; distribution terms | P2 | eval |
| AI-07 | ROCm / HIP backend | github.com/ROCm | MIT (mostly) | M | active | Eval (AMD dGPU) | tokens/s on ROCm | P2 | eval |
| AI-08 | **Custom AI perf manager** | **this project** | TBD | — | orig | Original daemon + UI | Selects backend by measured perf, not assumption | P1 | orig |

## Build, ISO & deployment

| ID | Component | Upstream | License (SPDX) | Conf | Maint | Integration | Test criteria | Pri | Status |
|----|-----------|----------|----------------|------|-------|-------------|---------------|-----|--------|
| B-01 | Debian live-build | salsa.debian.org/live-team/live-build | GPL-3.0-or-later | H | active | Build pipeline | Reproducible ISO from config | P0 | verify |
| B-02 | GRUB | git.savannah.gnu.org/grub.git | GPL-3.0-or-later | H | active | Bootloader | BIOS + UEFI boot on ref HW | P0 | verify |
| B-03 | xorriso | GNU | GPL-3.0-or-later | H | active | ISO assembly | Valid hybrid ISO | P0 | verify |
| B-04 | squashfs-tools | kernel.org | GPL-2.0-or-later | H | active | Live rootfs | Squashfs mounts, read-only live boot | P0 | verify |
| B-05 | Calamares installer | github.com/calamares/calamares | GPL-3.0-or-later | H | active | Installer | GUI install → bootable disk | P1 | eval |
| B-06 | Secure Boot tooling (sbsigntool/shim) | GNU / rhboot | GPL-3.0 / BSD | M | active | Eval | Secure Boot chain investigation (§7) | P2 | eval |

---

## Licensing review (release blocker)

- **Permissive core (MIT/BSD/Apache/Zlib):** Mesa, DXVK, GameMode, Gamescope, MangoHud, llama.cpp, Vulkan Loader, OpenVINO, oneAPI. Easy to redistribute with notices.
- **Copyleft (GPL/LGPL):** kernel, systemd, AppArmor, nftables, GRUB, Wine, VKD3D-Proton, live-build, Calamares. OK to ship **as separate packages**; must provide source + notices. Modifying GPL code in-tree triggers source-availability duties.
- **Mixed / special:** Proton (multiple licenses per sub-component), Debian base (DFSG mix).
- **Proprietary / redistributable-only:** linux-firmware (blobs), intel/amd microcode, NVIDIA driver, CUDA, Steam. Redistribution restrictions apply — **gather each license text and redistribution grant explicitly.** Some may need to be fetched post-install rather than baked into the ISO.
- Produce a `THIRD_PARTY_LICENSES` bundle + SPDX SBOM (`syft`/`reuse`) as a build artifact in Phase 7.

## §11 verification workflow (per component)

```bash
# 1. Official source (canonical URL, not a mirror)
# 2. License — inspect the actual license files, don't trust badges
curl -sL <repo>/raw/HEAD/LICENSE | head
#   or: reuse lint  /  syft dir:.  /  licensecheck -r .
# 3. Maintenance — last release/commit age, open critical issues
#   e.g. GitHub API: commits?per_page=1, releases/latest
# 4. Hardware compat — does it support ref HW (Intel UHD 620 / i5-8350U)?
# 5. Dependencies — packages + versions pulled in
# 6. Integration method — apt / Flatpak / source / kernel module / our code
# 7. Test criteria — the pass/fail command or benchmark
# 8. Priority — P0/P1/P2 tied to phases
```

## Open questions to resolve before Phase 2

1. **Display server:** ship X11-first (XFCE) or commit to Wayland for the custom shell? Gaming overlay integration differs.
2. **Proton delivery:** Steam runtime, Flatpak, or vendored? Affects licensing and updates.
3. **AI GPU backends:** which are in-scope for v1 given reference HW is Intel iGPU only?
4. **Custom shell toolkit:** GTK vs Qt vs (web/Electron-like)? Affects footprint — and "lightweight" is a core objective.
5. **Kernel strategy:** Debian's kernel vs a pinned upstream LTS + minimal config. Measure idle RAM/latency difference.
6. **Image strategy:** bake everything (large, offline, license-heavy) vs slim base + post-install fetch (smaller image, needs network).
7. **License** for original code (GPL-compatible? permissive?) — needed before Phase 3. *(Project name decided: **Quyndal**.)*

## Priority summary

| Pri | Count focus | Gate |
|-----|-------------|------|
| P0 | kernel, firmware, Mesa, X.Org, XFCE, GTK, systemd, base, nftables, live-build, GRUB | **Phase 2 boots** |
| P1 | Wine/Proton/DXVK/VKD3D, GameMode/MangoHud, llama.cpp, custom managers | Phases 4–6 |
| P2 | Wayland, Gamescope, OpenVINO/SYCL/CUDA/ROCm, NVIDIA, Calamares, Secure Boot | evaluation |
