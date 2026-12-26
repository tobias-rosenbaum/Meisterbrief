# Experience report — <surface or build>

- **Date:** <from a system command>
- **Build / branch:** <branch + short SHA, or release tag>
- **Persona:** <name — one-line situation>
- **Provider / model:** <provider · exact model id, reasoning setting> (if the project uses an LLM)
- **Charter(s):** <one sentence each — surface + persona + what you're judging>
- **Inputs used:** <the actual files, so the run is reproducible>

> Track 2 (exploratory). Findings are *felt* user feedback, not a CI pass/fail. Severity is by **user impact**, not by whether code threw. Every finding also lands in a durable record (issue or collector line) with its evidence inline — this report is deleted with the runs folder.

**Verdict (one line for a human to act on):** <e.g. "The new import is a clear win; the follow-up questions still feel off-target — hold that surface for the planned fix.">

---

## Findings

| # | Surface · charter | Lens | As <persona> I expected … I got … It felt (confused / overwhelmed / mistrustful / fine / delighted) | Spirit vs letter? | Severity | Hypothesis / fix (optional) | Durable record |
|---|---|---|---|---|---|---|---|
| F1 | <screen / step> · <charter> | off-path \| empathy | … | yes/no — why | blocker \| friction \| polish | … | <issue or collector line> |

## Off-path coverage (lens A — what I actually tried)

- [ ] abandon mid-task and resume later
- [ ] back / refresh / re-navigate
- [ ] stop early ("I'm done")
- [ ] steps out of order / re-enter a finished step
- [ ] weird-but-valid input (empty / huge / wrong language / wrong file type)

(Note the outcome of each you tried; leave unchecked what was not reachable.)

## Negative results (what this run did NOT exercise)

- <e.g. "error recovery of the provider not exercised", "case X inconclusive">

## Panel verdicts (verbatim, if a panel ran)

## What worked

- <confirmations and delights>
