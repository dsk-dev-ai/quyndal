# Quyndal — Core Vision, Performance Philosophy & Development Direction

> **Status:** Canonical performance doctrine (maintainer-authored) · Saved 2026-12-13
> **Authority:** This document governs *how* Quyndal pursues performance. Where it
> conflicts with planning text, this doctrine wins for strategy; the frozen
> `00-spec-v0.1.md` still governs *what* the product must do until explicitly revised.
> **Companions:** `VISION.md` (product vision), `00-spec-v0.1.md` (requirements),
> `01-component-validation-matrix.md`, `02-build-plan.md`,
> `05-vision-alignment-proposals.md` (how to implement this doctrine).

## 1. The Core Vision

Quyndal is intended to be a modern, ultra-lightweight, high-performance operating
system inspired by the extremely low resource consumption and simplicity of Windows XP,
but designed for today's hardware, software, security requirements, graphics, gaming,
and AI workloads.

The goal is not simply another Linux distribution with a different theme or a few
background services removed. Quyndal should consume as little hardware resources as
practically possible while retaining modern capabilities and compatibility.

**Central philosophy:**

> The operating system should consume the minimum resources necessary to function
> reliably, securely, and support modern hardware, leaving as much CPU processing
> capacity, RAM, memory bandwidth, GPU resources, and system responsiveness as possible
> for the user's actual workloads.

## 2. What We Actually Want to Achieve

When the system boots into its normal desktop, the OS itself should use minimal RAM,
CPU time, background processes, disk activity, and unnecessary services. Resources
saved should remain available for applications, games, development tools, local AI
models, rendering, and other demanding workloads.

Quyndal should:

- Minimize OS background CPU usage and unnecessary wakeups.
- Minimize RAM consumption without sacrificing essential modern capabilities.
- Avoid unnecessary memory allocations, background tasks, and services.
- Reduce system overhead, contention, memory pressure, and unnecessary disk I/O.
- Preserve CPU, RAM, GPU, and memory bandwidth for user applications wherever possible.
- Maintain a responsive desktop even when demanding applications are running.
- Reduce stuttering, frame-time spikes, latency, and instability where OS overhead
  contributes.
- Provide intelligent workload-specific optimization instead of one generic configuration.

## 3. Important Performance Principle

**Do not assume that reducing OS resource consumption automatically increases FPS, AI
token generation speed, or application performance.** Instead, investigate exactly how
saved resources affect each workload.

- CPU-limited game + background CPU consumption → reducing overhead may improve
  performance or frame pacing.
- GPU-limited game → reducing OS CPU/RAM alone may produce little or no FPS increase.
- Memory pressure / swapping → reducing OS memory may improve responsiveness and
  prevent degradation.
- Local AI limited by memory bandwidth, model size, quantization, or GPU compute →
  freeing RAM alone may not significantly raise tokens/second.
- System already comfortably below CPU/RAM limits → further reductions improve
  efficiency without raising application performance.

> Optimize actual bottlenecks, not just impressive resource-usage numbers.

## 4. Maximum Practical Hardware Utilization

- Avoid wasting CPU cycles on unnecessary background activity.
- Keep unnecessary RAM usage low.
- Reduce avoidable memory pressure and swapping.
- Minimize background interference with games and latency-sensitive applications.
- Keep essential drivers, networking, audio, security, and system functionality operational.
- Improve scheduling and workload management where testing demonstrates real benefit.
- Optimize application and hardware resource allocation intelligently.

Do not promise that freed RAM automatically becomes GPU memory, compute power, or
increased FPS. Understand real hardware limits and optimize within them.

## 5. Modern Hardware and Compatibility

Low-resource design must not mean sacrificing modern hardware support. Quyndal should
retain support for:

- Modern CPUs and processor architectures.
- Intel, AMD, and NVIDIA graphics through the appropriate supported driver stacks.
- Integrated and discrete GPUs.
- Modern storage, networking, Wi-Fi, Bluetooth, USB, and audio.
- Modern display technologies and desktop applications.
- Linux-native applications.
- Windows applications and games via compatibility layers such as Wine and Proton,
  where supported.
- Local AI inference using suitable CPU, GPU, and accelerated backends.
- Modern security, updates, and system recovery capabilities.

Do not remove important capabilities merely to reach an unrealistically low RAM figure.

## 6. Workload-Specific Performance Modes

### Quyndal Desktop Mode
- Minimal background services.
- Low idle CPU and RAM usage.
- Responsive desktop, file manager, terminal, and system tools.
- Essential networking, audio, security, and hardware support.

### Quyndal Gaming Mode
- Reduce unnecessary background activity.
- Minimize CPU contention and avoidable latency.
- Improve frame pacing and reduce stuttering where possible.
- Prioritize game responsiveness without destabilizing the system.
- Apply appropriate graphics, scheduling, and compatibility settings based on tested
  hardware and game requirements.

### Quyndal AI Mode
- Optimize local AI runtime and backend selection.
- Avoid unnecessary memory pressure and swapping.
- Select suitable CPU or GPU inference paths based on actual hardware and benchmarks.
- Optimize model quantization, thread configuration, memory use, and workload settings.
- Avoid selecting a GPU backend simply because a GPU exists; use it only when it
  provides a real benefit.

### Quyndal Developer Mode
- Keep the OS lightweight while running IDEs, compilers, containers, terminals, and
  development environments.
- Avoid unnecessary system services competing with development workloads.
- Preserve compatibility with modern development tools.

## 7. RAM and Resource Targets

Treat resource usage as an engineering target, not a marketing claim. Explore whether
Quyndal can achieve:

- A very minimal headless core with extremely low RAM consumption.
- A modern lightweight desktop with a target around **250–400 MB idle RAM**, depending
  on hardware and enabled services.
- Low background CPU activity during idle.
- Minimal unnecessary disk activity and memory pressure.

These are initial targets, not measured results or guaranteed requirements. Clearly
distinguish:

- OS process memory.
- Total system RAM usage.
- Reclaimable filesystem cache.
- Shared GPU memory.
- Actual memory pressure.
- Idle CPU activity.
- Resource consumption after all drivers and essential services have loaded.

Do not manipulate benchmarks or disable essential functionality just to report a lower
number.

## 8. Development and Benchmarking Strategy

Before implementing aggressive optimizations, establish a measurable baseline. Compare
Quyndal against a suitable standard Linux installation on the same hardware and under
equivalent conditions.

Test: idle RAM/CPU, boot time, background processes and wakeups, desktop responsiveness,
application launch performance, game average FPS / 1% lows / frame times / stuttering,
CPU and GPU utilization during gaming, local AI tokens/second and time-to-first-token,
memory pressure and swap activity during inference, stability, thermals, power, and
compatibility.

Evaluate every optimization by:

1. How much OS overhead it removes.
2. Which hardware resource it frees.
3. Whether the target workload can use that resource.
4. Whether actual application performance improves.
5. Whether stability, security, compatibility, or responsiveness regresses.

## 9. Technical Direction

- Continue with a modular, lean Linux-based architecture.
- Use existing Linux kernel drivers, firmware, graphics stacks, and hardware support;
  avoid rewriting drivers unnecessarily.
- Use lightweight system components by default, with optional modules for extra
  functionality.
- Investigate custom performance services, gaming optimization, AI runtime management,
  scheduling improvements, and graphics configuration only where they provide
  measurable benefits.
- Do not rewrite the entire OS in C or C++ merely for language choice. Use appropriate
  technologies; prioritize architecture, efficiency, correctness, maintainability, and
  benchmarking.

## 10. Final Objective

Quyndal should aim to deliver the **lowest practical operating-system overhead, modern
hardware and application compatibility, maximum useful resources available to
workloads, and the best measurable performance and responsiveness achievable on the
same hardware.**

The goal is not to promise magical FPS increases or doubled AI inference speed. The goal
is to eliminate unnecessary OS overhead, make better use of existing hardware, reduce
resource contention, and create an OS that feels exceptionally lightweight while
remaining modern, capable, stable, and secure.

---

## Classification rule (applies to all Quyndal performance work)

Every claim or change must be filed under one of:

- **Realistic improvement** — low risk, expected to help, and measurable with the
  existing benchmark harness.
- **Aggressive research target** — plausible but unproven; gated behind experiments and
  must not ship as a default without evidence.
- **Requires benchmarking** — a hypothesis that must be measured before any claim,
  default, or marketing statement is made.

Nothing moves from "research" or "requires benchmarking" to "default" without recorded,
repeatable measurements on the reference hardware.
