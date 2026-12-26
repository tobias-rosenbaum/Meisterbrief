# Changelog

## 0.3.4

- The directory listing drops the command-line install line; the repository README keeps it.
- The issue-type example uses a placeholder for the issue's node id instead of a shell variable.

## 0.3.3

- The README shows the path a feature takes, from journey to release, and which steps Meisterbrief leaves to a development skillset such as superpowers. The listing says the same in one paragraph.

## 0.3.2

- The directory listing has a privacy section.
- Two skill examples use placeholders instead of shell variables (`<epic node id>`, `<your user>`).

## 0.3.1

- The plugin moved to `plugin/`, so the plugin directory can take it while the repository keeps the demo app and the CI check. Marketplace installs find it there on their own; if you copy the skills by hand, copy `plugin/skills/` now.
- `plugin/README.md` is the directory listing.
- The leak check no longer flags the repository's own address.
- The README says that the plugin has no scripts, hooks or servers and sends no data of its own.
- `plugin.json` names an author, as the plugin directory asks.

## 0.3.0

- `examples/`: a small demo app with its `PROJECT.md`, and one recorded session fixing its bug, step by step, with eight sessions compared (four with Meisterbrief, four without).
- The README example now says what those sessions showed, and links to the recording.
- The leak check no longer flags the loopback address `127.0.0.1`.

## 0.2.1

- Plugin icon: a wax seal with an "M".

## 0.2.0

- `public-content` covers every text people read, not only public posts: UI copy, READMEs and user docs, website and blog. A blind reader from the target audience checks longer first-contact text.

## 0.1.0

First version: ten skills, a project profile, and a leak check, under the MIT licence.

- `setup` — writes the project profile `PROJECT.md` by detection plus at most ten questions.
- `using-meisterbrief` — the router: profile first, skill index, session rules, verification hierarchy, reviewed LLM calls, where outputs go.
- `architecture` — decide before you build: decision log → architecture doc → risk analysis → code; lint and editing procedures.
- `prompt-first` — LLM output defects fixed in the prompt before any code guard; triage, schema, fate, contradictions, evidence.
- `orchestration` — parallel work-package leads, one branch and one PR, decider questions routed live; brief templates and operating traps.
- `product-artefacts` — persona → journey → epic → story → task; tracker and epic-spec rules; journey risk moves with the journey.
- `issue-tiers` — one tier per issue, the harm bar, collectors, forge-write invariants, board mirror, closing a cycle.
- `journey-walkthrough` — drive the real product as a user; clean environment; verification rules; confirmatory vs exploratory runs; experience report.
- `release-check` — blind install from the README, the production topology, docs parity, two STOP points (a person tags, a person publishes).
- `public-content` — disclosure from the profile, approval per piece and channel, critic pass, drafts only.
- Profile template, plugin manifest and marketplace, and a CI leak check with a private term list.
