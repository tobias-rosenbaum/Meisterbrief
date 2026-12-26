# Setting up Meisterbrief

This page is for a person and for an AI agent alike. Follow the steps in order.

## 1. Install — choose ONE mode

Pick one. **Never both**: two copies of each skill make the agent load two versions of the same rule.

| | Plugin | Copy |
|---|---|---|
| Good for | using it across several projects; getting updates | one project that wants to adapt the skills |
| Skill names | prefixed: `meisterbrief:setup`, `meisterbrief:architecture`, … | plain: `setup`, `architecture`, … |
| Updates | `claude plugin update` | copy again by hand |

### Plugin mode

In a shell (or as `/plugin …` inside a Claude Code session), in one step (Claude Code 2.1.275 or later):

```bash
claude plugin install meisterbrief --marketplace tobias-rosenbaum/Meisterbrief   # leak-ok; add --scope project to share it via the repo
```

Or in two, adding the marketplace first:

```bash
claude plugin marketplace add tobias-rosenbaum/Meisterbrief   # leak-ok
claude plugin install meisterbrief@meisterbrief                # add --scope project to share it via the repo
```

Update with `claude plugin update meisterbrief@meisterbrief`; remove with `claude plugin uninstall meisterbrief@meisterbrief`.

### Copy mode

Clone the repository somewhere outside your project, then copy each skill folder into your project's `.claude/skills/`:

```bash
mkdir -p <your-project>/.claude/skills
cp -r <meisterbrief-clone>/plugin/skills/* <your-project>/.claude/skills/
```

Commit `.claude/skills/` with your project if your team should share it. To update later, copy again. If you changed a skill, merge your edits by hand.

**Check:** start a new Claude Code session in your project. Its skill list shows all ten skills (`setup`, `using-meisterbrief`, `architecture`, `prompt-first`, `orchestration`, `product-artefacts`, `issue-tiers`, `journey-walkthrough`, `release-check`, `public-content`), prefixed in plugin mode. An agent that can't restart its session checks in copy mode that the ten folders exist under `.claude/skills/`. If skills are missing, the install failed. Don't work around it. If you switch modes later, remove the old copy first.

## 2. Run setup

Say **"set up Meisterbrief"** (or invoke the `setup` skill). It first reads what it can detect: the git remote, the forge, existing agent instructions, doc folders, version files, release workflows. Then it asks **at most ten questions**, one at a time, each with a recommended default:

1. who decides (the role word, how to address them, which decisions are theirs);
2. where long-term docs live, and whether they are in git;
3. which artefacts you use: decision log, architecture doc, risk analysis, personas, epics, story tracker, journeys;
4. what you call a release cycle;
5. which labels mark a defect as harmful, and which components get a collector;
6. which agent models to use for judgement work and for mechanical work;
7. which environments agents must never touch;
8. who creates release tags;
9. whether AI involvement in public content is disclosed, and in which words (`none` waives the disclosure gate; approval per piece still applies);
10. machine limits (memory, temporary storage).

Answer "defaults for the rest" at any point to stop the questions. Setup then shows the whole profile and writes it only after you confirm. "Defaults for the rest" ends the questions, not this confirmation.

## 3. Where `PROJECT.md` goes

At the **repository root**, or at `.claude/PROJECT.md` if you prefer to keep the root clean. If both exist, the root one wins. Every skill reads it first; if it is missing, a skill stops and points to `setup`.

Two values mean different things. `—` means not known yet. `none` means decided absent (for example, no licence header, or no package registry).

## 4. Verify the routing

Setup runs a short self-check of its own. Then ask your agent these, one at a time, and check which skill it invokes:

| You say | Expected skill |
|---|---|
| "I'm about to change the storage model" | `architecture` |
| "The LLM summary keeps inventing a field" | `prompt-first` |
| "Split these twelve issues across parallel leads" | `orchestration` |
| "We're about to tag a release" | `release-check` |

A wrong pick usually means a skill isn't installed, or an older copy is shadowing the plugin. Check that only one mode is installed.

## 5. Switch an artefact off (or on)

Open `PROJECT.md` and set the artefact's `used:` field to `no`:

```
artefacts.risk_analysis.used: no
artefacts.risk_analysis.path: —
```

Every skill skips the steps for that artefact without asking. The decision chain, for example, becomes decision log → architecture doc → code. To switch it on later, set `used: yes` and give a path. The skill that owns the artefact creates it on first use.

To change any other answer, edit `PROJECT.md` directly, or run `setup` again. It then updates the existing profile instead of starting over.
