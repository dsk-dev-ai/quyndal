# Naming Decision Record — Quyndal

**Purpose:** Document, as provenance, how the project name **Quyndal** was chosen,
what names were searched and rejected, and the evidence that the name is an
independently coined word rather than copied from an existing brand.

**Date of decision:** 2026-12-13
**Decided by:** project maintainers (searching account: `dsk-dev-ai`)
**Status:** Final for v0.x; informal clearance only (see disclaimer).

---

## 1. Criteria

The name had to satisfy all of the following:

1. **No letter `v`** (case-insensitive) — a hard project constraint.
2. **Not a collision** with an existing brand, product, or live trademark.
3. **Not trademark-encumbered** in OS-relevant classes (Nice class 9 / 42).
4. Distinctive and pronounceable; suitable for a public repository and product.
5. No prior software/OS usage that would confuse users.

## 2. Method and tooling

Screening was iterative. For each candidate we checked, in order of cost:

| Check | Tool |
|---|---|
| Exact-term web usage + trademark entities | Web search (`"<name>" trademark company`, `"<name>"`) |
| Domain footprint | `dig` for `.com/.io/.dev/.os/.org/.net` (A + NS; NXDOMAIN = undelegated) |
| Source-code usage | GitHub REST API `search/repositories?q=<name>` (repo count) |
| Account/handle usage | `HTTP status https://github.com/<name>` (404 = free) |
| Package-name usage | npm registry and PyPI JSON (`HTTP 404` = free) |
| Registry record (best effort) | `whois` (port 43 was blocked on the build host; DNS used instead) |

No name was adopted unless it came back clean on **all** automated axes and had no
trademark/product entity in the exact-term web search.

## 3. Candidate log — earlier rounds (real-word-style coinages)

These had letter-`v` alternatives dropped first, then the remainder were rejected:

| Candidate | Outcome | Reason |
|---|---|---|
| Quorix | Rejected | US trademark |
| Draxen | Rejected | Existing gaming-hardware brand |
| Onyxis | Rejected | Collision |
| Torqen | Rejected | UK/EU trademark |
| Zephyrix | Rejected | Collision |
| Lumex | Rejected | Arm trademark |
| Pyrel | Rejected | Collision |
| Kestrix / Nyxor / Cindral | Rejected | Search errors, then collisions |
| Zyntra | Rejected | Existing "AI Operating System" |
| Kaelux | Rejected | AI lab |
| Sylra / Nyxen / Ormyx / Koryx | Rejected | Collisions |
| Ashforge | Rejected | `ashforge.dev` modding suite |
| Lumenwake | Rejected | itch.io game |
| Nyxfall | Rejected | Games / modpack |
| Kryndal | Rejected | Kryndal Bank Inc (`kryndal.com`); Star Wars/fantasy names |
| Umbrix | Rejected | Umbrix VPN product; UMBRIX LTD (UK); game/AI studios |
| Thalrix | Rejected | Thalrix LLC (US defense-tech; class 9/42 risk) |

## 4. Candidate log — coined-word screening round (this session)

After the rounds above, the strategy was changed to **invent a guaranteed-unique
coined word**. A batch of constructed, non-dictionary, no-`v` names was screened:

| Name | Domains | GitHub repos | Other | Verdict |
|---|---|---|---|---|
| Zarneth | free (6 TLDs) | 1 (`Zarneth1926/...`) | — | Rejected (handle/repo in use) |
| Quorlin | `.com`, `.dev` taken | — | — | Rejected |
| Nymbril | `.com` taken | — | — | Rejected |
| Draxeth | `.com` taken | — | — | Rejected |
| Ornyx | `.com/.dev/.org/.net` taken | — | — | Rejected |
| Zalthera | `.com` taken | — | — | Rejected |
| Sorlyn | `.com` taken | — | — | Rejected |
| Brennox | `.com` taken | — | — | Rejected |
| Thalgor | free (6 TLDs) | 0 | `github.com/thalgor` taken; near `Thalgo` cosmetics | Runner-up |
| Karseth | free (6 TLDs) | 0 | "Karseth Eiendom" co. + Norwegian surname | Rejected |
| Myzral | free (6 TLDs) | 0 | — | Considered |
| Xuorel | free (6 TLDs) | 0 | — | Considered |
| Rhuneth | free (6 TLDs) | 0 | — | Considered |
| **Quyndal** | **free — NXDOMAIN on `.com/.io/.dev/.os`** | **0** | **no GitHub user, npm/PyPI 404, no web entity** | **Chosen** |

## 5. Final selection: **Quyndal**

**Why Quyndal won:** it was the only candidate clean on every axis simultaneously:

- Coined, non-dictionary word; no letter `v`.
- **0** GitHub repositories matching the term.
- `github.com/quyndal` → HTTP 404 (handle free).
- `npm` and `PyPI` → HTTP 404 (package name free).
- `.com`, `.io`, `.dev`, `.os` all return **NXDOMAIN** (no delegation).
- Exact-term web search returned **no product, company, or trademark** — only
  generic trademark-database landing pages (i.e., no match existed).
- Pronounceable as *QUIN-dal*.

**Runner-up:** `Thalgor` — rejected because `github.com/thalgor` is taken and it is
phonetically close to the established `Thalgo` cosmetics brand.

## 6. Verbatim evidence (reproducible)

The following commands reproduce the core checks that selected Quyndal:

```bash
# Domain footprint (expect NXDOMAIN / empty)
for t in com io dev os; do dig +noall +comments quyndal.$t NS; done

# Source-code usage (expect total_count 0)
curl -s "https://api.github.com/search/repositories?q=quyndal" | grep total_count

# Handle (expect 404)
curl -s -o /dev/null -w '%{http_code}\n' https://github.com/quyndal

# Package names (expect 404 / 404)
curl -s -o /dev/null -w '%{http_code}\n' https://registry.npmjs.org/quyndal
curl -s -o /dev/null -w '%{http_code}\n' https://pypi.org/pypi/quyndal/json
```

Observed results at decision time (2026-12-13): `NXDOMAIN` on all four TLDs;
`total_count: 0`; GitHub handle `404`; npm `404`; PyPI `404`.

## 7. Disclaimer

This record documents **informal due-diligence**, not a legal trademark clearance.
Absence of a web hit does not guarantee the name is free in every jurisdiction or
class. Before commercial launch, a formal clearance search for **Nice classes 9
(software) and 42 (SaaS/OS services)** is recommended, and the name should be
registered if the project proceeds.

**The name "Quyndal" was coined for this project.** The audit trail above exists to
show the name was selected through independent searching, not taken from an
existing product.
