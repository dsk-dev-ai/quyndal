# Lightweight Gaming & AI OS — Project Workspace

> Name: **Quyndal** · Spec version **0.1** · Status: **Architecture / Research**

A lightweight, secure, Windows-like Linux-based operating system focused on
gaming, graphics workloads, and local AI inference on the hardware people
already own.

This repository holds the project's planning artifacts: the frozen specification,
the component validation matrix, and (later) the build plan, configs, and
original components.

## Name

**Quyndal** — a coined, non-dictionary word (pronounced *QUIN-dal*), chosen to
avoid existing brands and trademark conflicts. Preliminary screening found no
software/OS use, no live trademark, and free handles on GitHub, npm, and PyPI,
with `.com/.io/.dev/.os` undelegated. This is informal clearance, not legal
advice; a formal class 9/42 clearance search is still advised before launch.

## Guiding principle

> Reuse mature infrastructure. Develop original capabilities where they create
> meaningful value. Claims follow measurements.

## Documents

| File | Purpose | Status |
|------|---------|--------|
| [`docs/VISION.md`](docs/VISION.md) | Canonical project vision, technology & performance goals | Stable |
| [`docs/00-spec-v0.1.md`](docs/00-spec-v0.1.md) | Canonical architecture & requirements spec v0.1 | Frozen |
| [`docs/01-component-validation-matrix.md`](docs/01-component-validation-matrix.md) | Deliverable for spec §11: per-component validation | In progress |
| [`matrix/component-matrix.csv`](matrix/component-matrix.csv) | Machine-readable version of the matrix | In progress |
| [`docs/02-build-plan.md`](docs/02-build-plan.md) | Phase 2 bootable-prototype build plan | Draft |
| [`docs/03-naming-decision.md`](docs/03-naming-decision.md) | Naming provenance: candidate audit & rationale | Final |
| [`docs/04-performance-philosophy.md`](docs/04-performance-philosophy.md) | Core performance doctrine (lean, bottleneck-driven) | Canonical |
| [`docs/05-vision-alignment-proposals.md`](docs/05-vision-alignment-proposals.md) | Gap analysis + architecture/implementation proposals | Proposal |

## Roadmap (from spec §8)

- [x] Phase 1 — Architecture & Requirements (spec v0.1 committed)
- [ ] Phase 1 — **Component validation matrix** ← current focus
- [ ] Phase 2 — Bootable Debian prototype ISO
- [ ] Phase 3 — Custom Windows-like desktop
- [ ] Phase 4 — Application compatibility (Wine / Proton / DXVK / VKD3D)
- [ ] Phase 5 — Gaming optimization
- [ ] Phase 6 — AI inference optimization
- [ ] Phase 7 — Security & stability hardening
- [ ] Phase 8 — Performance validation / release ISO

## Reference hardware

- **Primary dev/validation:** Intel Core i5-8350U · 16 GB RAM · Intel UHD 620 · ~477 GB SSD · Ubuntu
- Additional targets: old Intel iGPU desktop, low-RAM box, modern dGPU gaming PC, CPU-heavy inference box.

## Layout

```
exp_os/
├── README.md
├── docs/
│   ├── VISION.md
│   ├── 00-spec-v0.1.md
│   ├── 01-component-validation-matrix.md
│   ├── 02-build-plan.md
│   ├── 03-naming-decision.md
│   ├── 04-performance-philosophy.md
│   └── 05-vision-alignment-proposals.md
├── matrix/
│   └── component-matrix.csv
└── scripts/            # validation/build helpers (added as work begins)
```
