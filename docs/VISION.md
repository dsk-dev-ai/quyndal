# Quyndal OS — Vision, Technology, and Performance Goals

> Status: Canonical project vision (maintainer-authored) · Saved 2026-12-13
> Companion documents: `00-spec-v0.1.md` (requirements), `01-component-validation-matrix.md`, `02-build-plan.md`.

We are building **Quyndal — a lightweight, performance-focused operating system
designed to get the maximum practical performance from existing hardware.**

The goal isn't just to make another Linux distribution with a different theme. We
want to build a custom OS experience focused on three demanding workloads:

- **Gaming:** higher FPS where possible, better 1% lows, lower input latency, reduced stuttering.
- **Local AI / LLM inference:** maximum practical CPU and GPU utilization, optimized
  memory handling, and faster token generation.
- **Graphics and everyday computing:** lightweight desktop, responsive UI, efficient
  graphics rendering, low background resource usage.

Our central idea:

> Windows is a general-purpose operating system with a huge compatibility ecosystem.
> Quyndal will be a performance-oriented OS that prioritizes gaming, AI inference,
> graphics, and efficient hardware utilization.

But we must build and benchmark it honestly. We can aim to outperform Windows in
selected workloads on identical hardware, not promise that it will beat Windows in
every game or every LLM before testing.

## 1. What Quyndal will actually be

Quyndal will have several layers.

| Layer | What we build |
|---|---|
| Kernel | Linux kernel, tuned and configured for our target hardware and workloads |
| Hardware support | Existing Linux drivers, firmware, graphics stack, and custom optimizations |
| System base | Slim Debian base, carefully selected packages and services |
| Desktop | Custom Quyndal experience using XFCE initially, then custom components |
| Gaming | Proton, Wine, DXVK, VKD3D-Proton, GameMode, Gamescope and custom tuning |
| AI | llama.cpp, optimized CPU/GPU backends, quantized models and inference management |
| Performance engine | CPU scheduling profiles, memory tuning, power profiles, game and AI modes |
| Security | AppArmor, firewall, user permissions, sandboxing, verified updates |
| Compatibility | Linux applications, Windows applications and games through compatibility layers |
| Installer | Bootable ISO, installation workflow, system setup and recovery tools |

**The first version should be a reliable bootable system.** We then progressively
replace and optimize components instead of attempting to write an entire operating
system from zero.

## 2. What level of performance can we reach?

We separate three things: OS overhead, hardware compute capability, and workload
compatibility.

| Area | What Quyndal can realistically target |
|---|---|
| Boot and desktop responsiveness | Lower background load, less unnecessary software, fast response |
| RAM usage | Lower idle usage than a full Windows setup is a reasonable target |
| Gaming FPS | Better in some CPU-limited games or optimized configurations; not guaranteed in every game |
| 1% lows and stutter | Potential improvements through scheduling, reduced background load and frame pacing |
| GPU rendering | Efficient Mesa drivers and graphics configuration; no magic increase in GPU hardware capability |
| Local LLM | Lower overhead and improved inference backend selection, CPU threading, memory management and GPU offload |
| AI speed | Potentially faster in particular models and configurations; GPU compute and memory bandwidth remain physical limits |
| Security | A controlled, minimal system with strict permissions and sandboxing |
| Compatibility | Strong Linux application support; Windows compatibility varies by application and game |

### Reference / baseline test hardware

- Intel Core i5-8350U — 4 cores / 8 threads
- 16 GB RAM
- Intel UHD Graphics 620 (integrated GPU)
- SK hynix BC511 SSD
- Ubuntu/Linux environment

This is a real low-end test platform. We can benchmark Quyndal against Windows on the
same hardware using:

- FPS and average frame time
- 1% lows
- stutter frequency
- CPU/GPU utilization
- RAM usage and memory pressure
- power consumption and temperatures
- LLM tokens per second
- model loading time
- prompt processing speed
- inference latency

**The real achievement would be measurable gains on the same hardware, not simply
lower idle RAM usage.**

## 3. How we use ReactOS in Quyndal

**ReactOS** is a separate open-source OS project that recreates the Windows NT
architecture and APIs, aiming to run Windows applications and drivers. It is much
closer to Windows internally than Linux is: it implements Windows-like system
interfaces, shell components, and driver infrastructure. Its documentation describes
it as Alpha quality, and it is not yet a dependable foundation for modern gaming,
advanced graphics, or a complete Windows replacement.

### Our strategy: ReactOS as a research project, not our primary kernel

Use ReactOS to study:

- Windows NT architecture
- Win32 API behavior
- Windows process and thread management
- Windows shell and Explorer design
- COM interfaces
- Windows driver architecture
- Windows application compatibility
- Windows system services and APIs

Then implement selected ideas or equivalent features in Quyndal.

We will **not** attempt to combine ReactOS's NT kernel directly with the Linux kernel
— that is a massive, incompatible architecture problem. ReactOS becomes a parallel
research environment whose lessons we reuse. ReactOS code is GPL-2.0; any direct
reuse of its source must follow that license.

## 4. How we build Quyndal using C and C++

If we want serious OS engineering and hardware-level performance, C and C++ are
valuable — but we choose the language by responsibility, not dogma.

| Component | Language | Why |
|---|---|---|
| Linux kernel modifications | C, with existing kernel-supported Rust where appropriate | Kernel internals and existing driver ecosystem |
| Custom hardware tools | C / C++ | Low overhead, direct OS interfaces |
| Performance engine | C++ | Native system APIs, profiling, resource management |
| Gaming optimization daemon | C++ | Low-latency monitoring and control |
| AI inference integration | C++ | llama.cpp and native inference libraries |
| GPU compute experiments | C++ with Vulkan, SYCL, OpenCL where supported | Native compute and graphics access |
| Desktop shell and system UI | C++ / Qt or other native toolkit | Native performance, reusable system components |
| Installer and setup | Shell, Python and C++ as needed | Practical system administration and UI |
| GUI utilities | C++ or other appropriate languages | Native tools without forcing every UI component into kernel code |

### The most important rule

**C and C++ do not automatically make an OS faster.** Real advantages come from:

- Efficient algorithms
- Avoiding unnecessary memory allocations
- Avoiding extra processes and background work
- Minimizing copies between CPU and GPU
- Better scheduling and workload coordination
- Using hardware-accelerated libraries
- Reducing synchronization overhead
- Carefully tuning code and measuring the result

We write custom C/C++ components only where they provide real benefits. Rewriting
working Linux utilities just to claim Quyndal is written in C++ would waste time and
introduce bugs.

## 5. How we handle drivers and complete hardware utilization

We need to support: CPU/thread scheduling, integrated and dedicated GPUs, RAM and
memory management, SSD/storage controllers, Wi-Fi and Ethernet, audio, USB and
external devices, display output, power/thermal controls, and input devices including
game controllers.

### How we develop drivers

1. Use the existing Linux kernel drivers and firmware support.
2. Identify where the existing stack has performance or compatibility limitations.
3. Benchmark those limitations.
4. Optimize configuration or userspace behavior when possible.
5. If necessary, develop custom kernel modules or driver patches.
6. Validate correctness, stability, power consumption, and security.
7. Submit upstream patches where appropriate, so we benefit from the wider ecosystem.

Linux kernel driver development is predominantly C-based, and graphics driver work
spans kernel, userspace, firmware interfaces, and APIs such as Vulkan and OpenGL.

### Hardware-level performance versus software overhead

Using hardware efficiently does not mean forcing every device to run at 100% all the
time. Gaming needs a responsive CPU, efficient GPU rendering and stable frame pacing;
LLM inference needs efficient matrix operations, memory bandwidth, model placement and
token throughput; desktop rendering needs a responsive GPU without waste; idle mode
should reduce power and heat. The Performance Engine should choose the right behavior
for each workload.

## 6. The most important goal: maximum GPU utilization for games and LLMs

We want an OS that intelligently manages the same hardware differently depending on
the workload.

### Gaming Performance Engine

When a game launches, Quyndal could automatically:

- Stop or pause selected nonessential background jobs.
- Switch to a gaming-oriented CPU scheduling and power profile.
- Reduce unnecessary desktop composition overhead where practical.
- Prioritize game responsiveness and frame pacing.
- Apply appropriate GameMode and Gamescope settings.
- Tune CPU affinity or process priority only when testing proves it beneficial.
- Monitor CPU/GPU bottlenecks, temperature, memory pressure and frametimes.
- Provide optimized per-game profiles.
- Avoid aggressive changes that cause thermal throttling or instability.

Goal: **higher FPS + better 1% lows + lower stuttering + lower latency + efficient
power consumption** — not just a higher average FPS.

### Local AI / LLM Performance Engine

When a local model launches, Quyndal could:

- Detect CPU and GPU capabilities.
- Select the best supported inference backend.
- Optimize CPU threads and model execution.
- Configure model quantization and memory usage.
- Choose which layers to offload to the GPU.
- Avoid excessive CPU/GPU memory copying.
- Manage shared memory pressure.
- Prioritize inference when appropriate.
- Provide model-specific performance profiles.
- Benchmark tokens per second and inference latency.

**Hardware limitation to respect:** the Intel UHD 620 (and older iGPUs) are not the
primary target of modern llama.cpp SYCL support; older Intel GPUs may need other
backends (e.g., OpenCL) with limited performance. We must verify the exact hardware
backend rather than assume GPU acceleration is available. Make CPU inference excellent
first, then investigate the best viable GPU acceleration for the specific machine.

Quyndal cannot manufacture more GPU execution units, CPU cores, or memory bandwidth.
But it can make better use of the resources available and reduce overhead.

## 7. How we aim to beat Windows on the same hardware

| Optimization area | Quyndal strategy |
|---|---|
| Background resource use | Minimal services and controlled startup |
| Gaming | Proton, Vulkan, Mesa, GameMode, custom profiles |
| CPU efficiency | Scheduler research, affinity testing, workload tuning |
| Graphics | Native graphics APIs and efficient rendering path |
| Memory | Reduce unnecessary allocations and background pressure |
| AI inference | llama.cpp backends, quantization, CPU/GPU execution tuning |
| Hardware | Existing drivers first, targeted improvements after benchmarking |
| Power | Workload-specific performance and power profiles |
| User experience | Responsive native desktop with minimal effects |

We can potentially outperform Windows in particular scenarios. Linux gaming
performance is highly game- and hardware-dependent, and Proton's translation layers can
add overhead or perform well depending on the workload. A credible first test is a game
that is **CPU-bound** on the reference CPU: if Quyndal reduces background CPU pressure,
improves scheduling and avoids unnecessary desktop overhead, it might improve frame
pacing or 1% lows. But if the iGPU is already saturated, reducing OS overhead will not
create a dramatic FPS increase.

### The real competitive advantage

Quyndal could become a platform where we control OS configuration, desktop behavior,
gaming optimizations, AI runtime integration, resource scheduling, driver/graphics
experiments, performance measurement, and workload-specific system profiles — the
opportunity to develop optimizations a general-purpose OS doesn't prioritize.

### Worked example — corrected: Genshin Impact on i7-4770 + Intel HD 4600

An earlier draft claimed roughly 10–20 FPS on every OS with a "highly optimized
Quyndal" reaching 12–22 FPS. **That estimate is too optimistic and is corrected here.**

Why the original numbers are wrong:

1. **HD 4600 is below Genshin's minimum spec.** HoYoverse lists the PC minimum GPU as
   an NVIDIA GT 1030 or Intel Iris Xe (or equivalent). HD 4600 (Haswell, ~20 EUs) is
   far below Iris Xe (up to ~96 EUs); the game is officially unsupported on it.
2. **The GPU, not the OS, is the bottleneck.** When the iGPU is saturated, cutting OS
   background load cannot add tens of percent of FPS — at best it improves pacing and
   1% lows in CPU-limited moments.
3. **Linux is not automatically at parity.** There is no native Linux build; Genshin
   runs via Wine/Proton, adding translation overhead and ToS/anti-cheat risk. On an old
   iGPU that can be *slower* than Windows, not equal.
4. **16 GB RAM and the SSD are not the constraint** — the iGPU is.

Corrected realistic range (720p, lowest settings, render scale ~0.6–0.8):

| Setup | Realistic result | Notes |
|---|---|---|
| Windows 10/11 | ~8–18 FPS, often <10 in combat, heavy stutter | Below minimum spec; unsupported |
| Standard Linux + Proton | ~6–16 FPS if it launches; frequent dips | Translation overhead; ToS risk |
| Quyndal v1 | Same ballpark as a normal distro | GPU-bound; no material gain expected |
| Quyndal tuned | At best +0–3 FPS and better pacing in CPU-limited scenes | Cannot fix the iGPU limit |

**Conclusion:** OS optimization cannot rescue a GPU that is below spec. A credible
Quyndal gaming benchmark should use a proven **CPU-bound** workload and report **1%
lows and frame-time variance**, not just average FPS. On the reference hardware
(i5-8350U + UHD 620) the iGPU is expected to be the ceiling for demanding 3D titles.

## 8. Our development roadmap

> Note on numbering: this vision's 7-phase roadmap is product-facing. The frozen
> requirements spec (`00-spec-v0.1.md` §8) uses an 8-phase numbering where this
> vision's "Phase 1" is spec "Phase 2". Both describe the same order of work.

- **Phase 1 — Bootable Quyndal prototype.** Debian base, Linux kernel, XFCE, drivers,
  networking, storage, boot and installation.
- **Phase 2 — Custom Quyndal desktop.** Branding, taskbar, system settings, file
  management, terminal, task manager and system control tools.
- **Phase 3 — Gaming foundation.** Proton, Wine, Vulkan, Mesa, GameMode, Gamescope,
  compatibility testing and performance profiles.
- **Phase 4 — AI performance engine.** llama.cpp integration, backend detection, model
  manager, inference profiles and tokens-per-second benchmarks.
- **Phase 5 — Custom C/C++ performance components.** Scheduling experiments, monitoring
  daemon, memory optimization, GPU utilization management and workload-aware control.
- **Phase 6 — Advanced driver and graphics research.** Targeted kernel/driver patches,
  graphics stack tuning, compute backend research and hardware-specific optimization.
- **Phase 7 — Performance validation and release.** Benchmark against Windows and
  standard Linux, document measured gains, validate compatibility, stability, security
  and installation.

## Final strategic recommendation

Build Quyndal in two parallel directions:

- **Quyndal OS:** the reliable, bootable Linux-based operating system.
- **Quyndal Performance Core:** our custom C/C++ optimization and workload-management
  technology.

The Performance Core is potentially our most valuable intellectual property. It could
eventually become a collection of optimization services, tools and system components
rather than being limited to one desktop distribution.

The first milestone is not to promise 2× FPS or 10× AI inference. The first milestone is:

> **Build Quyndal, benchmark it against Windows on the same hardware, identify the
> actual bottlenecks, and progressively engineer measurable improvements.**

Then we can target newer hardware and explore more advanced GPU compute, scheduling and
graphics optimization.
