---
name: release-check
description: Use before tagging or cutting any release — creating a release tag, publishing a release, writing the release commit — or when asked to run pre-release checks, verify the install, or confirm a first-time user can follow the README to a working setup. Also when a patch to an already-released version is needed without shipping the default branch.
license: MIT
---

# Release check — the shipped path, then two stops

## Overview

Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`); if missing, run the `setup` skill. Fields: `release.tagger`, `release.version_files`, `release.registry` (`none`: skip asset and registry steps), `release.acceptance_tier`, `env.*`, `tracker.forge`, `machine.notes`, `decider.role`. **No deployed service** (a library, CLI, static site): steps 3, 4 and 6 shrink to installing from the docs on a clean machine; the rest stands.

Before **every** release, verify that a first-time user who follows only the public docs reaches a working install — **and that the production topology works, not just the dev setup.**

**Core principle:** *a dev setup that "came up" is not evidence the shipped path works.* The two run different builds, servers, proxy config and exposed ports; the dev setup routinely passes while production is broken. This is a **release gate**: a blocker on the documented install path stops the tag.

**Use when** about to tag or publish, when asked for pre-release checks or "does the README work", and whenever deployment files, container definitions, proxy config, the example env file or the install docs changed since the last release. **Not for** mid-cycle feature work (`journey-walkthrough`).

## The one rule people get wrong

**Test the production topology, not the dev setup.** Tooling that auto-merges a dev override (a compose override file, a dev config) silently flips you into developer mode and masks production bugs. Compare, dimension by dimension:

| Dimension | Dev setup | Production |
|---|---|---|
| Config files | base + override (auto) | base only |
| App servers | local builds, hot reload | prebuilt artefacts, no reload |
| Proxy config | the dev config | the production config |
| Mount flags | whatever the dev file has | must carry the same flags (e.g. an SELinux relabel) |
| Exposed ports | proxy **plus** direct app ports | **proxy only** |

Every row is a place dev passes while production fails. The proxy is the highest risk: with direct ports open in dev, a broken proxy goes unnoticed.

## Procedure

### 0. Dependency sweep — first, so fixes ride the release
List open security alerts and open dependency-bump PRs (e.g. `gh api repos/<owner>/<repo>/dependabot/alerts`; other forges: their equivalent, or check lock files against an advisory database). Triage by **real exposure**, not count:
- **Runtime dependencies on user-input surfaces** (parsers of uploaded files, image libraries, the web framework) = fix before the tag when a patched version exists. **Dev-only** dependencies = a collector line for the next cycle (`issue-tiers`).
- **Merge green bump PRs now**, before the release commit. If a permission system refuses merging a PR the session didn't author, don't work around it — name the PRs to the decider with the gate result. Duplicate PRs for one bump (two manifests): merge one, close the other.
- Red PRs or alerts without a PR: a quick fix rides the release; real work becomes a Bug (security) or a collector line — named in the release notes if a known-vulnerable runtime dependency ships.
- **Stale-manifest trap:** an alert can point at a manifest that no longer pins the package. Check the actually pinned version before counting it as work.
- **Why:** a sweep after the tag shipped a known-vulnerable parser to every user, with the fix waiting a whole cycle.

### 0b. Docs ↔ code parity — seconds, before any build
Users read the docs on the default branch and run the **latest published** artefact. When the two disagree about what exists (a provider, an option, a flag), the user gets an unexplained error with no hint that the build, not their config, is wrong. Hold every documented list to its ground truth in code — ideally with a check that fails on drift — and **every copy of the docs** (each translated README; a second-language README once rotted for weeks unread). Failures are fixed **before the tag**.

**Standing rule for README content:** everything outside the roadmap section is true of **the latest release**, not of the default branch. Unreleased work goes in the roadmap, marked unchecked, nowhere else.

### 1. Prep
- A scratch directory **outside the project tree**, so no agent instruction files or internal docs leak into a blind tester's context.
- If the product needs a user-supplied credential (an API key), put a real one there, and **prove it live with a free call before handing it over** — a stale key file once would have been reported as an install failure. Fresh copy per run, owner-only permissions, never printed; compare keys by hash prefix.
- Stop the dev setup with `env.dev_stop` (keep its data; restore at the end). Never touch `env.off_limits`. Check free memory per `machine.notes`; stop idle stacks and leftover scratch installs first.

### 2. Blind clone test — a subagent with the README only
Dispatch a subagent (`agents.judgment_tier`) as a first-time user:
- Works only in the scratch directory; clones the public repo; follows **the repo's own docs only**.
- **Blind:** never reads the project tree, never searches internal docs, never asks for hints. A stuck point is a **finding**: quote the doc line against the actual error.
- Delivers an install report: outcome, exact commands, friction log, first impression, top fixes.
- **Pre-release caveat:** artefacts for the new version don't exist until release CI publishes them, so a "pull the published image" path can't be fully exercised yet. Note it; don't score it.

### 3. Production build and run — yourself
Build **every** production artefact from the fresh source (the proxy too, if it is an image — otherwise the old release's proxy gets pulled), under the names the production config expects, and start **the production configuration only**.
- While the blind tester's stack still holds the shared names and ports, build under scratch tags and retag after its teardown — never swap an image under a running test.
- **A fix committed during the gate** that touches a built component means rebuilding it and re-running step 4. The gate result names the commit it ran on.

### 4. Verify through the proxy — and prove proxy-only
- Health through the proxy answers, and **its version equals the release version** (not a stale image).
- The UI is served through the proxy; an API route answers **from the backend** (e.g. an "unauthenticated" JSON error) — a proxy error page means routing is broken; static assets load.
- **Direct app ports refuse.** The user has only the proxy.
- Run on a **security-enforcing host** (e.g. SELinux enforcing): a missing relabel flag on a bind mount is invisible elsewhere.
- Where the app shows an upgrade notice or release labels on settings, check none is later than the release being shipped, and that the notice matches the changelog's upgrade notes.

### 5. Triage
Findings on the **documented install path** block the tag. Wording and polish are follow-ups. Add a `Fixed:` changelog line for anything fixed; commit before tagging.

### 6. Restore — heal the dev setup, don't just start it
A production test can overwrite the dev setup's image names and replace its stopped containers; restarting then runs the production image against the dev mounts and crashes. Tear the test stack down, rebuild the dev images, and clear stale anonymous volumes if a dependency folder came back empty. **Tear down everything the gate started** (the blind tester's stack — volumes only after its report is written — browsers by PID, test images). Then verify through the **real user path**, not a backend port — a backend health check passes while the frontend crash-loops — and check every service is up.

### 7. Ship — two STOP points

The agent prepares the release **up to the commit**, then waits.

> **STOP 1 — the tag is `release.tagger`'s call.** Never create or push a release tag unless they asked for it **in words, in this session, naming the tag** ("tag vX.Y.Z", "go ahead and tag"). The gate passing is not the go; a merged PR is not the go; "cut the release" authorises the changelog, bumps and commit — nothing more. **Why:** acceptance attaches to the tag. Tags created before acceptance pointed at commits nobody had accepted, and a version number is spent the moment it is tagged, even if never published — public on push, may trigger CI, bound to a release, never reusable. **An existing tag is not a licence either:** re-tagging, moving or force-pushing a tag goes back to them.

1. **Changelog** — Keep a Changelog, SemVer (minor for features or behaviour, patch for fixes). Backfill undocumented versions.
2. **Upgrade notes.** Users copy the example env file and deployment config once and never again. Diff both against the **previous tag**; every added, removed, renamed **or re-meant** setting (same name, changed meaning) goes under `### Upgrade notes` in the changelog and the release notes: name, default, one line on effect, optional or required. Nothing changed → write "Upgrade notes: none", so "checked" differs from "forgotten".
3. **Version bumps in the same commit** — every file in `release.version_files` (manifests, lock files, registry listings, the README's roadmap header). Grep for the old version to find stragglers.
4. **Commit and push. Stop here** (STOP 1): report the commit, say the tag is **not** created, and name what is still open (the decider's acceptance per `release.acceptance_tier`).
5. **Only on the go:** an **annotated** tag on that commit; restate the SHA and tag name in the same message, so the go is given against a known commit.
6. **Release assets** (if `release.registry` is not `none`): when CI attaches install assets itself, **verify, don't attach** — fetch each documented download URL (not the API) and diff it against the tagged file; compare registry-side digests of `latest` and the version tag. **Never pull over the dev setup's image names** (it builds under the same names) to check. A pre-release is not served as latest. Read the release run's **job list, not its conclusion**: a guard job can colour the run red while every build succeeded. If assets are attached by hand, the hand-over says: **publish with the command, not the web UI** (the UI has no asset step — this failed twice). Upload commands may print nothing on success; verify at the URL.

> **STOP 2 — publishing is the decider's act.** Publishing a release is often the deploy trigger. Never run the publish command yourself, not even when asked to "finish the release". Write the release notes to a file and hand over the full command — notes file, assets, the forge's verify-tag flag. If they use the web UI, assets go into its asset box before publishing.

### 8. Patch a released version without shipping the default branch
In trunk-based work the default branch runs ahead of the release. To fix only the released version:
- Cut a short-lived branch **from the tag**, cherry-pick the fix, bump the patch version, add the changelog entry, push branch and commit only. **Both STOPs apply.** Check once that release CI builds from the tag, not from a branch.
- **Fix forward on the default branch first**, then cherry-pick; a fix only on the release branch regresses at the next release.
- **Trap — a patch can drag `latest` backward.** If publishing a non-pre-release always moves `latest`, patching an **older** line after a newer release would point every user back at the old line. Publish old-line patches as pre-releases; a full release only when the patched line is the current latest.
- Delete the branch after publishing.

## Traps

| Trap | Tell | Guard |
|---|---|---|
| Missing relabel flag on a production bind mount | proxy exits with "permission denied" on its config | every host bind mount carries the flag; grep them |
| Stale `latest` in the registry | `latest` exists but is old | know which events move `latest`; assert version and digests; never trust "images are there" |
| Dev override auto-merged on a clone | dev tools visible; direct ports reachable | production = base config only |

## Rationalisations — stop if you catch yourself

| Excuse | Reality |
|---|---|
| "The app came up — install works" | You tested the dev setup |
| "I hit the API on localhost" | That bypasses the proxy |
| "The images are already there" | They may be stale; and you didn't exercise the build |
| "Works on my machine" | Security-enforcing hosts behave differently |
| "Just infra — no need to test every release" | Deployment files drift silently; re-run the gate |
| "I'll publish myself to save a round-trip" | Publishing is the deploy. Hand over the command |
| "Gates are green — nothing blocks the tag" | Green gates say the build is sound, not that it is accepted. Ask |
| "'Cut the release' covers the tag" | It covers changelog, bumps, commit. The tag needs its own word |
| "A tag is harmless" | Public on push, number spent for good |
| "The README documents it, so it works" | The README is on the default branch; users run `latest` |
| "The translation follows automatically" | It's a second source that drifts unread |
| "Dependency bumps after the release" | Merged now, they ride free; later, users run the vulnerable version for a cycle |

## Why this exists

A blind tester reported "install works" while the production proxy was untested. The production run found its config mounted without the relabel flag: the proxy crashed on every enforcing host. Invisible to the dev setup and to direct-port checks; a one-token fix.
