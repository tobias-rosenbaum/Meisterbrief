---
name: prompt-first
description: Use when an LLM-generated output is wrong — a fact dropped, an item duplicated, a value invented, a claim inflated, the wrong output language, a malformed field — or on any impulse to add a deterministic post-pass, guard, filter, restore, dedup or cap step for LLM output. Also when reviewing an existing repair pass, when a prompt seems too large or self-contradictory, when an LLM loop re-raises the same finding round after round or exhausts its retries, and before implementing any issue whose root cause is "the model did X".
license: MIT
---

# Prompt first

## Overview

Read `PROJECT.md` (root, else `.claude/`); if missing, run `setup`. `agents.*` names the bench model. With `project.uses_llm: no` this skill does not apply.

When an LLM produces wrong output, **the prompt is the first suspect and the default fix site.** A deterministic post-pass is a last resort that must be *earned* by evidence from a real run.

**Why this skill exists:** agents reliably answer a bad output with code that corrects it. **A code fix is verifiable in seconds by a unit test; a prompt fix needs a real-provider run and returns probabilistic evidence.** The verification instinct — right everywhere else — picks the fix it can prove, the test goes green, and nobody reads the prompt. Ten locally correct passes turn a reviewed document into one assembled by passes nothing reviews.

## The chain — prompt → schema → fate → contradictions → evidence → *then* code

No editor on a post-pass until steps 1–4 are done.

```
1.  prompt          does any rule actually ASK for this behaviour?
2.  schema          CAN the model even emit it?          (highest yield)
2b. fate            does anything ACT on what it emits?  (cheapest)
3.  contradictions  read system + assembled user prompt as one document
4.  evidence        a real-provider run on the captured failing input
5.  code            only for what survived step 4
```

## Step 1 — Triage: does the prompt ask?

Open the prompt the code actually sends and classify. Exactly four answers:

| | Finding | Fix site |
|---|---|---|
| **A** | Never asked, and **impossible**: the field isn't in the prompt's output schema | Schema / prompt. Not a model failure — no guard |
| **B** | Never asked, but possible: no rule mentions it | Write the rule. If code already repairs it, that code compensates for a missing sentence — write it, then measure whether the code still changes anything |
| **C** | Asked clearly; the model still fails on a real run | A deterministic guard — **earned** |
| **D** | Caused by a *later* LLM pass damaging the first one's correct output | The downstream prompt. Never guard at the end for damage done in the middle |

**Only C justifies new deterministic code.** If you cannot name the category, you haven't done step 1. In one audit of a writer's eleven repair passes, exactly one was earned.

**The narrower-rule check separates B from C.** The failing surface form rarely matches an earlier rule's wording, so grepping the *symptom* finds nothing and the defect reads as "never asked". Grep the **category** ("duplicate", "one entry", "never list", "acronym", "exactly once") and read the neighbouring rules in full. A narrower rule that exists **and was violated** makes it C from the first minute. Widening it is wrong twice: it buys no compliance, and it spends prompt budget. **Why:** a widened rule once reached the model verbatim and was violated in round one on its own examples — the original rule already covered the case.

**When it is C, first ask whether the judgement already exists elsewhere.** Another call may already compute it (a clustering, a classification) and be discarded before the writer runs. Supplying that computed **fact** and leaving the **judgement** to the model beats both a guard and a louder rule.

**Category B is the expensive one** — a specification gap that looks like a model failure. Tell: a post-pass citing an issue, repairing a behaviour no rule mentions. Each is one sentence of prompt; each became a function.

## Step 2 — Schema check (30 seconds)

**The output schema inside the prompt is a harder constraint than any rule.** Diff the fields the prompt's schema asks for against the data model's. Every field in the model but not in the prompt schema is injected by code by necessity — legitimate, but then the question is "should the model be asked for this at all?", never "why did it miss it?".

Inverse failure: the model already carries the fact *in prose* (the only channel it had), and a deterministic channel is added for the same fact — duplication on the page. Before adding a field or an injecting pass, **check whether the model already delivers the fact somewhere.**

## Step 2b — Trace the output's fate

For every field the schema requests, **name the consumer that acts on it.** A field nothing acts on is answered correctly into a void, and every defect downstream looks like a model failure. This class is invisible to steps 1–3, and survives step 4: replaying one call shows a *correct* response — **the defect lives between two calls.** Example: a reviewer's enumerated findings never reach the corrector, so the loop re-litigates the same facts until its retries run out.

**Partial consumption reads as consumption.** A logger, a metric, a normaliser and a debug dump all match a grep for the field; none of them is a reader. Three questions:

1. Which line *changes behaviour* because of this field?
2. Is that the consumer the defect is about?
3. If the field vanished, what would break? "A log line" means it is decoration.

## Step 3 — Contradiction sweep

Read the prompt as one document — **system prompt and the user prompt assembled for a real input**, never the system constant alone. Six patterns:

1. **System vs user.** The system prompt forbids what the user prompt requests on every call (e.g. "never disclose gaps" vs an appended "list critical gaps").
2. **One rule states its own negation** ("translate phrases" … "never translate labels"). Examples can't repair it.
3. **A tension patched far from where it starts** ("strong verbs" in rule 1, "don't upgrade verbs" in rule 8). Distance costs attention.
4. **A folded input block carries another audience's imperative.** A writer's "REQUIRED — reproduce word for word" folded into a review loop reaches the corrector, which obeys it over the reviewer's feedback. Descriptive blocks fold safely; a commanding one needs an audience variant.
5. **One rule per incident.** A version header whose entries are issue references plus appended rules, sub-rules (`3a`, `7b`), a stale version marker: the prompt was never re-read as a whole.
6. **The rendered input carries a field the rules give meaning to.** "An `id` means an existing entity" + new entries rendered with fresh ids = new items treated as existing. List every input field a rule names; strip or re-view them **at the builder**, so no caller bypasses it. The input view is part of the prompt.

**Prompt-health numbers:** a writer prompt larger than its reviewer's is a smell; split size into rules vs schema; rules also compete with the user prompt's data volume.

## Step 4 — Evidence before code (and before deletion)

**A prompt change is evidenced by a real-provider run, never by CI.** Mocked providers can't validate it.

- **Replay instead of guessing.** Find the failing exchange in the project's LLM call log (system + prompt + response), replay the verbatim prompt with your edit, compare. One call, the exact input that failed. **Which model:** a reported failure replays on *the reporter's* model (ask first); everything else on the profile's bench model. A fix is accepted only when it holds on both.
- **4a — Attribute the loss per round before choosing what to replay.** A delivered-vs-source diff names *what* was lost, never *which stage* lost it. Index captured records by stage / role / attempt, run the production predicate over every draft in order, and name the first round where the property flips; that round's prompt is the one to triage. **Why:** a loss blamed on the writer was a reviewer check stripping a correct line in round one. With capped log fields, prove a mechanism fired from the runtime's log lines, not the truncated prompt.
- **4b — A cause is written from a distribution, never from a repeat.** Before "the model varies" (or any cause) enters an issue, a risk row or a decision, replay in **≥ 3 input renderings, n ≥ 5 each**, chosen to separate the candidates (as captured · re-rendered · suspect fields stripped). Two clean repeats prove nothing.
- Then confirm the winner with a full real run.
- **Deletion needs the same evidence.** After writing a missing rule, don't delete the pass on optimism: run, diff drafted vs delivered output, delete only what provably no longer changes anything. A pass that still fires is reclassified C.

## Step 5 — Code, scoped to what survived

- **One logical operation, one implementation.** A guard lives in the service, not in N templates; a per-template fix lands on 1 of N and reads as complete.
- **Code computes facts, never judgements.** "Is this figure in this text" is a fact. "Is this context already conveyed" is a judgement — a sign the fix belongs in the prompt.
- **A guard is a step in the reviewed loop, not a silent repair** (`using-meisterbrief` → *Reviewed LLM calls*): its finding goes to the reviewer, the rewrite is checked again, an exhausted loop ends in a question to the person. "Drop and log" is the shape this rules out.
- **Document the earning** next to the guard: the rule that exists, the run that showed the model ignoring it, when. Without it the next agent can't tell an earned guard from a category-B mistake.

If the prompt fix changes what a component guarantees, the `architecture` chain runs too — a defect can be a prompt gap *and* a seam.

## Red flags

| Thought | Reality |
|---|---|
| "The delivered output lost X, so the writer dropped it" | Re-measure per round; a later round may have complied with another check. 4a |
| "A guard is more reliable than a rule" | True and irrelevant if no rule was ever written. Category B |
| "The prompt already says this" | Quote the line. Not found in a minute = not there |
| "It's a one-line fix in the service" | Ten one-line fixes are the repair layer. Count what exists |
| "Too risky to change the prompt now" | Say so and file the prompt work — don't let the guard silently become the plan |
| "The reviewer will catch it" | Check where it runs; passes after it are unreviewed |
| "The model keeps raising the same issue" / "it's consumed, I grepped it" | Is the fixing side ever told? Name the consumer that *acts*. 2b |

## Common mistakes

| Mistake | Instead |
|---|---|
| Adding a rule, keeping the guard it replaces | Measure, then delete |
| Adding a guard without checking for an existing one | List the existing passes and their order first |
| Deleting a pass because the new rule "should" work | Drafted-vs-delivered diff |
| Treating the prompt rewrite as a side quest | It is the primary work; the guard was the side quest |
