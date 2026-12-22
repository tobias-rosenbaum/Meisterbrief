---
name: orchestration
description: Use when a milestone, release candidate or batch of decider rulings has to be built as several independent work packages at once — "build the release candidate", "cluster the issues into work packages", "execute these rulings", "run parallel leads" — or when a subagent lead meets a decision the decider owns while implementation is ongoing.
license: MIT
---

# Orchestration — parallel work packages, one decider

## Overview

Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`); if missing, run the `setup` skill. "The decider" is its `decider.role`; model tiers come from `agents.*`. **Profile switches bind every step and template here:** an artefact with `used: no` has no delta, number or integrator (write `n/a`); with `uses_llm: no` drop provider budgets, replays, `prompt-first` and the blind probe; with `docs.in_git: no` a clobbered doc has no history — integrators copy it before editing.

One **main session** clusters the work into packages that own disjoint files, runs **one lead per package in its own worktree** (strongest allowed tier, judgment-tier helpers inside), integrates everything into **one leading branch and one PR**, and is the **only party that talks to the decider**. A decider-owned question goes to the decider **the moment a lead meets it** and is answered while the leads keep building — never collected in a report for afterwards.

Background: `using-meisterbrief` (session rules, verification), `architecture` (the chain), `release-check` (the release gate). This skill orders them.

**Use when** three or more packages can proceed without touching each other's files: a cycle's issues becoming a release candidate, or a ruling set splitting into code / issues / docs streams — and immediately when a lead reports "decider decision" or "design deviation". **Not for:** one story in one sitting; a docs-only chain; anything on a shared test instance without the decider's go.

## Roles

| Role | Does | Never |
|---|---|---|
| **Main session** | clusters; writes `WORK-PACKAGES.md`, `COMMON-BRIEF.md`, per-lead briefs; dispatches; **answers every DECIDER-QUESTION within its next turn**; merges package branches; runs integrated gates, delivery tier, release gate, release commit; persists reports the harness refused | edits a file a running lead owns; lets a question wait for "the end"; publishes the release |
| **Lead** | one package, one worktree, one branch; ≤ 2 helpers at once; commits early; writes doc deltas to its run folder; **sends questions to the main session and keeps working** | pushes, opens PRs, touches issues or board, edits canonical docs, decides a decider question, uses a model from `agents.never` for helpers |
| **Docs integrator** (judgment tier, serial) | lands one lead's deltas into canonical docs, one writer per file, with the version numbers the main session dictates | runs alongside another writer on the same file; invents a number |
| **Decider** | rules on questions as they arrive; at the end on release mode and re-homing; publishes | — |

## Phase 0 — cluster and own (before any dispatch)

1. Read the milestone, the collectors, the epic specs. Cluster by **component and file ownership**, not by issue number. Each package gets: sources, the exact mechanism to build, the evidence contract, a provider-call budget, and **the decider questions you can already foresee** (sent on day one).
2. Write `WORK-PACKAGES.md` in the runs folder (`references/WORK-PACKAGES-template.md`). **The ownership table is the conflict guard:** a file appears once; shared files (digest, changelog) are named with a merge rule; packages sharing a file go in **waves**. It also names **sequence ids** (migration numbers and their predecessors — a lead whose predecessor sits on another branch tests against a local stub; the main session applies the chain at integration) and **catalog key namespaces** (translation keys) per package.
3. Write `COMMON-BRIEF.md` (`references/COMMON-BRIEF-template.md`) with base SHA, pre-assigned decision numbers, budgets. Create `RULINGS.md` — rulings land there as `<wp>-<n>`.
4. Issues you won't build get a **triage proposal** (roll / re-anchor / park); the decider rules on it at the end.

## Phase 1 — dispatch

- **One worktree per package** off the leading branch's base, made by hand if the harness can't (link dependencies in; no `.env`).
- **One agent per lead**, in the background, all in one message; the prompt is `references/lead-brief-template.md` filled in — point at files, don't restate them.
- **Memory decides the wave size, not a ceiling.** Read free memory before each wave and budget per lead that runs browsers, dev servers or gates; stop idle stacks first. Each lead ≤ 2 helpers; one browser-launching test process per worktree. Every brief carries the check-memory and clean-up-by-PID rules — leads don't inherit skills.
- **Adversarial passes get their own worktrees off the leading branch** after all packages merged — never the shared tree; warn them off test fixtures that tear down containers in the current directory.
- **The brief's recommendation is a hypothesis.** Write the question and the evidence to check; mark the recommendation "until measured". When a lead's evidence contradicts the brief, verify the lead's premise, rule, and record the corrected premise as `<id>b`.
- Operating traps of parallel runs (session limits, orphaned dev servers, refused writes, relative paths, shared scratch, replay fidelity, forge writes, delivery runs that pin the branch): `references/traps.md`. Read it before the first dispatch.

## The decider-question protocol (the rule this skill exists for)

**A decision the decider owns is a message, not a report section.** Decider-owned: behaviour a user sees, a deviation from an agreed decision or spec, a trade with a visible cost, a scope cut, a score challenge.

**Lead side.** The moment you see one, send to the main session:

```
DECIDER-QUESTION <wp>-<n>: <one-line question>
Options: A <what the system does + cost> / B … / C …
Recommendation: <X> — <one reason>
Evidence: <numbers, file:line, replay result>
Blocked: yes|no — if no: building <X> meanwhile
```

Then keep working: not blocked → build the recommendation; blocked → another part of the package. End your run only when nothing can proceed without the answer — then your final message **is** the block. The answer arrives as `RULING <wp>-<n>: …`; apply it, and say in the report if it reversed work built meanwhile. The report has a **Rulings received and applied** section and no "open decisions" section: anything still open was not sent, which is the failure.

**Main-session side**, in the same turn the question arrives:
1. Verify the premise if it's cheap (one grep, one decision clause).
2. **Check whether the codebase already holds the answer** (existing catalogs, a sibling component, a decision clause). If so, rule it as a main-session default, with the evidence, in `RULINGS.md` — and answer the lead without the decider.
3. Otherwise ask the decider **one** question: recommended option first and marked, each option labelled by what the system will do and what it costs, evidence in the option text.
4. Append the answer to `RULINGS.md`; send the lead `RULING <wp>-<n>: <answer + one sentence of consequence>`.

The main session blocks on the decider; the leads don't — that is the point.

**A decider round blocks the routing channel.** While the main session sits in a multi-question round, every lead question queues behind it. Dispatch the leads **first** and hold rounds that don't feed a brief until after the leads' first hour or between waves (a round a brief needs goes first and stays short); tell every lead that `Blocked: no` is the normal path, not the fallback.

**End-of-run round** covers only what could not be asked live: release mode, milestone re-homing, proposed risk scores as a batch, scope of the follow-ups. A design decision in that round means the protocol failed — record which lead parked it.

## Phase 2 — integrate and ship (main session)

1. **Merge package branches one at a time** into the leading branch; the expected conflicts are the shared digest and changelog — keep entries in number order; validate shared catalogs (parse them, run the parity check) after every merge.
2. **Docs: one integrator per lead, serially.** Dictate the new version numbers, building-block numbers, record order and **new row ids** (read the highest id first; a delta says "new row, id assigned at integration"). Tell each integrator what the previous one left, and have it check for a killed predecessor's unlanded edits. A delta written against an older version is re-anchored on the current text, never pasted. A delta that contradicts canonical scores: integrate the text, leave the digits, report it. Verify structure after each (`architecture` → *Editing these documents*).
3. **Integrated gates on the integrated tree** — every tier CI runs, whole test directories, counts pinned per source. A package green in its own worktree is not evidence.
4. **Price every residual before merging.** A deferral is a claim: measure it through the chain now.
5. **The delivery tier runs before the build is called ready for acceptance** (`release.acceptance_tier`): a delivery run on a fresh environment with the real provider, a blind review of the output, and a fresh-eyes adversarial pass off the merged tree. Not optional, not "proportional". A lead's in-process replay is seam evidence, not this tier. Read the persisted reports; credit controls proven there in a risk delta (if used); point the environment at the exact tip you measure.
   - A residual the tier finds on the new code is fixed on the leading branch and **the same probe re-runs on the fixed tree** before the PR — never "fixed, unit-tested, ships". Budget the re-runs; state the spend and run it.
   - **When an agent-facing interface changed**, the tier includes a **blind usability probe**: a fresh agent that knows only the interface's own guide and tool descriptions, one synthetic case, a mandatory friction log — then the blind review on its output. A briefed tester or a scripted tier is not this.
   - A change added **after** the tier ran gets its own real-path run. A model-shaped residual that won't reproduce live is re-probed by replaying the captured record through the real service with a stub provider. Keep scratch dumps and call logs until the PR merges.
6. **PR body:** per-package sections, **the rulings taken (numbered)**, collector lines ticked or proposed, gate counts. Sweep the body for closing keywords near issue numbers (negations close too). Merge with an explicit subject and body; update any shared test instance; run `release-check`; write the release commit — then **stop**: green gates are not acceptance, the tag needs the decider's word (`release.tagger` tags), and after it **stop** again — they publish.

## Rationalisations that parked a decider question (all observed)

| Excuse | Reality |
|---|---|
| "I picked A to avoid blocking integration — I flagged it in the report" | Flagging is parking. Send the block with `Blocked: no` and build A |
| "I was told not to ask the user, so I flagged it in the deliverable" | Not the user — the main session is your interlocutor |
| "It's the decider's call" — then makes it | Right premise, wrong action. Route it |
| "The decider is busy" | Send it anyway; your `Blocked: no` path keeps you productive |
| "I'll collect my questions for the report" | A batch at the end costs a second evening of rulings and re-work. One question, one message, now |
| "It's a small design choice" | If a user sees it, or a decision or spec says otherwise, it is the decider's. Unsure → send it |

## Red flags — stop and send the block

- "open decision", "decider decision", "deviation flagged" in a draft report.
- An *Option A / Option B* paragraph with your choice already applied.
- A test written "so a future switch fails loudly" — the switch is the decider's to make now.

## Why it works

A seven-package release candidate built with parallel leads had zero code conflicts — and sixteen decider questions parked in seven reports, which cost a separate twenty-ruling session and a second evening of leads. In a controlled test (same task, briefs differing only by this protocol), leads without it chose the decider-owned option themselves and parked it; leads with it sent the question within minutes, kept building, and one refuted the task's own premise in its evidence line.
