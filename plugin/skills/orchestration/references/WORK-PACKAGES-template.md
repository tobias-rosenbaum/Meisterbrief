# <Run name> — work packages (<date>)

> Template. The main session writes this ONCE before dispatch and never edits a package's scope while its lead runs (scope changes go through a RULING).

## Base
`<default>` @ `<sha>` · leading branch `<branch>` · one PR · milestone `<cycle>` (due <date>) · dev stack owned by the main session · shared test instance: <off-limits | granted to <wp> for <actions>>.

## Ownership table (file → package; a file appears ONCE)
| Path / area | WP | Notes |
|---|---|---|
| `<src/service_a>` | A | B hooks its seam in ≤ 5 lines and says so |
| `<src/service_b>` | B | A reads only |
| `<ui/area>/**` | C | D waits for C (wave 2) |
| `<migrations>/<next id>` | A | predecessor `<id>`; B's migration is `<next+1>` on top of A's |
| `<translations>` keys `<namespace>.*` | C | other packages use other namespaces; validate after merge |
| `<public digest>` | shared | each WP adds its OWN entry in number order; the main session resolves the conflict |
| `CHANGELOG.md` (unreleased) | shared | one bullet per WP under the right heading |

## Waves
Wave 1 (parallel): <WP list>. Wave 2 (after <WP> merges, file conflict on <path>): <WP list>.

## WP-<X> — <title>: <issues>
**Sources (read all, read-only):** <issues with comments> · <decisions> · <architecture sections> · <risk rows> · <collector lines in scope> · <captured logs>.
**Build:** <the exact mechanism; prompt-first where LLM output is involved, the chain first where architectural> · <what NOT to change, and why>.
**Evidence contract:** <replay n ≥ 5 / seam test per call site / mutation / screenshot / real run> · **Budget ≤ <N> provider calls**.
**Decider questions expected:** <the ones you can foresee — with the evidence to check; recommendations marked "until measured">.

## Not built in this run — triage proposal for the decider
| Issue | Recommendation | Why |
|---|---|---|
| <issue> | roll to <milestone> / re-anchor on <issue> / keep open | <one line> |
