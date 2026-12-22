---
name: setup
description: Use when Meisterbrief is first used in a project, when PROJECT.md is missing, when another Meisterbrief skill reports the profile missing or incomplete, or when the project's shape changes (a new repo, a moved docs folder, an artefact switched on or off, a new decider).
license: MIT
---

# Setup — write the project profile

## Overview

Every Meisterbrief skill is pure method. What is specific to *this* project (who decides, where the docs live, which artefacts exist, what a release cycle is called) lives in one file, `PROJECT.md`. This skill writes it: **detect everything you can, ask only what is left, show the result, write it after approval.**

The template is `PROJECT.template.md`, next to this file. Its comments say what each field controls. Two values mean different things: **`—`** = not known yet (a later run or a person fills it in); **`none`** = decided absent (the project has no registry, no licence header, no disclosure rule).

## Procedure

### 1. Existing profile?

Look for `PROJECT.md` in the repo root, then `.claude/PROJECT.md`. If both exist, the root file wins; say so and offer to delete the other. If one exists, you are in **update mode**: read it, detect again (step 2), and show only the fields whose detected value differs or that are still `—`. Do not re-interview.

### 2. Detect — no questions yet

| Field | Where to look |
|---|---|
| `repo.*` | `git remote get-url origin`; `gh repo view --json nameWithOwner,visibility,licenseInfo,defaultBranchRef`; a `LICENSE` file |
| `tracker.tier_carrier` | `gh api users/<owner> --jq .type`: `Organization` → `issue-type` is possible; `User`, or no remote → `label` |
| `tracker.type_ids` | Organisations only: `gh api graphql -f query='{organization(login:"<owner>"){issueTypes(first:20){nodes{id name}}}}'` |
| `project.*`, `decider.*` | `CLAUDE.md`, `AGENTS.md`, `README.md`. A named person with the final say is the decider — take it, don't ask |
| `artefacts.*.path` | Existing folders: `docs/adr`, `doc/adr`, `adr`, `decisions`, `docs/architecture`, `arc42`, `docs/personas`, `docs/epics`. Found → `used: yes` with that path |
| `release.version_files` | `package.json`, `pyproject.toml`, `Cargo.toml`, `*.csproj`, `VERSION`, `CHANGELOG.md` |
| `env.dev_start` | `docker-compose*.yml`, `compose*.yaml`, `Makefile` targets, `package.json` scripts |
| `release.registry` | Release workflows under `.github/workflows/` |

A detected value is a proposal: it appears in the final review (step 4), and the user can still correct it there.

**No remote yet:** every `repo.*` field stays `—` except the defaults, `tier_carrier` is `label`, and the final message says "run `setup` again after adding a remote". Do not spend a question on the repo.

### 3. Ask what is left — one question at a time

- **At most 10 questions.** Each one carries a recommended default ("I'd use `docs/` in git — OK?"). If the user says "defaults for the rest", fill every remaining field with its default and stop asking.
- Ask in this order and skip whatever detection already answered:
  1. the decider (role word, how to address them, which decisions are theirs). With no name given, `decider.address` is the role word;
  2. the docs root, and whether it is in git (ask only the half detection did not answer);
  3. which artefacts to use, as one question. Recommended for a new project: decision log yes, architecture doc yes, risk analysis no, personas/epics/tracker/journeys only if there is a product with users;
  4. the release cycle's name;
  5. harm labels and collector components;
  6. agent model tiers;
  7. environments agents must never touch;
  8. who tags releases;
  9. public content: is AI involvement disclosed, and in which words? Default `none`, which waives the disclosure gate (approval, critic pass and draft-only still apply);
  10. machine limits.
- An artefact the user doesn't use gets `used: no` and `path: —`. Never invent a path for it, and keep every line of the template.
- An artefact the user does use but has no folder for yet gets the proposed path. Do not create the folder: the skill that owns the artefact creates it on first use.

**Recommended defaults** (use them in the question, and for every field no question covers):

| Field | Default |
|---|---|
| `decider.role` | `maintainer` |
| `docs.runs_dir` | `<docs.root>/runs/` (add it to `.gitignore` when docs are in git) |
| `repo.licence_header` | `none` |
| `vocab.cycle` | `release cycle` |
| `vocab.session` | `work session` |
| `tracker.harm_labels` | `security, data-loss` |
| `tracker.components` | the top-level source folders, else `app` |
| `agents.main_model` | the model this session runs on |
| `agents.judgment_tier` | the main model's tier — or one tier below it when the main model is the scarcest or most expensive |
| `agents.mechanical_tier` | the cheapest model available |
| `agents.never` | the main model when it is the scarcest or most expensive; otherwise `none` |
| `env.agent_test_allowed` | the local dev stack |
| `env.off_limits` | `production` (or `none` when there is no deployment) |
| `release.tagger` | the decider |
| `release.acceptance_tier` | automated gates + the adversarial pass |
| `project.uses_llm` | `yes` if the code calls an LLM API (detect: provider SDKs in the dependency files), else `no` |
| `artefacts.public_digest` | `used: yes` only when docs are private and a repo is public |
| `repo.public_contact` | `—` (ask only for a public repo) |
| `public.approver` | the decider |
| `public.disclosure_rule` | `none` |
| `machine.notes` | `none` |
| `release.registry` | `none` when no release workflow publishes anything |
| `tracker.board_url` | `none` unless a project board is found or named |
| `public.disclosure_text` | `none` while `disclosure_rule` is `none` |
| `release.version_files`, `env.dev_start`, `env.dev_stop` | `—` until the project has them; a skill that needs one asks the decider then |

### 4. Show, then write

Fill the template. Every unknown value is `—`, never empty. Show the **whole** profile and ask for approval. Write it to the repo root (default) or `.claude/PROJECT.md` if the user prefers. If the repo has a remote, uses `tier_carrier: label`, and the four `type:*` labels don't exist yet, offer to create them with `gh label create`. That writes to the forge, so ask first.

### 5. Self-check

Read the descriptions of the installed Meisterbrief skills (installed = listed among the skills available in this session, or present as a folder next to this skill's folder) and say which one would handle each request. A skill that is not installed is reported as **not installed**, which is a failed install, so say how to fix it (see the repo's SETUP.md):

| Request | Expected skill |
|---|---|
| "I'm about to change how we store data" | `architecture` |
| "The LLM summary keeps inventing a field" | `prompt-first` |
| "We're about to tag a release" | `release-check` |

Report the three answers. A step the profile switches off (e.g. the disclosure gate with `disclosure_rule: none`) is reported as off, not as missing.

## Common mistakes

| Mistake | Instead |
|---|---|
| Asking for something `git`, `gh` or `CLAUDE.md` already says | Detect first; show it as a proposal |
| Several questions in one message | One question, one recommended default |
| Leaving a field empty | `—` means "not known yet"; empty looks like an error to the other skills |
| Writing before the user saw the whole profile | Show, then write |
| A path for an artefact marked `used: no` | No path; the skills skip it silently |
| Re-interviewing in update mode | Ask only about changed or `—` fields |
