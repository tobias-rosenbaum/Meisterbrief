---
name: journey-walkthrough
description: Use when walking a persona's journey end to end through the running app (browser automation or an agent channel), when preparing a clean test environment for such a run (resetting the database, switching off a stub provider, an upload that parses to the same fake person every time), when running or debugging the automated end-to-end suites locally before a push or when CI's end-to-end job hangs, and when judging the experience of a new feature or large change — whether a UI is intuitive, whether generated content fits the user — or writing an experience report.
license: MIT
---

# Journey walkthrough — drive the real thing, judge it as a user

## Overview

Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`); if missing, run the `setup` skill. The environment comes from `env.*`: start and stop commands, **where agents may test** (`env.agent_test_allowed`) and **what they never touch** (`env.off_limits`). Journeys come from `artefacts.journeys` (with `used: no`, walk the stories' acceptance criteria instead). Items marked *(LLM)* apply only when `project.uses_llm` is yes.

Drive a **persona journey** end to end through the running stack, as a human tester would. Two phases, always in order: **(1) prepare a clean environment**, then **(2) translate the journey into actions**. The skill is journey-agnostic: Phase 1 is fixed; Phase 2 teaches how to map *whatever* journey you're handed onto the UI you find. A folder of inputs the user points at is the journey's input set — read it before acting.

## Phase 1 — a clean environment

### Pre-flight, in this order
0. **Memory budget.** Enough free memory for the stack and a browser; below it, stop what is idle first (finished scratch stacks, test instances with no test) or tell the decider.
1. **Not on a stub** *(LLM)*: the provider setting is a real provider for a real journey (the stub trap below).
2. **Reset the database and apply the environment** (sequence below). Editing an env file alone changes nothing in running containers.
3. **Health** answers 200 and the log shows migrations applied and startup complete.
4. **The model resolves** *(LLM)*: one real call returns text. A wrong model id fails *every* call; provider ids differ between gateways and vendor APIs.
5. **Credit is live** *(LLM)*: same call. If a step later seems absurdly slow or stalls, grep the backend log for payment errors (HTTP 402) *before* theorising — a drained balance masquerades as latency.
6. **The first real output is real** — e.g. an uploaded document parses to the name actually on it. Only now is the environment confirmed.

### Know what code is running
A dev setup that mounts the working tree into containers runs your **uncommitted** edits, with hot reload — no rebuild or commit needed to test a fix. Image names in the container list can mislead you into thinking a published image runs: confirm a specific change is live by grepping for it inside the container. Rebuild only after changing a container definition or dependencies. **Don't replace the compose file list** with a single `-f` override — it drops the base file, and the app crashes while the container shows "up". Read a running stack's file list from its container labels.

### The stub-provider trap *(LLM)* — check it first
If every run produces **the same fixed output** (the same parsed person, the same counts), the backend is on a stub provider that ignores input. A real journey needs a real provider. Switching it is not enough: run the one-call check above to prove the model resolves.

### Reset — and what it destroys
Stop the stack, remove the database volume (stopping alone keeps volumes), start again; the app re-migrates. **Before you drop the volume, ask: does this database hold evidence a prior run still owes** to an issue or a fixture? A correct reset once consumed the only copy of rows a pinning test still needed; recovery worked only because the call log outlives the database. Dump the rows, or at least copy the day's call log, to the runs folder first. The reset is irreversible.

## Phase 2 — translate the journey into actions

1. **Read the journey**: the happy path and the branch under test; note the inputs it expects.
2. **Snapshot → identify → act → snapshot.** Find elements by visible label or role; confirm each result. **Element references regenerate every snapshot** — never reuse a stale one.
3. **Match each step to what is on screen**, not to remembered buttons. Labels may be in another language; the same step may render differently after a UI change.
4. **Stay grounded in the input files.** Free-text answers come *in character* from the actual inputs. Never invent what the persona lacks; answer real gaps honestly — handling them is the system's job.
5. **Verify the artefact at the end**: the download is a valid file with the persona's real content.

### Browser mechanics
- **Clean up every run:** close the browser in a `finally`; kill the driver, browser and any dev server you started **by the PID recorded at start**; stop any scratch stack you started. Then check nothing of yours remains. Peer sessions run browsers too — never kill by pattern.
- A browser tool that won't launch may need a session restart to pick up config. If the tool can't find a browser at all, drive a **browser-automation script** instead (pixel screenshots, then read stored data back).
- **Uploads:** open the file chooser first (click the drop zone), then upload. Paths must be inside the tool's allowed roots — copy fixtures in.
- Many inputs send on Enter (Shift+Enter = newline). Read the hint.
- **Wait tools have a hard internal cap.** For multi-minute steps, poll the stored status in one shell loop instead of browser round-trips — with the **exact terminal status names** (a poll waiting for `done` spun until timeout on a job whose success status was `ready`). If no work row appears, snapshot the UI before blaming the backend: a pre-step may be gating the button.
- **Controlled inputs** need a real input event, not a value set by script. **A save that opens a dialog hasn't saved** until the dialog is answered.

### Ground truth
- **Verify content in storage, not in the UI.** Stored records are stricter and faster than reading a rendered preview.
- **The call log outlives the database** *(LLM)*. It holds every call's full prompt and response. Grep for the failing token, find the exact pair, and **replay that prompt verbatim** to verify a prompt-side fix. Logs may cap field length: anything appended at the end of a capped prompt is gone, so prove a mechanism fired from runtime log lines. A prompt at the cap is itself a finding.
- **Outputs must be real, not stubs:** the parsed name matches the input; analysis traces to the actual input, not generic text; generated content traces to the source **or** to an answer you gave — spot-check anything that doesn't.

### Verification rules — which signal may back which claim
The router's verification table (`using-meisterbrief`) is the always-loaded gate; **this section owns the operational detail**. A new incident lands here first, then the router row is updated to match.
- **A user-facing fix is verified only through the real user path** — the actual button, through the real proxy. A direct backend call bypasses the layer where timeouts, 502s and streaming bugs live (a fix "confirmed" that way 502'd on the real path) — fine for pure logic checks, never for a journey verdict.
- **Styling, layout, modal and colour claims need a real screenshot.** Read the pixels. An accessibility snapshot has text and structure but **no CSS** — a fully transparent modal passes it.
- **Content claims** (language, dates, truthfulness) are checked in storage.
- **Latency claims** need the payment-error check first *(LLM)*.
- **An agent channel is part of the gate** when the change touches what it reaches: (1) the scripted agent tier; (2) *(LLM)* a live real-provider probe over the channel with a **trap input** built to tempt the failure, asserting the invariants; (3) **diff the drafted output in the call log against what was delivered** — the only signal that catches a deterministic filter silently over- or under-dropping. **Normalise unicode punctuation before any marker or substring match over LLM output** (typographic apostrophes defeated an ASCII marker list).
- **Blind usability probe** for agent-facing changes: a fresh agent that knows only the channel's guide and tool descriptions drives one synthetic case to the end, with a mandatory friction log; its output then goes to the panel. It shows where the guide is silent (failure paths especially) and whether the product's own signals steer an agent right. Verify every friction row against storage before writing it down — the agent's counts drift.

### Read the controls' own reports
Where a control persists a report of whether it ran (a critic, a reviewer, a validator), **read it on every full run as a named step** and record ran / reason / what it flagged. A control once logged honestly that it had *not* run, because its input was missing — and nobody read it until days later. An unread honest log is not detection; "did not run" on a run where its input exists is a finding.

## The blind panel (optional quality gate)

Process checks end at "output produced and honest"; they never ask the question the product exists for. If `release.acceptance_tier` names a panel (e.g. *would this earn an interview, pass review, satisfy the customer?*), **every full run that produces the deliverable ends with a blind panel of domain reviewers.** Ending at "generated" without it is an incomplete run.

- Two or more reviewers on `agents.judgment_tier`, launched in parallel, **blind**: they judge "an incoming submission", never told a tool made it. Pick roles that see different things (a fast screener with a checklist; the skeptical person who would live with the result).
- Each gets the real inputs, the rendered output, the context, and a **fixed output contract**: **DECISION** (yes/no) · **REASONING** (3–5 factors citing lines) · **CHECKLIST** (each hard requirement → met / partial / not met / unclear, with evidence) · **RISK** · **IMPRESSION** (evasive / inflated / honest) · **WHAT WOULD CHANGE MY MIND** (one realistic change — framing or content, never invented substance).
- Match reviewers to the target market's conventions.
- **Separate fit-rejections from quality-rejections.** A quality "no" (the evidence exists, the output buries it) is a finding; a fit "no" on a canonical case means the run drifted.

**Canonical cases** make the panel comparable: a small family spanning domains, each with designed inputs, off-input material the tester may answer from (and nothing else), at least one honest denial and one over-claim trap, and an expected outcome. **After every run, diff the trace against the case's designed shape** — a designed gap that never fired is a finding even when the panel says yes. The panel measures the output; the designed-shape diff measures the pipeline.

## Confirmatory vs exploratory — say which you run

| | Track 1 — confirmatory | Track 2 — exploratory |
|---|---|---|
| Question | Does the contract still hold? | Is this the *right* thing, and does it *feel* right? |
| When | routine change, bug fix, known path | **new feature, new entry point, large change** |
| Path | the golden journey as written | the journey's *intent*, deliberately off the path |
| Output | pass / fail against criteria | an **experience report** |
| Nature | repeatable, stub-friendly, can gate CI | judgement, real provider, augments CI, never gates |

**Track 2 is required for anything new or large.** Run it like this:
1. **A charter, not a script:** one sentence — surface, persona, what you judge. One per coherent surface; time-box it.
2. **Stay in persona** on real-looking inputs; note confusion, hesitation, mistrust, delight, and *where* friction spikes.
3. **Both lenses at every meaningful surface.** **A — off path:** will the user know what to do, see the control, understand the response? Then diverge: abandon and resume later · back / refresh / re-navigate · stop early · steps out of order · re-enter a finished step · weird-but-valid input (empty, huge, wrong language, wrong file type). Does the app land somewhere sensible, or redo / lose / expose state? **B — empathy:** did I understand what's asked and why? Too much or too little information? Does this belong on this screen, now? **Does the generated content fit my situation** — read it as the persona, not as "a string that rendered". Confident, or confused?
4. **You may flag design, not just defects.** "Works, but confusing / misplaced / makes no sense for me" is a first-class finding.
5. **Write the experience report.** Severity by user impact, not by whether code threw.

### The experience report
One per session, `<date>-<surface>.md` in the runs folder (`docs.runs_dir`), from `experience-report-template.md`; commit it only if `docs.in_git` is yes. **The runs folder is short-term, so the report is the only home of nothing:** each finding goes to a durable record with its evidence quoted inline (a Bug past the harm bar, otherwise one collector line — `issue-tiers`; no tier system: an issue with the evidence); decisions to the decision log, if used; process learnings to a skill; reusable data to the test fixtures. "See the report §3" dies with the folder.

So keep it **short, verdict first**. Its unique content is the run trace (build, model, inputs), the off-path checklist outcome, panel verdicts verbatim, and the **negative results** nobody files ("X not exercised", "Y inconclusive") — they stop a later run claiming coverage it doesn't have. Findings are a one-line table linking to issues or collector lines, not re-narrated prose that goes stale.

## From findings to a fix batch
1. **Partition findings by touched files, not by topic.** Same files → one agent; disjoint code → parallel agents.
2. **Worktrees and briefs** per `using-meisterbrief` session rules (commit only, never push; the environment boundary). TDD per fix.
3. **Brief the root cause as a hypothesis:** "Pin the actual vector against ground truth (stored rows, logs, the captured prompt) before fixing; if it contradicts the hypothesis, fix the real cause and say so." A disproof is a success — a recon hypothesis once pointed at a no-op fix while the blocker stayed live.
4. **Verify cross-layer seams yourself.** When two agents split a feature across layers, grep **both** branches for the contract before integrating — two individually green branches once wired a button to the wrong endpoint.
5. **Merge into one leading branch;** rebase overlapping branches and re-gate (rebases surface build breakers unit tests miss).
6. **Close with an integrated re-run on the merged tree**, each felt problem confirmed gone against ground truth. Watch interactions: one fix can make another's path unreachable (note it — rare is not broken).

## Automated suites and before you push

The real-provider walk and CI's stub-provider suites exercise **different paths — run both**.
- **Pre-PR adversarial pass:** a fresh-eyes agent, not the implementer, briefed with the spec, on a real provider, chartered to break the change — off-path probing plus the agent channel's **full parameter range** (states the UI clamps away). Findings are fixed and re-gated before the PR. Mandatory for new features and large changes; proportional for small fixes.
- **Run the automated end-to-end suites locally on the stub stack before pushing.** A failure at a round time limit is a **hang**, usually a stub gap, not a clean fail. **Serialise every suite that touches the stack** — a fixture that restarts the stack mid-run produced dozens of false connection failures.
- **Run them against your local code**, not CI's overlay (it runs the *published* image, without your changes or host ports): switch the dev stack to the stub, start it normally, run — then **restore the real provider and recreate**, or the next walk hits the stub trap.
- **Every new LLM chain is registered with the stub provider**, with a regression test that the stub recognises it *(LLM)*. Unit tests can't catch the gap (they usually disable the review layer) — call the owning endpoint on the stub stack before pushing; an unregistered chain turned an endpoint into a 422 on the stub stack with thousands of green unit tests.
- **Never locate UI elements by position** (`.first()`); a new field silently retargets the locator. Add test ids.
- **Know the specs' UI language** and use locale-agnostic selectors.
- **The manual real-provider walk catches wrong-mount** (a component wired where no user reaches it) **and data-starved surfaces** (a pipeline that writes no record).
- **Walk the unhappy paths a change introduces:** force each new state (empty, missing, timeout), drive the real button, confirm a graceful state, restore.
- **Long operations run through the path that owns the task** — not a one-shot tool call whose timeout or exit kills the work mid-flight and leaves it stuck. Capture the driver's stderr: guard-level log lines may come from that process.
- **An agent channel reaches states no click can** — call a tool beyond the UI's floor to force a recovery loop that otherwise never fires, then verify in storage.
- **Commit as you go.** A shared working tree can move HEAD under you; committed work survives. Reading a shared database is fine; don't write to it.

## Common mistakes

| Mistake | Instead |
|---|---|
| Every run outputs the same fake person | On a stub provider — switch and recreate |
| Edited the env file, nothing changed | Recreate the containers |
| Stopped the stack, data still there | Stopping keeps volumes; remove the volume |
| Reset before saving owed evidence | Dump rows / copy the call log first |
| Reused an element reference | Re-snapshot |
| Every LLM call fails *(LLM)* | The model id doesn't resolve |
| Hard-coded click path | Read the current UI |
| Invented answers | Answer only from the inputs |
| Golden path only on a new feature | Track 2 + an experience report |
| Run ended at "generated" | The panel, if the project has one |
| "It rendered" as a content verdict | Read it as the persona |
| Fix verified on the backend port | The real user path |
| Styling verified from an accessibility snapshot | A screenshot |
| "Slow" without a payment check *(LLM)* | Grep for 402 first |
| A recon root cause implemented directly | Pin it against ground truth |
| A subagent's word on the other side of a seam | Grep both branches |
| Pushed without the local end-to-end suites | Run them on the stub stack first |
