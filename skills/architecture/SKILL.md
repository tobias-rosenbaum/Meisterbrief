---
name: architecture
description: Use when creating, amending or superseding a decision record (ADR), updating the architecture doc (arc42) or the risk analysis (FMEA), or when a story or task is about to make a load-bearing technical choice — storage model, framework swap, security boundary, public API surface, build or deploy topology. Also for "is there a decision for X?", "should this be a decision record?", and any architecture question asked before implementation.
license: MIT
---

# Architecture — decide before you build

## Overview

Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`). If it is missing, stop and run the `setup` skill. Use its paths and names for the three artefacts below; a link marked `used: no` drops out of the chain silently.

Up to four documents move together:

| Document | Profile field | Default form | Unit |
|---|---|---|---|
| **Decision log** | `artefacts.decision_log` | ADRs: Context · Decision · Consequences | one decision |
| **Architecture doc** | `artefacts.architecture_doc` | arc42: building blocks, runtime views, decision index | one component |
| **Risk analysis** | `artefacts.risk_analysis` | design FMEA: failure mode · cause · control · S/O/D | one component (or seam) |
| **Public digest** | `artefacts.public_digest` (docs private, a repo public) | a condensed public retelling | — |

**Core rule:** an architecture change is finished only when the decision index and the affected building block are updated, the risk analysis (if used) is re-checked, and the public digest (if any) is reconciled — **all in the same change, all before code.** Otherwise the index drifts and nobody finds the decision, the risk analysis describes a system that no longer exists, or the public repo diverges from the private source.

**Reconcile the digest by default.** Assume a change *is* publicly visible unless it is genuinely internal or limited to a private edition — and when you leave the digest untouched, say which of those it is. **Why:** a narrow "only if it changes the public picture" bar lets a digest fall behind for months.

## The chain — decision → architecture doc → risk analysis → *then* code

An ordering, not a checklist. Each link changes what the next one says.

```
0. lint          the log's structure + the scope of every decision you cite → about to inherit another scope's constraint?
1. decision      what changed?
2. arch doc      building block + runtime view → does the design still describe the system?
3. risk analysis rows for that component      → does the analysis still describe the design?
4. code          only now
```

- **Decision → architecture doc.** Writing the building block is where you learn whether the decision is *true*: stating per component what it does and guarantees exposes contradictions that read fine as prose.
- **Architecture doc → risk analysis.** The risk analysis's basis *is* the architecture doc plus the decisions; change one and the other is stale. The arrow also runs back: scoring a failure mode forces you to find the **control in code**, and controls described in the architecture doc regularly turn out not to exist. Budget for going back a step.
- **Risk analysis → code.** Scores say what to build *first*. Remediation order follows severity, occurrence and detection — not which fix looked easiest.

**No code until the last link in use is done** (step 3, or step 2 without a risk analysis). Steps 2–3 routinely surface adjacent writers, absent controls and mis-scoped guarantees that turn a two-line fix into a different fix — or show the reported root cause was wrong. **The chain applies to amendments too:** an amendment that changes what a component guarantees changes its risk rows exactly as much as a new decision.

### Refute before you propagate

The chain **multiplies** a claim: one finding ends up in the decision, the building block, the index, the changelog, several risk rows and the digest. A wrong claim costs that many corrections, and a *subtly* wrong one survives in the copy you forget. So run the adversarial pass **before step 2**: dispatch 2–3 judgment-tier subagents (never a model in `agents.never`; read-only; environment scope stated) briefed to *refute* — one checks every table cell against the code, one attacks the findings, one attacks the decision itself. A disproof is a success.

- **An enforcement mechanism that a change in call syntax defeats is not enforcement.** Prefer attribute- or schema-level guards over source-pattern greps: a regex sees one spelling, a descriptor sees every write.
- **Pre-check absence claims** ("nothing warns", "no writer does X"): grep for the *presence* first.
- **Pre-check causal claims** ("therefore invisible to the monitor"): open the consumer and confirm it consumes what you think. A real defect with an invented consequence is harder to spot than a fabrication.

### When the doc needs a shape change, not a text change

If a section describes **N similar-but-not-identical implementations of one responsibility** (several write paths, validators, renderers, intake routes), render it as a **matrix**: rows = implementations, columns = the invariants each should honour, cells = holds / doesn't / n/a + module. **Why:** prose can be accurate about each implementation and still make the comparison impossible — it reads as complete and hides exactly the asymmetries you are looking for.

Same for the risk analysis: its unit is a component, so *two correct components disagreeing* has no row shape and never gets asked about. A change about the relationship between N implementations gets a **seam-shaped section**, with a preamble saying why component rows could not hold it.

## When to use / not

**Use:** a load-bearing, hard-to-reverse choice (storage model, framework swap, security or compliance boundary, public API, edition split, deploy topology, licence boundary); amending or superseding a decision; a story's criteria cite a decision that doesn't exist; an epic spec's decision reference would be blank; a refactor that moves a building-block boundary.

**Don't:** tactical details (names, helper placement, log format); bug fixes that change no documented behaviour; test organisation; anything inside one building block with no external consumer.

## The decision log

**Record skeleton:**

```markdown
## Decision <N>: <concise title>
Date: <date> · Status: Accepted · Scope: <only if the project has editions or scopes>

### Context
<forces: constraint, pain point, prior choice under revision, regulation>

### Decision
<the choice, numbered clauses; name the library, schema, endpoint, threshold>

### Consequences
- Positive: …
- Negative: …   (always at least one — that is where reviewers find blind spots)
- Infrastructure / compliance / cost: … (when relevant)
```

**Numbering:** strictly monotonic, read from the headers (max + 1). Never reuse a withdrawn number — gaps stay gaps.

**Status:** `Proposed` (drafted, not committed to) · `Accepted` (in force) · `Amended (<date>)` (extended; add an *Amendments* section, never rewrite the Decision) · `Superseded by <N>` (keep the body, link forward) · `Deprecated` (component gone, no replacement).

**Scope markers — only when the project has editions or scopes** (e.g. an open core and a hosted edition): every record carries exactly **one** scope marker from a fixed taxonomy (e.g. *core · hosted · both · seam*, where *seam* = the decision *is* the boundary mechanism). Then "which decisions belong in the public repo" is one grep. **Cross-scope rule:** a record of the public or narrower scope (e.g. core) must not derive a binding constraint from a private or hosted-scope record — if it does, the constraint is really *both*/*seam*, or the citation is wrong. (The hosted scope building on core is normal.) **Why:** a hosted-only constraint (e.g. a data-residency promise) quoted without its qualifier spreads into core decisions and public docs as a promise the code never implements.

### Lint the decision log (step 0)

Run before writing a new decision, with whatever the machine has (`grep`, a throwaway script):

1. **The file must be read, or the lint fails loudly.** Take the path as a required input; a missing or unreadable file, or one with zero records, is a failure, never a pass. **Why:** when the docs live outside the repo, no CI can see them — a test that skips when the file is missing is a pin, not a gate: green forever because it never runs.
2. **Hard checks** (always fix): every record has exactly one scope marker; its first token is in the taxonomy. Ignore inline code spans when counting markers — a record that quotes its own marker is not two markers.
3. **Advisory checks** (report, a person decides): cross-scope citations; core records quoting scope-limited prose without its qualifier. Citations under *Alternatives / Rejected / Considered / Cross-references / Amendments* argue or point; they don't bind — exclude them. The rest still has designed false positives.
4. **A matcher sees only the fields it touches.** Drift that travels as prose ("the residency goal") is invisible to a number matcher — a new class of drift needs a new matcher.

## The architecture doc

| Part | Moves when |
|---|---|
| Changelog at the top | every decision added or amended (one versioned bullet) |
| Building blocks | a decision adds, removes or constrains a component's capabilities |
| Runtime views | call order or who-calls-whom changes |
| Testing strategy | the decision changes how something is tested |
| **Decision index** | every decision: number, title, status, one-line summary — this is what agents grep for "is there a decision for X?" |

### Keep it grounded

The doc's prose is **not authoritative for implementation facts.** When you touch a building block or runtime view, verify each claim against its **governing source** — the compose file for topology, the router or tool server for endpoints and signatures, the legal register for erasure order, the code for scoring logic — and open that source in the same edit. Placeholder phrases ("remains largely the same", "same as before") are drift smells: replace them by reading the source. A changelog bullet proves a section was right *once*. A disagreement you don't fix now becomes an explicit open question in the doc, never a silent contradiction.

## The public digest (only when docs are private and a repo is public)

A condensed retelling for contributors — the private docs are never committed, so it is the only architecture reference they ever see. **Include:** decision numbers and titles a reader sees cited in code or the agent primer, public-edition decisions, data model, provider abstractions, public API, the boundary to any private edition *as seen from the public side*, and the plain-language *why*. **Exclude:** private-edition internals beyond a one-line row, any path into the private docs, withdrawn decisions, process mechanics, persona and journey detail. Paraphrase; never paste private prose.

## The risk analysis moves with the design

**If a risk analysis is used: whenever a building block or a decision changes what a component does, check it in the same change**, and state which of three outcomes applies:

| Situation | Do |
|---|---|
| Rows exist and the change alters a failure mode, cause or control | Update them; credit a new control, remove a dropped one; re-score if severity/occurrence/detection move |
| The component has **no** rows | A finding, not a gap to skip: add rows by guideword walk, or record the hole explicitly |
| The change is invisible to failure behaviour | Write "risk analysis checked, no row affected" |

- **A new building block always gets a guideword walk:** fails entirely · wrong result · partial result · slow · silent corruption · user misunderstands · user abandons · external dependency fails · input missing. Propose rows with scores; the decider challenges them. **Why:** a component missing from the architecture doc is missing from the risk analysis, so its control is never specified — one large LLM surface grew a single reviewer prompt that collected a rule per incident until its rules contradicted each other.
- **Occurrence evidence is a trigger.** A bug batch clustered on one component re-opens its rows; don't just file the issues.
- **The row is the scope authority for a fix, not the issue text** — whenever a row cites the bug, or the fix will be credited in a row. Read the row's failure-mode and cause cells and enumerate what they name; anything named and outside your scope is in the fix or an explicit carve-out. Build the accompanying gate for the row's *shape*, not your fix's — including siblings of a different shape (a gate for list-shaped sections misses the object-shaped one). **Why:** an issue is written from one observation, the row from the failure mode — a fix scoped to the issue credited a row while part of its wording still failed.
- **System and journey analyses are siblings** (if `artefacts.journeys` is used). A control the user can see, is told about or attests to has a row in both; open the journey's analysis in the same pass (`product-artefacts`).

### Credits need evidence

- **Never credit a control you have not seen implemented.** Grep the call sites. Code comments and doc prose lie: documented "reapers" and TTLs have turned out never to exist.
- **Same-session credit rule:** a document may not credit a mechanism in the session it is introduced unless a real run has exercised it. Until then write "scoped, not yet exercised". **Why:** the author of a change is most confident and least evidenced right after writing it — credits written that way have been withdrawn within hours.
- **A list that grows per incident drifts by construction** (a chain of passes, a controls cell): re-read it from the code each pass; never amend it incrementally.
- **A justification can go stale before the thing it justifies.** A deferral that rests on another mechanism inherits its fate — if that mechanism is reverted, say the deferral is void.
- **A cause cell is a credit too.** Never write it from a hypothesis ("model variance" from two repeats). Until the falsifying replay has run (`prompt-first`, evidence step), it reads "cause under replay — candidates: …" and the action cell names the replay.

## Editing these documents: verify the structure, never the diff

They are large ordered structures edited by anchored inserts, and **an anchored insert lands relative to the anchor, not where you meant** — a new section between two old ones in the wrong order, two step 6s, risk rows mid-table. All invisible in the diff. After every insert, check the whole structure:

- section and subsection numbers ascend (`grep -n '^## [0-9]'`, `grep -n '^### 6\.'`);
- record count equals header count;
- risk row IDs ascend with no duplicates (`grep -o '^| <prefix>[A-Z]*\.[0-9]*' | uniq -c`) and every row has the header's column count;
- **score transcription — after every insert and every score approval:** write the approval at the *end* of the row's status cell (it is chronological; the last marker wins); then check the numeric cells equal that last marker, and the doc header's version equals the newest changelog entry. Expected false positives: markdown bold in a cell, and a quoted score that belongs to a superseding row. Report the sweep's result even when clean ("16 rows carry a marker, 1 disagreed") — an unreported clean sweep reads as a sweep never run.

Traps: **a literal `|` inside a table cell adds a column** — prose the command or escape it. **Cross-references make misordering look like a duplicate** — check IDs with `uniq -c` before believing a duplicate report, including your own.

## Recipes

### 1 — Add a decision
1. Confirm it is warranted (*When to use*, Recipe 5). If unsure, write a one-sentence problem statement and ask.
2. Lint (step 0). Take the next number from the headers.
3. Draft it from the skeleton — concrete Decision, honest Negatives.
4. Architecture doc (if used): add the index entry (**read the last existing entry first** and copy its exact format; anchor by position, not a string that occurs many times), a changelog bullet with a version bump, and the building-block edit — the block cites the decision that constrains it. After any numbered insert, re-check the numbering. A stale section gets **rewritten** to the current behaviour, not deleted.
5. Risk analysis (step 3, if used), with the three-outcome statement.
6. Public digest (if used), or a note naming why it stays untouched.
7. Backlink the triggering artefacts in use (story criteria, epic-spec decision reference; else the task or PR).
8. Save (docs outside git) or commit (docs in git); a public digest in another repo is committed there separately.
9. Only now write code.

### 2 — Amend
Never edit Context or Decision in place — they are history. Add an *Amendments* section (`<date>: what changed and why`), set the status to `Amended (<date>)`, bump the architecture doc and edit the affected block, check the risk analysis if used (the chain is not shorter for amendments), reconcile the digest, then code.

### 3 — Supersede
Write the new decision (Recipe 1, with the risk check if used — a supersede changes guarantees); its Context cites the old one and says which forces changed. Old status → `Superseded by <N>`. The index keeps both, the old summary points forward. Update the digest's blocks for both.

### 4 — Architecture doc only
The doc drifted, the decision didn't: edit the section, bump the patch version (skip for typos), changelog bullet only if a future reader would care.

### 5 — "Should this be a decision?"
**Yes** when: reversing it touches many files or needs a migration; another epic depends on it staying stable; a reader in six months would ask "why this way?"; it has a negative consequence worth writing down. **No** when: invisible outside one module; reversal is a one-line PR; stylistic. **In doubt:** a paragraph in the epic spec (or the task/PR if epics are not used); promote it when a second decision builds on it.

## Definition of done — verify, don't assert

Grep the decision's number in every artefact that is used: the decision log (the record), the architecture doc (index **and** changelog — two hits), the public digest (or a stated reason), the risk analysis (when failure behaviour is touched). A missing hit is unfinished work, not a follow-up. Then by eye:

- [ ] Chain walked in order; no code before step 3; earlier links revisited when a later one changed the plan.
- [ ] Numbering ascends after every insert — including numbered steps you edited.
- [ ] N similar implementations are a matrix.
- [ ] The triggering artefact backlinks the decision.
- [ ] The affected building block changed in the same change and cites the decision.
- [ ] Risk analysis (if used): rows updated, rows added (guideword walk for a new block), or "no row affected".

## Facts inside a decision come from the canonical source

Never write a persona, positioning or taxonomy fact into a decision from memory or from a skill's summary — they drift. Open the canonical doc (persona model, business plan, the code). **Why:** a fresh decision once propagated a persona that had been removed months earlier, copied from a stale summary.

## Integration with `product-artefacts` (for the artefacts in use)

- A story criterion citing a decision must resolve in the log; if not, Recipe 1.
- An epic spec's decision reference is never blank: name the decisions — or pause and ask whether one is needed, then write "none — no architectural decision introduced".
- A "do not change X" boundary in an epic task cites the clause it comes from.
- When the agent-facing tool surface changes, the journey→tool projection (if kept) drifts with it — update it and re-ground tool names against the code.

## Common mistakes

| Mistake | Instead |
|---|---|
| Decision added, index not updated | The index is the discovery surface — same change |
| Rewriting a Decision to "improve" it | Amend or supersede; records are history |
| Status left `Accepted` after a supersede | Update both ends |
| Two records for one decision | Keep the older number; consolidate by supersede |
| No negative consequence | There always is one |
| A tactical choice recorded as a decision | Epic-spec note instead |
| Trusting doc prose or its changelog for an implementation fact | Open the governing source |
| Crediting a control from docs or a code comment | Grep the implementation; refuters for self-written analyses |
| Writing the decision and going straight to code | Steps 2–3 change the plan |
| A new building block and nothing else | Guideword walk (if a risk analysis is used) |
| A bug batch treated as "issues to file" | Occurrence evidence: re-score the rows |
| Raw private prose or private paths in the public digest | Paraphrase; never leak |
| Recording a score approval in the notes only | Update the numeric cells; run the transcription check |
| Verifying an edit by reading its diff | Verify the whole structure |
