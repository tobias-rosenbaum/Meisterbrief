# <Run name> — common brief for every work-package lead (<date>)

> Template. Replace every `<…>`; delete nothing else. Every rule exists because breaking it once cost real work.
> The main session copies this file into the run folder; every lead reads it FIRST.

You are a **work-package lead** building one slice of <the deliverable>. The main session integrates all packages into ONE leading branch and opens ONE PR, and is the only one who talks to the decider (<decider.role>). Read this whole file before doing anything.

## 0. First actions, in order
1. Invoke `using-meisterbrief`, read `PROJECT.md`, then the project's agent instructions (in YOUR worktree).
2. Invoke the skills your package needs: `prompt-first` (any LLM-output defect — before any guard; only if the project uses an LLM), the project's UI-text / translation rules for any user-facing string, `architecture` (decision / architecture doc / risk deltas), `product-artefacts` (tracker / journey deltas), plus TDD, systematic debugging and verification-before-completion.
3. Read your package in `WORK-PACKAGES.md` (same folder) and the issues it names (read-only).

## 1. Where you work — and where you never go
- Your worktree: `<abs path>/wt-<slug>` on branch `<branch>`, cut from `<default>` @ `<sha>`. Work EXCLUSIVELY there; absolute paths (the shell cwd resets). No `.env` — keep it hermetic.
- The main tree and other worktrees are **read-only** for you. Never `git checkout` there.
- **Shared test instance:** <off-limits — not even read-only | granted for: <exact actions>, busy-check before reset/stop, stop it when done>.
- **The dev stack is owned by the main session** and runs the main tree. Read-only requests and reading its logs only; no restarts, provider switches, resets, generations or browser suites against it. Run your own dev server from your worktree on `<port>`, pointed away from the main backend.
- Real personal data is OFF LIMITS. Synthetic data only: <fixture paths>.
- Your scratch folder: `<scratch>/<wp>/` — nowhere else. Your stack name and ports: <…>.

## 2. Git discipline
- **Commit as you go** on your branch only (session limits kill agents mid-call; commits survive). **NEVER push. NEVER open a PR.**
- **NEVER `git add -A` / `git add .`** — stage explicit paths.
- **Commit messages never put an issue number after a closing verb** (fix/close/resolve, any form). Write `#N (scope): …`.
- New source files start with: <licence header, or "none">. In a public repo: never a personal e-mail, never a key; public contact <repo.public_contact>.
- Do not create, edit, comment on or close issues; do not edit the board. Read only.

## 3. Docs
- Canonical docs (<decision log, architecture doc, risk analysis, product specs — only those in use>) are **read-only for you** — several leads run at once, and two writers on one file clobber each other <, and outside git there is no history to recover from>.
- Artefacts with `used: no` in `PROJECT.md`: <list> — no delta for them; write `n/a`.
- Write every delta as a ready-to-integrate file under `<runs dir>/<run>/<wp>/` (`decision-delta.md`, `architecture-delta.md`, `risk-delta.md`, `tracker-delta.md` — only for artefacts in use). **The chain still binds you:** decision → architecture doc → risk text BEFORE code with architectural reach.
- Pre-assigned decision numbers: <WP → number>. Everything else is an amendment (name it). New risk rows: "id assigned at integration".
- Run residue goes to your `<wp>/` folder; a finding must ALSO land in your report.

## 4. Decider questions — route them live, never park them
A decision the decider owns (behaviour a user sees, a deviation from an agreed decision or spec, a trade with a visible cost, a scope cut) is **not a report item**. The moment you see it:
1. Send to the main session: `DECIDER-QUESTION <wp>-<n>: <one-line question>` / `Options: A <what the system does + cost> / B …` / `Recommendation: <X> — <reason>` / `Evidence: <numbers, file:line>` / `Blocked: yes|no — if no: building <X> meanwhile`. First line self-contained.
2. Continue: not blocked → build the recommendation; blocked → another part of your package. End your run ONLY when nothing can proceed without the answer; then your final message IS the block.
3. The ruling arrives as `RULING <wp>-<n>: …`. Apply it; if it reverses work built meanwhile, say so in the report.
Never decide one yourself and write it up afterwards. "The decider is busy" is no reason: send it with `Blocked: no`.

## 5. Subagents and the machine
- Explicit model on EVERY launch: <judgment_tier> for build and judgement work, <mechanical_tier> for sweeps. Never <agents.never>.
- **≤ 2 of your subagents at once.** Check free memory before heavy steps. One browser-launching test process per worktree — a slow or red gate under concurrency is contention until reproduced serially.
- Kill only PIDs you started and recorded; stop your dev server before your final message.
- Subagents inherit nothing: put §1–§4 into their briefs verbatim. Partition by file; same-file work goes to one agent.

## 6. Gates (evidence before claims)
<the exact local gate commands, in CI's shape — every test tree, whole directories not single files, the production build, the end-to-end tier if touched>. Read the exit status you commit on, not a pipe's.
Verification (`using-meisterbrief`, binding): a new guard is proven by **mutation**; a shared helper at N call sites needs **one seam test per call site**; a prompt rule needs a real-provider run with **per-round attribution**; a control "fires" only when shown firing on real captured data at the delivery point; a layout claim needs a **screenshot**. An "isolated green" quotes the test id it ran.

## 7. Real-provider calls (they cost money) — delete if the project uses no LLM
Allowed for replays and measurements, with the key exported for that ONE command; never copy secrets into the worktree; never run tests with a real key. Load every provider flag the stack uses (reasoning on/off!). **Cap: <N> calls per package**; count them. Captured call logs are free evidence — read them first.

## 8. What you deliver
1. Commits on your branch (tests + code + docs), gates green, final commit hash.
2. `<runs dir>/<run>/<wp>/report.md`, sections in this order: **Done / not done per issue** · **Evidence** (commands, numbers, log records, mutation kills) · **Provider calls used** · **PR-body section** (paste-ready; cite the issue and line for each ticked collector line) · **Proposed collector lines** (component + one line each) · **Deltas written** (paths) · **Rulings received and applied** (no "open decisions" section: anything still open was not sent) · **Files touched outside your ownership**. If the write is refused, use a shell heredoc; failing that, return the full text as your final message.
3. A final chat message ≤ 40 lines summarising the same.

Scope is the deliverable: do not narrow it silently, do not widen it. If a part is blocked, finish every other part and say what you left and why. Do not stop because the session is long.
