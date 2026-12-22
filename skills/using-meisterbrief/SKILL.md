---
name: using-meisterbrief
description: Use when starting any work session in a project that has a PROJECT.md or uses the Meisterbrief skillset — before planning, coding, testing, documenting, opening a PR or releasing. Routes to the right Meisterbrief skill and holds the session rules (branch and PR discipline, subagent briefs, verification evidence, reviewed LLM calls, machine hygiene, how to talk to the decider).
license: MIT
---

# Using Meisterbrief

## Overview

Meisterbrief is a way of building software with AI agents while **one person decides**. Agents plan, build, test and document; the decider rules on scope, trade-offs, public text and anything irreversible. This skill is the entry point: it routes to the right skill and holds the rules that apply in every session.

**Rule 0 — profile first.** Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`). It names the decider, the repos, the docs and which artefacts exist. If it is missing, stop and run the `setup` skill. Wherever this skill says "the decider", "the release cycle", "the decision log" or "the dev stack", use the profile's words and paths. A step that needs an artefact marked `used: no` is skipped without comment; the LLM-specific rules apply only when `project.uses_llm: yes`. Words in `vocab.retired` are never used. These rules came from real incidents: when a rule and your instinct disagree, the rule wins.

Invoke skills through the harness's skill mechanism, not by reading their files. Meisterbrief composes with general process skills (brainstorming, TDD, debugging, code review): those shape *how* you work, Meisterbrief shapes *what gets recorded where* and *what counts as done*.

## Skill index

| Skill | Invoke when |
|---|---|
| `setup` | `PROJECT.md` is missing or out of date; first use in a project |
| `architecture` | A load-bearing technical choice is about to be made or changed (storage, framework, security boundary, API surface, deploy topology); editing the decision log, architecture doc or risk analysis; "should this be a decision record?" |
| `prompt-first` | An LLM output is wrong (dropped fact, duplicate, invented value, wrong language, malformed field), or you are about to add a code guard, filter or repair pass on LLM output |
| `orchestration` | Work splits into three or more independent packages to build in parallel; a release candidate or a batch of decider rulings must be executed |
| `product-artefacts` | Implementing a story, scoping an epic, editing personas, journeys, epic specs or the tracker; "is this in scope?" |
| `issue-tiers` | Filing, typing or moving an issue; deciding whether a finding gets an issue, a collector line or a PR-body note; grooming the board |
| `journey-walkthrough` | Walking a user journey through the running product; preparing a clean test environment; judging whether a feature is usable |
| `release-check` | About to tag or cut a release; "run the pre-release checks"; changing install docs, compose files or the production topology |
| `public-content` | Drafting or publishing anything public: blog post, social post, release announcement, website copy (with `public.disclosure_rule: none` only the disclosure gate is waived) |

## Routing rules (when two could apply)

1. **Decision before stories.** If the work introduces or changes a load-bearing choice, run `architecture` before `product-artefacts`; the stories then cite the decision. The decision sets the boundary the stories must respect.
2. **Mid-stream switch is fine.** Already in story work and a load-bearing choice surfaces: pause, run `architecture`'s triage, then continue. Never "push through and document later".
3. **The decision chain runs to completion before code** — decision log → architecture doc → risk analysis → code (links switched off in the profile are skipped). It is an ordering, not a checklist: each link changes what the next says, and when a later link changes the plan (it usually does), go back a link before coding. **Why:** writing the per-component statement exposes contradictions, and locating every credited control in code finds controls the docs claim and the code never had.
4. **"Investigate and fix" with architectural reach is a chain trigger, not a bug ticket.** When the issue turns out to be a *seam* (two components disagreeing, a control that never fires, N implementations of one responsibility diverging), stop and run the chain. **Why:** a same-session fix lands on one of N call sites and reads as complete.
5. **A bad LLM output is a prompt ticket until proven otherwise.** Run `prompt-first` before writing any guard; no editor on a post-pass until its triage names the category (only one of four earns code). **Why:** a guard is unit-testable in seconds and a prompt change needs a real run, so agents default to guards and the prompt never gets read — in one audit, most repair passes repaired what the prompt's own schema made impossible, or behaviour no rule ever asked for.
6. **Parallel packages are an orchestration, not N sessions.** Three or more independent packages: `orchestration` sets the frame (ownership, common brief, one branch) before any lead starts. A decider-owned question goes to the decider the moment it appears, never into a report.

## Session rules

### Git and PR discipline

- **One leading branch, one PR per session.** Create the branch (profile's `branch_pattern`) at session start; all work — yours and every subagent's — merges into it locally; one PR at the end. **Why:** per-story PRs fragment one change's review.
- **Subagents commit only — never push, never open a PR.** You review each diff and merge it into the leading branch.
- **Every subagent brief states its environment scope** — "shared environments off-limits" (the default) or the exact grant — plus "commit only" and "stage explicit paths". If real data is staged anywhere, say where, that it is git-excluded, and that it never goes into a test. **Why:** a subagent hunting for ground truth finds shared containers and probes or resets them as a side quest; the rule reaches a subagent only through its brief.
- **Before you squash, grep the full commit messages (`%B`, not only subjects) **and** your PR body file for closing keywords** (`fix`, `close`, `resolve` in any form, with or without a colon, followed by an issue number):
  ```
  git log origin/<default>..HEAD --format=%B | grep -inE '\b(fix|fixe[sd]|close[sd]?|resolve[sd]?)\b:? *(#|[A-Za-z-]+/[A-Za-z-]+#)[0-9]+'
  ```
  Brief agents to write `#N (first half):`, never `Fix #N`. Never put an issue number right after such a verb, not even negated. **Why:** a squash concatenates all bodies, and the forge closes the issue even when the text says "half fixed" or "not closed: #N". A wrongly closed issue: reopen it with a comment saying what is measured and what is not.
- **Worktree isolation.** When the harness's own isolation fails (e.g. the session root is not a repo), create the worktree by hand (`git worktree add -b <branch> ../wt-<slug> <default>`) and tell the agent to work only in that path. A fresh worktree has no installed dependencies and no `.env`: link the dependency folder in, and treat the missing `.env` as the hermetic CI environment it is.
- **Cleanup is where isolation breaks.** After `git worktree remove`, run `git fetch` and stop. **Why:** the reflex `checkout <default> && pull` runs in the *shared* tree and pulls HEAD out from under another session's branch. Check out the default branch only in a tree you own.
- **Stage explicit paths; never `git add -A` or `git add .`** in a repo with untracked fixtures or scratch databases. Strays in unpushed commits: rewrite those commits, never add a "remove files" commit.
- **Commit as you go.** Sessions share the working tree; another session's checkout can make uncommitted files vanish.
- **Never trust an exit-0 write to a protected file** (`.env`, credentials). Back it up first; re-read it after writing (`wc -c`). **Why:** a sandbox can swallow the write and still report success.
- **Every new source file gets the profile's `licence_header`**, placed after any shebang or directive line. Skip when it is `none`.
- **In a public repo, never a personal e-mail address or a key** — use the project's public contact.

### Subagent rules

- **Explicit model tier on every launch:** the profile's `judgment_tier` for reviews, panels, refuters and recon; `mechanical_tier` for sweeps. Never a model listed in `agents.never`. **Why:** every subagent bills the model it runs on; one panel on the scarcest model can drain a budget mid-run.
- **A gate that moves or hides shared files is single-tenant.** Two shells running "hide `.env`, run tests, restore" race: one restores nothing, the other hides what the first put back, both report success. A subagent that runs such a gate gets the tree to itself — hand it your gate results, or wait until it finishes before your next run. Back the real `.env` up before the first run. (A fresh worktree without `.env` needs no hide/restore at all.)
- **Adversarial fact-check before propagating a finding** into a decision record, risk row, epic spec or prompt fix: dispatch 2–3 judgment-tier subagents briefed to **refute** it. Absence claims ("X never fires", "nothing calls Y", "converged") especially. A disproof is a success.

### Feature pipeline — the order every feature or fix runs

1. **Implement and verify on the dev stack**, on the leading branch. All agent testing happens in `env.agent_test_allowed`.
2. **Automated gates locally, in CI's exact shape** (same commands, same env, every test tree), plus the end-to-end suites when an end-to-end surface changed.
3. **Adversarial pass by a fresh subagent** that did not implement the change: it gets the spec and acceptance criteria, runs against the dev stack on a real provider where one is involved, and tries to break the change off the happy path and across every interface it reaches (UI, API, agent channel — full parameter range). Findings are fixed on the branch and re-gated, and recorded in the **PR body**; a finding not fixed becomes **one collector line**; it gets its own issue only past the harm bar (`issue-tiers`). One pass = one PR body + at most one collector edit, never N new issues.
   - **Triage the report before acting:** verify each finding against the code. An "equivalent mutant" (an idempotent operation applied twice) is refuted by pinning the property, not by an invented test. A finding about a control this change did not touch is a collector line — or a bug past the harm bar — with the evidence inline; a finding about this change's own instrument is fixed on the branch: fix, regression test, mutation-kill it.
   - Mandatory for epics and new features; proportional judgment for small fixes — but never skipped for a build that goes to the decider's acceptance or to a tag.
4. **One PR; merge once CI is green.** Check CI **once** when ready; never poll in a loop. Right after a push, wait a minute (checks may not be registered yet); run a long CI watch in the background. Red or stuck CI is reported, never merged around.
5. **Update the shared test instance after merge, if the project has one** — and run it only while a test on it runs. It is shared: before resetting or stopping it, check it is idle (recent requests in its logs = a peer is testing, leave it); found running with no test of yours and idle → stop it and say so. Never delete its volumes. If generations cost real provider credit, state the cost before a batch. Report what you did to it.
6. **The decider's acceptance comes after the full test tier** (`release.acceptance_tier`, e.g. a delivery run + a blind review panel + the adversarial pass). A build reported "ready for acceptance" without that tier is the failure this step exists for.
7. **Accepted → next epic or the release; the tag sits after acceptance** and is the decider's word (see Communication). Not accepted → the decider's findings become issues, tackled next session.

### Verification — the evidence every "done" needs

Each row exists because the weaker signal once gave a **wrong all-clear**. Rows marked *(LLM)* apply when `project.uses_llm: yes`. Keep the table as gate, not archive: a new incident rewords or adds a row, it never grows a story.

| Claim | Required evidence | Not sufficient |
|---|---|---|
| A user-facing fix works | Drive the real user path through the real entry point (the proxy, the UI button) | A direct call to the backend port |
| Styling or layout renders right | A screenshot, inspected as pixels | The accessibility tree — it has no CSS |
| Generated content is correct | The stored record | The rendered preview |
| CI will be green | CI's exact command, with real keys hidden | A subset of test trees; a run with live keys (tests hit the real provider and "pass") |
| A gate gated the commit after it | The test command's own exit status reaches `&&` | `tests \| tail -1 && git commit` — `&&` sees `tail`'s status |
| A contract or name change is complete | `grep` the old name across every test layer and fix all in one pass | Fixing layer by layer — each green layer hides the next |
| A new guard is covered | Mutate it (delete or invert, via a copy of the file) and read *which* tests fail; check fixtures really have the property they claim | A green suite — a removed behaviour once passed every test, including the one named after it. A path-limited stash carries away uncommitted edits, so the "kill" is feature absence |
| A shared helper used at N call sites is covered | One seam test per call site on the real path, each reverted independently; every seam named in the decision or commit has a test named for it | The helper's own unit tests |
| Deferring a verification is justified | Price it first: run the cheap version (2–4 real inputs, before/after). Defer only what needs a provider run, an acceptance round or a decision; put the measurement in the issue | Reasoning that it *would* change something |
| A recon root-cause hypothesis | Pinned against ground truth (records, logs, captured prompt) before coding | Implementing the briefed hypothesis |
| A front-end change is CI-green | The production build's own type-check | Lint + unit tests + mocked end-to-end |
| A change to what a page shows by default | `grep` end-to-end specs for every moved test id; run every viewport lane | Unit tests + build — one red lane skips the next |
| *(LLM)* A change to what the model is asked, or how its output is gated or delivered, holds | Exercised on every channel that reaches it (incl. an agent channel), plus a live real-provider probe; diff drafted vs delivered output | One channel's happy path |
| A delete rule works | Run once on the real database engine with foreign keys enforced; first release every column that references the doomed rows (grep the models), and assert that release in a test | A test database without FK enforcement |
| *(LLM)* A prompt rule does anything | A real-provider run attributed per round; first search the prompt for a narrower rule already covering the case | The rule being present, or a test asserting its wording |
| *(LLM)* A per-round loop mechanism fired | The runtime's per-round log line and the untruncated responses | A debug log whose fields are capped |
| "Area X is covered by tests" | Enumerate what CI actually invokes (`grep` the workflow files) and read the skips | Test files existing; a coverage number |
| A defect seen on the delivered artefact is closed | Run to delivery once and read the delivered artefact, per round | Evidence at the seam — a later stage can undo it |
| "Component X has no control" | Enumerate every reader of the field or record | The component reporting nothing |
| An existing instrument fits a new input class | Run it on real data of the new population, positives and negatives; then list its current call sites — it covers more than you assume | Its docstring, or a plan that assumes it |
| *(LLM)* An LLM defect is "model variance" | Replay in ≥ 3 input renderings chosen to separate the candidate causes, n ≥ 5 each | Two clean repeats |
| *(LLM)* A user's report about model output — reproduced or closed | Ask for their provider and model first; replay from persisted input on *their* model. When many replays stay negative, add a deterministic gate that makes the outcome impossible whatever the model does | A replay on your bench model, from inputs reconstructed from the story |
| *(LLM)* A model-shaped change (prompt, schema, judge, guard) is accepted | Passes on the bench model **and** on the reporter's model | Green on one model |
| Proving an absence ("never runs", "nothing calls") | Exhaust the finite positive set (workflow file, router table, call sites) and subtract | Sampling the negative |

Also: **one browser-launching test process per working tree** — a red run under concurrency is contention until reproduced serially; and an "isolated green" quotes the exact test id it ran.

### Reviewed LLM calls — the author–reviewer–human loop

The standing shape for any LLM call whose output is executed, stored or delivered:

1. **Author** (LLM) drafts.
2. **Deterministic check** confirms it, or sends it to the reviewer with its findings.
3. **Reviewer** (LLM) confirms, or returns it to the author **with a reason**. No silent rejection, no third exit.
4. **Author** revises from the finding. The revision is a new write: it goes through the check again — what it *added*, not only what it kept.
5. **Human:** when the loop runs out of rounds without confirmation, the question goes to the person, with the concrete alternatives.

Where a use needs "do not execute", that is the author withdrawing after the finding, or the person's answer in step 5. This rules out a check that silently drops or repairs output with only a log line, a last rewrite that ships unreviewed, and an exhausted loop that ships anyway. It does not apply to a call that is itself a judge or reviewer, or to classification with no checkable ground truth — say so explicitly instead of bending the pattern.

### Machine hygiene

- **Check free memory before every memory-heavy step** (browser runs, end-to-end suites, production builds, dev servers, container stacks, the full test suite, corpus replays, parallel leads). Use the thresholds in the profile's `machine.notes`. Short: stop what is idle (yours), read again, and if still short tell the decider instead of starting.
- **Clean up everything you started, by the PID you recorded** — never `pkill -f` (peers run identical commands). Close browsers, stop scratch stacks and background tasks, remove your temp residue once nothing uses it (`lsof +D <dir>`); then prove it (`pgrep -u $USER -fa '<pattern>'`, `docker ps`) or name what you kept running and why.
- **No package installs or large data in the scratch directory; never start dev servers as background tasks** — they outlive the session and hold memory.
- **Subagents don't inherit this.** Put the first two bullets into every brief that allows a heavy step.

### Communication and boundaries

- **Bugs are not about blame.** Never argue a bug predates the session; use attribution only to find the fix layer. Lead with the fix.
- **Flag design deviations explicitly:** what diverged from the agreed design, why, and the choice (A/B). Never let the latest scoping silently replace an earlier agreement.
- **Synthetic test data is the default.** Real personal data only when the decider asks for it in the current session, and never into a test, an issue or a fixture. Design test cases so the expected outcome is a pass — then a "no" is always actionable.
- **Docs outside git (`docs.in_git: no`): saving is persistence.** There is no undo and no diff: restructuring or deleting needs the decider's per-action approval, and before any *programmatic* rewrite of a file (a script, a regex pass, a generated overwrite) copy it to scratch first. An anchored edit of a file you have read is fine; a whole-file rewrite is not.
- **The runs folder is short-term memory.** Run residue (reports, screenshots, transcripts, prompts) goes to `docs.runs_dir/<cycle>/<work-package>/` and is deleted when the release cycle ships. Nothing may live *only* there: findings → PR body or collector line, decisions → decision log, learnings → a skill or instructions file, reusable data → test fixtures.
- **Releases have two stop points.** You write the changelog, bump versions, commit and push — then **stop and report**. Tag only when `release.tagger` says so in words, in the current session; a green gate or "cut the release" is not that word. **Why:** acceptance attaches to the tag; a tag ahead of acceptance spends a version number on a build that may fail. After the tag: release notes and assets, then stop again — publishing is the decider's act.
- **Production is read-only by default** (`env.off_limits`). Every change there needs fresh, per-action approval.
- **"Walk me through the open decisions" is a guided walk-through, not a report.** Gather the items, verify the premise each rests on, then ask in rounds of four, ordered by consequence — recommended option first, each option labelled by what the system will *do* and what it costs; a last round turns rulings into work (release mode, re-homing, execution scope). Write the numbered rulings down **before** executing them; they become the leads' brief (`orchestration`). A deferral gets a price, or it will be overridden.
- **When unsure, ask or flag — don't improvise.** An open question costs a sentence; a silently guessed decision costs a redo and trust.

## Where outputs go (with general process skills)

| General process step | Output in a Meisterbrief project |
|---|---|
| A design doc from brainstorming | The project's product docs that are `used` (journeys, tracker, epic spec) — not a new file in a generic folder. Scope filter: the persona roster and the current cycle's theme |
| A load-bearing choice during design | `architecture` triage before the design is final |
| An implementation plan | The epic spec (`artefacts.epics`) when epics are used |
| Executing a plan | Flip story status as tasks land; stop if an undocumented architectural fork appears |
| Verification before completion | Adds (for artefacts in use): no architecture boundary crossed without a decision amendment; every acceptance criterion provably met; journey ↔ tracker ↔ epic spec ↔ decisions aligned |

## Red flags — invoke immediately

| Trigger | Go to |
|---|---|
| `PROJECT.md` missing → `setup`; a value you need is `—` → ask the decider, write the answer in | `setup` / the decider |
| Editing the decision log, architecture doc or risk analysis | `architecture` — verify building-block and runtime claims against code, config or the journey, never the existing prose |
| Just changed a building block or landed a decision, risk analysis not checked | `architecture` |
| Just changed a journey step, or shipped what's behind one, its risk analysis not checked | `product-artefacts` |
| A test batch produced a cluster of findings against one component or step | Both — occurrence evidence: re-score the rows, then file |
| An epic task's "do not change X" boundary is unattributed | `architecture` — cite the decision that sets it |
| Wrapping up a docs session | Both — journey ↔ tracker ↔ epic spec ↔ decisions aligned; architecture claims still match the code |
| A story's criteria cite a decision record that doesn't exist | `architecture` |
| Editing personas, journeys, epic specs or the tracker | `product-artefacts`; parse a CSV tracker with a real CSV parser, never line tools |
| About to add a guard, filter, dedup or repair pass because "the model did X" | Stop — `prompt-first` |
| A generated artefact is wrong (dropped fact, duplicate, inflated claim, wrong language) | `prompt-first` |
| A prompt is large, has a one-rule-per-incident history, or sub-rules (`3a`, `7b`) | `prompt-first` — contradiction sweep, prompt-health numbers |
| Adding an LLM call, a check on LLM output or a review loop | *Reviewed LLM calls* above, then `prompt-first` |
| About to open an issue for a finding | `issue-tiers` — it may be a PR-body note or a collector line |
| Three or more independent packages to build | `orchestration` |
| Walking the product through a browser | `journey-walkthrough` |
| A full test run produced a deliverable | The run is incomplete until its review (e.g. the blind panel) is in — `journey-walkthrough` |
| About to open a PR without the adversarial pass (epic or feature) | Stop — pipeline step 3 |
| About to reset or stop the shared test instance | Check it is idle first |
| A test on the shared instance just ended | Stop it |
| About to run pre-release checks, bump versions or write a changelog entry | `release-check` |
| About to `git tag` without the tagger's word this session | Stop — Communication → Releases |
| About to publish or schedule anything public | `public-content` |
| About to open a second PR, or a subagent about to push | Stop — one branch, one PR |
| About to `git add -A` | Stop — stage explicit paths |
| About to claim "fixed" on a backend-port call, an accessibility snapshot or a partial test run | Stop — *Verification* |
| About to start a browser run, build, stack, full suite or parallel leads | Check memory first; clean up by PID afterwards |

## When not to use

- Pure infrastructure or CI work with no user-facing or architectural change: general process skills only.
- A tactical fix that changes no documented behaviour and crosses no decision boundary.

## Maintaining the skillset

Adding a skill: put it in `skills/<name>/SKILL.md`, add a row to the skill index and its triggers to the red-flags table, and extend *Where outputs go* if it redirects a general skill's output. This skill is the only place routing lives; sub-skills don't repeat it.
