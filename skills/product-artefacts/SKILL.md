---
name: product-artefacts
description: Use when implementing a user story, scoping an epic, editing personas or journey docs, editing the epic and story tracker, or writing an epic spec. Also for "is this in scope?", "which cycle or epic is X in?" and "where should this story go?".
license: MIT
---

# Product artefacts — persona to task

## Overview

Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`); if missing, run the `setup` skill. It says which artefacts exist (`artefacts.personas / journeys / epics / tracker / risk_analysis`) and where. **A layer marked `used: no` drops out** — the chain below shortens and its checks are skipped silently. Without a tracker, criteria live in the story's issue or the epic spec; tracker rows and checks are skipped. The cycle's name is `vocab.cycle`; words in `vocab.retired` are never used.

Every change traces down one chain. **Skipping a layer is how requirements drift** — a task with no story, a story with no journey step.

```
Persona   who, and why                         (personas)
Journey   how the flow runs, incl. branches    (journeys)
Epic      a coherent slice of a journey        (epics; scheduled into a release cycle = milestone)
Story     one acceptance-criteria contract     (tracker)
Task      technical breakdown inside the epic spec, with decision boundaries
```

Vocabulary: **release cycle** = milestone; **epic** = a feature, scoped by an **epic spec**; **story** = one unit of deliverable work; **work session** = one sitting on one story, bug or collector line.

**Use when** changing a feature, writing an epic spec or task, editing tracker rows, updating a persona, journey or branch, or answering "what's the spec for X / is X in scope?". **Not for** infra or CI work with no user-facing effect (changelog only), or fixes that change no documented behaviour.

## Personas — keep one canonical model

- **"Persona" means a journey persona**: someone with a journey, happy and unhappy paths. Keep it apart from **audience segments** (marketing) and **channels** (how a user arrives: UI, API, an agent). An agent channel is not a persona.
- **The canonical persona document wins** over any summary, including this skill and memory. Before writing a persona, segment or channel fact into another artefact (a decision, an epic spec, website copy), open the canonical doc. **Why:** a stale summary once carried a removed persona into a fresh decision record.
- **Removed stays removed.** A segment or persona the project dropped is flagged as drift when it reappears, never quietly revived.
- **Two rankings, two axes:** a persona's strategic value rank is not the build order. The roadmap and the current cycle's theme govern what gets built next; ask the decider if unsure.

## The journey risk analysis moves with the journey

(Only when `risk_analysis` and `journeys` are both used.) A journey risk analysis's unit is a **journey step**; its basis is the journey doc plus the tracker's acceptance criteria. Change a step, a branch, or the implementation behind one, and it is out of date. **Check it in the same session** and state which outcome applies:

| Situation | Do |
|---|---|
| The step has rows and the change alters a failure mode, cause or control | Update them; credit a shipped control; re-score if severity/occurrence/detection move |
| The step has **no** rows | A finding: walk the nine guidewords (see `architecture`) and propose rows, or record the hole |
| The change cannot affect failure behaviour | "Journey risk checked, no row affected" |

- **A new step or branch has no rows by construction** — without a guideword walk it ships unanalysed.
- **Bug batches are occurrence evidence:** a cluster against one step re-opens its rows; revisit rows after each release cycle or acceptance-bug batch.
- **System and journey analyses are siblings.** Anything the user is shown, told or asked to attest to has a row in both. When you touch a journey row whose control is code, check the system analysis (if one exists) for its twin — and say which outcome applies there too. **Why:** one retired check showed up as the same change on both sides; only one side was found by walking the architecture chain.

## With general process skills

Keep their *process* (one question at a time, 2–3 approaches, contract-level criteria, approval before building); redirect their *outputs*:

| Step | Output here |
|---|---|
| Brainstorming's design doc | The persona's journey (a happy-path step or a new branch) **and** story rows in the tracker — no new file in a generic folder |
| A plan | An epic spec (anatomy below). Acceptance criteria stay in the story rows; the spec **references story IDs** |
| Executing a plan | The epic spec is the plan; flip story status as tasks land |

**Scope checks stack:** on top of "decompose multi-subsystem requests", filter by the persona roster and the current cycle's theme. Features outside the product's positioning are flagged, not pulled in (a dropped segment may legitimately remain in test fixtures — don't strip it there).

**Self-review hooks:**
- After a journey edit: placeholders, consistency between happy path, branches and touchpoint inventory, one persona per journey, ambiguous step language.
- After a story: do the criteria name concrete contracts (endpoint, schema, decision)? Vague = placeholder; rewrite before saving the row.
- After an epic spec: every task traces to a story ID; no criteria copied from the tracker; names consistent across tasks.
- **Ground every code reference before implementation.** An epic spec names components, endpoints, buttons: verify each one exists **and is reachable** in the current tree — not in the mockup or your draft. A cheap refuter subagent ("open the code and refute each named artefact") pays: it has caught a button pointing at a UI that exists nowhere and a panel that was dead code only its own test imported. Fix the spec (and the decision, if it carried the error) before building.

## Recipes

### 1 — Implement a feature
1. Open the persona's journey; find the step or branch the feature touches.
2. None exists → **stop**. Add it to the journey first (journey template: a happy-path step or a branch).
3. Find the story in the tracker. Its **acceptance criteria are the spec** (paths, schemas, tables, decision references).
4. No story → add one (Recipe 3).
5. Implement against the criteria; reference the story ID instead of paraphrasing the criteria.

### 2 — Scope an epic (write the epic spec)
1. Filter the tracker for `Backlog`, highest priority first, then by fit with the cycle's theme.
2. One epic per spec (or a tight cluster); group the chosen stories by epic.
3. Write the spec (anatomy below).
4. Flip pulled stories `Backlog` → `In Progress` and set their roadmap value to the target cycle; on merge, `Done`.

### 3 — Add a story or epic
Next free ID. Description as *As a … I want … so that …*. Criteria at **implementation-contract level**: not "user can upload files" but "`POST /api/upload` accepts multipart form data; extraction uses the job-aware prompt when a job id is given; …". A new epic goes into the tracker first; backfill the journey if needed.

### 4 — Edit a CSV tracker
**Always a real CSV parser** — criteria cells hold newlines, commas and quotes; line tools (`awk -F,`, `grep`) produce garbage. Write back quoting every cell so newlines survive, then **prove the diff touches only the rows you meant** (the count of changed lines equals the rows edited — a minimal-quoting writer once changed over a thousand lines for three rows). For a handful of rows, an anchored text edit on a backed-up copy is the safer default. Never sort or reorder columns; keep a trailing empty column if the file has one.

## How the tracker is used

Work is planned and tracked in issues (`issue-tiers`); the tracker holds the **epic and story contract**, written when an epic is scoped and **revisited while working an issue**. So:

- **A quiet tracker is not a stale tracker.** Before calling it stale, check that the epic-level rows for current work exist and are right. The finding is *shipped work whose contract was never written back* — backfill it as `Done` rows with real criteria.
- **Stories at contract level, not one row per issue.** Most issues are bugs; a 1:1 mapping produces filler.
- **A `Done` row must not hide a live defect.** If an epic shipped with a known open issue, say so in the criteria.

**Status:** `Backlog` (ready to pull) · `In Progress` (committed; target cycle in the roadmap column) · `Done` (merged to the default branch) · `Deferred — <reason>` (reason required). **Status is authoritative**; the roadmap column is informational.

## Epic-spec anatomy

```
# <Epic> — <theme>
Goal: one sentence
Created: <from a system command, e.g. `date "+%Y-%m-%d %H:%M %Z"`; never hand-typed, never edited later>
Cycle · Epic · Status · Decision reference (if a decision log is used; never blank: name them, or "none")

## Context      why; root cause if remedial; impact
## Scope        In scope ✅ … / Out of scope (deferred) ❌ …
## Tasks
### N.x — <title>
Goal · Scope · Changes · Contract · Acceptance criteria · Cross-cutting flags · Architecture boundary
```

**Architecture boundaries** ("🔒 do not change X") preserve decision invariants — they are not decorative; respect them.

## Journey-doc anatomy

Follow the project's journey template. Every journey has: a **context snapshot** (state, trust, time pressure, job to be done, value) · a **trigger** · a **happy path** (flowchart + numbered steps with emotion and time) · **branching scenarios** (each a candidate epic) · an **emotional journey** · a **touchpoint inventory** (screen → interaction → endpoint → decision) · **design principles** · **open questions** (owner + status).

A feature that changes a step updates the **touchpoint inventory and design principles**, not just the step list. **If the step is reachable through an agent channel**, update the journey's channel projection (journey → tools, plus the coverage matrix) and re-ground tool names against the code. A new persona without a projection, or an explicit "UI only", is a silent coverage gap.

## End-of-session alignment check

The chain rots when one layer moves alone. Before ending a session that edited product artefacts, read each edge you touched (for the artefacts in use):

- [ ] **Journey ↔ tracker:** every changed step or branch has story rows, and every new row's step exists.
- [ ] **Journey ↔ touchpoint inventory + design principles** moved together.
- [ ] **Tracker ↔ epic spec:** statuses match reality; the spec references IDs and restates no criteria.
- [ ] **Story criteria ↔ decisions** (if a decision log is used): every decision cited in touched criteria resolves in it.
- [ ] **Journey ↔ channel projection**, if the step is agent-reachable.
- [ ] **Journey ↔ journey risk analysis:** rows updated, added (guideword walk for a new step), or "no row affected".
- [ ] Docs persisted per `docs.in_git`: `no` → saving is persistence; `yes` → committed.

Report one line per edge ("journey↔tracker: story added for step 7 ✓"). A skipped edge is a finding, not an omission.

## Common mistakes

| Mistake | Instead |
|---|---|
| A task with no backing story | Add the story first |
| Criteria in the epic spec that contradict the tracker | The tracker wins; change it there if the criteria must change |
| Journey edited, tracker not (or the reverse) | The chain runs both ways |
| A new step, and nothing else | Touchpoint inventory, risk rows (guideword walk), channel projection |
| A bug batch filed as "just issues" | Occurrence evidence: re-score the step's rows |
| Treating the roadmap column as state | Status is authoritative |
| Value rank read as build order | The cycle's theme and the roadmap decide what's next |
| A persona fact copied from a summary | Open the canonical persona doc |
