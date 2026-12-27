# Vision Alignment & Implementation Proposals

> **Status:** Proposal (nothing here is implemented yet) · 2026-12-13
> **Inputs reviewed:** `00-spec-v0.1.md` (frozen), `VISION.md`,
> `01-component-validation-matrix.md`, `02-build-plan.md`,
> `04-performance-philosophy.md`.
> **Guardrail:** the frozen spec is **not modified** by this proposal. Changes land in
> the matrix, the build plan, and new docs — never in `00-spec-v0.1.md` without explicit
> authorization.

---

## 0. How to read this

Each proposal is tagged:

- **[REAL]** realistic improvement — low risk, expected to help, measurable now.
- **[RESEARCH]** aggressive research target — plausible but unproven; must not become a
  default without evidence.
- **[BENCH]** requires benchmarking — a hypothesis/claim that must be measured before it
  is stated publicly.

## 1. Where the doctrine is already represented

| Philosophy principle | Already represented in | Strength |
|---|---|---|
| §1 minimal-resource central philosophy | spec §1 Vision, §2 Objective 1; `VISION.md` intro; build plan §4 slim base | Strong |
| §3 optimize real bottlenecks, don't assume | spec §6 "claims based on measurements", §10; `VISION.md` §2/§7 | Strong |
| §4 maximum practical utilization | spec §2 Obj 1/5/6; matrix Layers 6–8 | Medium (no budgets) |
| §5 keep modern HW/security support | spec §2 Obj 3/9, §4; spec §9 non-goals ("disable security…") | Strong |
| §6 workload-specific modes | partially: spec Layer 6; matrix P-03 (profile mgr), G-01 (GameMode), AI-08 | Weak (not architected) |
| §7 resource targets (250–400 MB) | build plan §0/§7 (record baseline); matrix Q4 (footprint) | Weak (no budgets) |
| §8 benchmark-before-optimize | spec §6; matrix P-05 (harness); build plan §7 | Medium |
| §9 lean modular technical direction | spec §3/§4/§10; matrix "reuse upstream" | Strong |
| §10 final objective | spec §10; `VISION.md` | Strong |

**Conclusion:** the *spirit* is already captured; the *engineering mechanism* (budgets,
modes, measurement taxonomy, missing components) is not. The proposals below close that.

## 2. Gaps and divergences

| # | Gap | Why it matters | Where to fix |
|---|---|---|---|
| G1 | No explicit resource **budgets**; only "record baseline" | Without a target, "lightweight" is unfalsifiable | build plan §0/§7; new benchmark gate |
| G2 | Workload **modes** named but not architected | Gaming/AI/Desktop/Dev must map to real targets/cgroups | new arch section; matrix P-06 |
| G3 | Matrix has **no power/thermal** component | On a 15 W laptop CPU, thermals/power dominate perf | add K-12 |
| G4 | Matrix has **no CPU scheduler/governor** component | Scheduling/affinity is a core [RESEARCH] lever | add K-13 |
| G5 | Matrix has **no video-decode (VA-API)** component | Affects browser power/heat and idle budget | add K-14 |
| G6 | Phase 2 stack (XFCE+LightDM+full) likely **exceeds 250–400 MB** | Target may fail; must measure and trim, not assume | build plan §0/§4 |
| G7 | Measurement **taxonomy** (process vs total vs cache vs pressure) absent | Philosophy §7 explicitly demands the distinction | build plan §7; harness P-05 |
| G8 | No **idle/wakeup audit** step | Wakeups drive latency jitter and power, not just idle % | add P-07 |
| G9 | No **cgroup v2 isolation** design | Needed to actually protect games/AI from background contention | add S-13; arch §3.1 |
| G10 | `zram/zswap` (K-11) is P1 though it directly serves the doctrine | Big lever for 16 GB LLM/memory pressure | reclassify for ref HW |
| G11 | No defined **headless core** profile | Philosophy §7 asks to explore it | build plan variant |
| G12 | Original-code **license (Q7) TBD** | Blocks Performance Core (P-01..P-05, P-06/07) | decision needed |
| G13 | `.gitignore` ignores `auto/` globally | Would exclude the live-build config the plan says to commit | fix `.gitignore` |

## 3. Proposed architecture changes

### 3.1 Workload modes as first-class system targets [REAL]

Implement the four modes from philosophy §6 as **systemd targets + cgroup v2 slices**,
driven by the profile manager (P-03) and protected by the safety guard (P-04):

| Mode | systemd target | Slice | Stops/masks | Keeps |
|---|---|---|---|---|
| Desktop (default) | `quyndal-desktop.target` | `quyndal-desktop.slice` | — | full essential stack |
| Gaming | `quyndal-gaming.target` | `quyndal-gaming.slice` | indexers, updaters, non-essential daemons | GPU stack, audio, input |
| AI | `quyndal-ai.target` | `quyndal-ai.slice` | background CPU hogs; tunes zram/OOM | inference runtime, memory |
| Developer | `quyndal-developer.target` | `quyndal-developer.slice` | media/gaming helpers | toolchains, containers |

Use `Conflicts=`/`PartOf=` between mode-specific units; set `cpu.weight` and
`memory.high` on each slice so background work cannot starve the active workload. The
launcher moves the target process into the mode slice via `systemd-run --slice`.

### 3.2 Measurement taxonomy and harness (extends P-05) [REAL]

Report, separately (per philosophy §7):

- **OS process memory** — PSS of OS units (`smem`/`/proc/*/smaps_rollup`).
- **Total RAM** — `/proc/meminfo` total/used/available.
- **Reclaimable cache** — Buffers/Cached (must not be reported as "used").
- **Memory pressure** — PSI `/proc/pressure/{cpu,memory,io}`.
- **Swap activity** — `vmstat` si/so, zram stats.
- **Idle CPU** — over a fixed 60 s window, plus **wakeups/s** (`powertop --time`).
- **Boot** — `systemd-analyze` (cold, 3× median).

Output machine-readable JSON into `benchmarks/` so numbers are diffable over time.

### 3.3 Resource budgets as gates, not marketing [BENCH]

Provisional engineering targets (to be *measured*, then frozen):

- Desktop idle OS-process memory: **250–400 MB** (philosophy §7).
- Idle CPU: low single-digit %, with a documented wakeup/s ceiling.
- Boot: at or below the stock-Debian baseline on the same hardware.
- Headless core: measure and record (no invented number).

The benchmark gate **fails** a build if it regresses a budget *and* the build did not
intentionally trade something documented. Security features are never disabled to hit a
number (philosophy §5, spec §9).

### 3.4 Service minimization, done with justification [REAL]

For each masked/disabled unit, record: what it did, why it is non-essential in a given
mode, and the test proving essential functionality still works (feeds matrix S-01). No
blind "disable everything."

### 3.5 Memory-pressure strategy [REAL for zram, RESEARCH for tuning]

- Enable **zram** (K-11) on the reference hardware; measure swap-in/out and LLM stall
  time with and without it. [REAL]
- Tune **systemd-oomd/earlyoom** (S-12) for AI mode so large models fail gracefully
  instead of hard-locking. [REAL]
- Aggressive pressure heuristics (e.g., proactive reclaim tuning) → [RESEARCH].

### 3.6 Power and thermal (new) [RESEARCH + BENCH]

The i5-8350U is 15 W TDP-limited; thermal/power policy can matter more than idle MB.
Evaluate **power-profiles-daemon** (simple, DE-integrated) vs **TLP** (aggressive) and
pick per mode. Any "faster because cooler" claim must be measured — never asserted.

## 4. Proposed matrix changes (specific rows)

Add:

| ID | Component | Priority | Class |
|---|---|---|---|
| K-12 | Power & thermal management (power-profiles-daemon / TLP) | P2 eval | RESEARCH |
| K-13 | CPU freq/scheduler tuning (`intel_pstate`, `sched_ext` research) | P2 eval | RESEARCH |
| K-14 | Video decode acceleration (VA-API: `libva`, intel-media-driver, `vainfo`) | P1 | REAL |
| S-13 | cgroup v2 resource control (systemd slices) | P1 | REAL |
| P-06 | Workload Mode orchestrator (targets + slices) | P1 orig | REAL |
| P-07 | Idle/wakeup audit tool | P1 orig | REAL |

Reclassify:

- **K-11 zram/zswap:** P1 → **P0** for the reference low-RAM hardware / AI mode.
- **P-05 benchmark harness:** treat as **P0-equivalent for Phase 2**, since the baseline
  is the gate for every later phase.

Keep unchanged: all existing P0 rows, licensing review, §11 workflow.

## 5. Proposed build-plan changes (Phase 2)

1. **Add budget measurement to §0 acceptance** (desktop idle RAM/CPU, wakeups, boot,
   PSI, swap) and record the numbers per §3.2 — not just "baseline recorded." [REAL]
2. **Add packages:** `systemd-zram-generator` (or `zram-tools`), `power-profiles-daemon`,
   `libva2`, `intel-media-va-driver-non-free` (licence-check) + `vainfo`, and confirm
   cgroup v2 is the default. [REAL]
3. **Add a lean-desktop variant** to §3/§4: same base, `xfwm4` compositing off, trimmed
   greeter/services, to test how close to 250–400 MB we actually get. [BENCH]
4. **Add service-minimization hook** (`config/hooks/live/01xx-minimize-services.hook.chroot`)
   with a documented unit list. [REAL]
5. **Add idle/wakeup + PSI capture** to §7 validation table. [REAL]
6. **Add baseline comparison** (stock Debian trixie + XFCE, and Ubuntu) explicitly in
   §7; same kernel/driver/settings. [BENCH]
7. **Fix `.gitignore`** so `quyndal-build/auto/config` and `quyndal-build/config/` are
   committable while generated `binary/`, `cache/`, `chroot/` stay ignored. [REAL]
8. **Add a "headless core" measurement build** (no desktop) to record the minimal
   footprint. [BENCH]

## 6. Classification summary

| Proposal | Class | Target |
|---|---|---|
| Workload modes via systemd targets + slices | REAL | §3.1, P-06, S-13 |
| Measurement taxonomy + JSON harness | REAL | §3.2, P-05 |
| Service minimization with justification | REAL | §3.4, S-01 |
| zram on reference HW / OOM tuning | REAL (zram) / RESEARCH (tuning) | §3.5, K-11, S-12 |
| VA-API video decode | REAL | K-14 |
| Fix `.gitignore` for build config | REAL | `.gitignore` |
| power-profiles-daemon vs TLP | RESEARCH/BENCH | §3.6, K-12 |
| `sched_ext` / custom scheduler | RESEARCH | K-13 |
| Dedicated-core cgroup isolation for games | RESEARCH | §3.1 |
| Kernel latency patches | RESEARCH | spec §3 policy (benchmark-gated) |
| GPU offload for LLM on UHD 620 | RESEARCH (likely no gain) | AI-03/AI-08 |
| "X% more FPS / tokens·s", "250–400 MB achieved", "faster boot" | BENCH | harness P-05 |

## 7. Benchmark protocol (extends spec §6 / philosophy §8)

- Same hardware, same kernel/driver versions, same game/app settings, AC power, fixed
  thermal state (cooldown between runs), 3 runs → median + spread.
- **Idle:** 60 s settle, capture RAM (split per §3.2), CPU, wakeups, PSI.
- **Boot:** cold boot ×3 median, `systemd-analyze`.
- **Gaming:** fixed title + resolution + preset + render scale; MangoHud for avg FPS,
  1% lows, frame-time variance; note CPU/GPU %.
- **AI:** fixed model + quantization + context + threads + backend; tokens/s, TTFT,
  peak RSS, swap-in/out, PSI.
- **Baseline set:** stock Debian trixie + XFCE, Ubuntu, and Windows where practical.
- Store raw + summarized JSON in `benchmarks/` and reference it from the matrix `Status`.

## 8. Decisions needed before implementation

1. **License for original code (Q7)** — blocks Performance Core (P-01..P-07).
2. **Approve new matrix rows** K-12, K-13, K-14, S-13, P-06, P-07 and the K-11
   reclassification.
3. **Approve Phase 2 build additions** (zram, power-profiles-daemon, VA-API, lean variant,
   budget gate).
4. **Approve the `.gitignore` fix.**
5. **Confirm baseline comparison target** — Debian trixie (identity baseline) or Ubuntu
   (user-facing baseline), or both.

## 9. What is explicitly NOT changing

- `00-spec-v0.1.md` stays **frozen**; its Vision, non-goals (esp. "disable security to
  achieve low resource usage"), and phase structure remain the contract. Any spec
  revision requires explicit authorization.
- No claim of "more FPS" or "faster LLM" is adopted as a default before §7 measurements.
