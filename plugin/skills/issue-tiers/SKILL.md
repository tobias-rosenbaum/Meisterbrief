---
name: issue-tiers
description: Use when filing, typing, triaging or closing issues; when a finding, review comment or test failure needs a home; when reading what is planned or in progress, adding an idea to the backlog, moving a board card, grounding a public roadmap, converting a backlog idea into an issue, mirroring the board after grooming, filing a build's collector lines, or closing a release cycle's milestone.
license: MIT
---

# Issue tiers — one type per issue, one line per finding

## Overview

Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`); if missing, run the `setup` skill. Fields: `tracker.*`, `vocab.cycle`, `decider.role`, `artefacts.risk_analysis/tracker.used`. With `tracker.board_url: none`, skip board steps: an idea becomes an issue with no milestone, a private one goes to a private repo. Commands assume `tracker.forge: github`; on another forge keep the invariants and translate the commands.

**The tier lives in one place.** Every issue carries **exactly one** tier — Epic, Feature, Bug or Task — and nothing else marks it: no `[bug]` title prefixes, no second label meaning the same. Facet labels (area, persona, channel) stay. **Why:** when the tier lived in several overlapping mechanisms, most issues were evidence bookkeeping rather than chosen work, and a parking lot of a hundred cards nobody could groom.

## The four tiers

| Tier | It is | Predicate — observable, not a judgement | Form |
|---|---|---|---|
| **Epic** | a new feature | has an epic spec, **or** runs the decision chain (changes what a component guarantees) | parent issue; milestone = cycle; its stories are **sub-issues**; closes when they close |
| **Feature** | one unit of new functionality | a story the decider chose — or a feature request not yet scoped (no milestone) | sub-issue of its epic; one work session |
| **Bug** | a defect past the **harm bar** | carries one of `tracker.harm_labels`, **proven**, evidence inline — a suspicion is a collector line | own issue; one work session |
| **Task** | a **collector** | everything else: small improvements, non-harm bugs, cleanups, unfixed review findings, open design questions (`decide:` lines, resolved by a decision or dropped with a reason) | **one per component per cycle** (+ one per component in a parking-lot milestone); body = checklist, **one line per item** |

**Where a finding goes, in this order:**
1. Fixed on the branch → the **PR body** (as citable as an issue).
2. Not fixed → a **collector line**.
3. Past the harm bar → a **Bug**.
4. New functionality → a **Feature**.

A finding never gets its own issue for being interesting. The collector line keeps the evidence; a risk row (if used) cites it as "issue N, line k". An existing small issue is **folded**: append its line, close it as not planned with a pointer comment; reopen only on harm-bar proof.

### Collectors

- One per component in `tracker.components` (keyed to the risk analysis's sections, if one is used, so every line has a row home). Title: `<Component> collector — <cycle>`. Create one only when its first line exists.
- Create it with the cycle's milestone and the Task tier; its body states that the merging PR ticks the line and cites issue and line.
- **Find it by title, never by a remembered number:** `gh issue list --state open --search '"<Component> collector" in:title' --json number,title,milestone`; take the one in the current cycle — zero or two: stop.
- A collector follows the current cycle: when a cycle is inserted, rename and re-home it, don't re-create.
- The merging PR ticks its line. At the release the cycle's collectors close; unticked lines roll into the next cycle's collector or are dropped with a reason.

### Setting the tier

**`tracker.tier_carrier: issue-type`** (organisation repos). The type is set over GraphQL on the issue's **node id** (ids in `tracker.type_ids`; on a 404 re-fetch: `gh api graphql -f query='{organization(login:"<owner>"){issueTypes(first:10){nodes{id name}}}}'`). `gh issue create` has no type flag: create, then set:

```bash
gh api graphql -f query='{repository(owner:"<owner>",name:"<repo>"){issue(number:N){id}}}' --jq .data.repository.issue.id
gh api graphql -f query='mutation{updateIssueIssueType(input:{issueId:"<issue node id>",issueTypeId:"<type id>"}){issue{number issueType{name}}}}'
```

On a board, filter on the native type (`type:"Epic"`); **never add a custom "Type" field** — it drifts from the real one.

**`tracker.tier_carrier: label`** (personal repos). Exactly one of `type:epic`, `type:feature`, `type:bug`, `type:task` (create them once with `gh label create`); lint flags zero or two; boards filter `label:type:epic`:

```bash
gh issue create --title "…" --label type:task
gh issue edit N --add-label type:bug --remove-label type:task
```

**Sub-issues** (both node ids): `gh api graphql -f query="mutation{addSubIssue(input:{issueId:\"<epic node id>\",subIssueId:\"<story node id>\"}){issue{number}}}"`.

## Writing to the forge — the invariants

Every bulk or repeated write (filing collector lines, mirroring a board, a migration) follows these, whatever tool carries it out:

1. **Dry run first:** list every planned write and show it before writing anything.
2. **Match by text, never by position.** Other sessions append to collector bodies between triage and filing.
3. **One claim, exactly one match** — or nothing is written.
4. **Write only where target ≠ actual**, so a re-run is a no-op.
5. **Re-read after writing** and check every planned write landed. An exit code of 0 is not evidence: field edits succeed silently with a wrong option id, and created items can vanish.
6. **A step that cannot read its input fails loudly**, never passes on an empty read.
7. **Check targets before the dry run:** every target exists and is open, milestone, labels and type ids match the profile — else stop.

### Append to or tick a collector

Pull the body, edit the file, push it back — **never retype a body by hand**:

```bash
gh issue view N --json body --jq .body > body.md      # keep a copy as before.md
printf -- '- [ ] %s\n' "<what · evidence link · risk row if used>" >> body.md
gh issue edit N --body-file body.md
gh issue view N --json body --jq .body | diff - body.md && echo "re-read matches"
```

Filing a build's lines after its merge: **one collector at a time.** Tick each line the merged PR claims done (matched by its text, marked with the PR); a line only partly fixed is annotated with the PR and stays unticked; append the new lines under a dated heading naming the build and PR, push, re-read. Skip lines already present or already ticked.

## The board

Optional (`tracker.board_url`). One board spans all areas. A new idea is a draft by default. Two card kinds:
- **Drafts** live only on the board — the backlog and parking lot. They keep uncertain, private, security and business ideas **out of a public repo**.
- **Issues** — a draft promoted when work starts, in the repo its area belongs to. Convert only what you'll build; set milestone and tier, then delete the draft.

Milestone due date = the cycle's end. A board-level iteration field would duplicate the milestone; leave it unused.

**Rules that cost real runs:**
- **Listings truncate silently at their limit.** If the count equals the limit, raise it and re-run; an empty result is evidence of absence only below the limit.
- **Big listings burn the API budget.** Pull the listing once per session into a file and read ids from it; check the rate-limit budget before a bulk pass; when rate-limited, look up single cards through their issue instead. On a 403, check the token before retrying (an invalid token drops to the unauthenticated limit). Never poll.
- **Field edits take the item id; title/body edits on a draft take the draft's content id.** A wrong id kind fails with a usage message that looks like a flag error.
- **Don't script edits to a single-select field's options** — option ids regenerate and existing cards can lose their value. Add options in the UI.
- **Re-fetch field ids on a 404** rather than trusting a stored list.
- **A headless shell may not reach the OS keyring**: use a token file the decider provides (with the `project` scope), and ask them to re-export it when it goes stale. Never print a token.
- **Public roadmap from the public area only** — filter the board; private areas aren't public roadmap.

### Mirror pass — board ↔ repo after grooming

Issues and cards drift once only one side is sorted. The mirror is mechanical; the **repo state is ground truth**, never the card:
- closed issue → **Done** · open and in the current cycle's milestone → **Ready** · open otherwise → **Backlog** · area from the repo (or the board's equivalent fields).
- **The current cycle is a parameter of every run**, never written into a script (a hard-coded cycle mirrored everything to Backlog after a cycle change).
- Apply the six invariants; end with one fresh listing that checks every planned write.
- **Drafts are not touched mechanically.** Mark one Done only with evidence in the tree or product; archive (reversibly) drafts that an issue duplicates; list unverifiable ones for the decider.
- **Tier lint:** every open issue has exactly one tier. Set a missing one by its predicate and verify, or list it for the decider — never set one blind.

**Bulk creates** are idempotent on title (fetch existing titles, skip matches), and the result is counted in one fresh listing afterwards; re-run for the gap.

## Board vs tracker

If both exist, the board and the story tracker (`product-artefacts`) are complementary. The board says *what's planned and where it sits*; the tracker says *what "done" means*. A card that becomes feature work gets a story row; reference the story ID on the card, never restate its criteria.

## Closing a cycle

Rolling lines copies them; it does not close the source collector. And a fix PR that names an issue without a closing keyword leaves it open. So:
1. Close each source collector with a pointer comment to its successor.
2. Close every remaining issue with its PR or tag evidence.
3. Read the milestone's open-issue count. It must be 0.
4. Only then close the milestone.

## Common mistakes

| Mistake | Instead |
|---|---|
| A backlog idea filed as a public issue | A draft; convert when work starts |
| A private or security idea in a public repo | A draft, or the private repo |
| A review finding as its own issue | PR body if fixed; else one collector line; own issue only past the harm bar |
| Tier as a title prefix or a second label | The tier carrier only |
| "Done" because the edit exited 0 | Re-read and compare |
| "Not on the board" from an empty listing | Check the count against the limit first |
| Criteria copied onto a card | Reference the story ID |
| Collector found by a remembered number | Find it by title |
| Milestone closed after rolling its collectors | Close sources and leftovers first; open issues = 0 |
