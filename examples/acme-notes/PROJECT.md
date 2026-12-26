# Project profile

<!-- Every Meisterbrief skill reads this file first. It holds everything that is
     specific to this project; the skills hold only the method. Keep one
     `key: value` per line. Write `—` for "not known yet", never leave a value
     empty. The `setup` skill fills this in; edit it by hand any time. -->

## 1. Identity

project.name: Acme Notes            <!-- what the skills call the project -->
project.purpose: a small web app where people keep notes and export them as CSV         <!-- one line: what it is and for whom -->
project.uses_llm: no        <!-- yes | no — does the product call an LLM? `no` switches the LLM-specific rules off -->
decider.role: maintainer            <!-- the word the skills use for the one person who rules, e.g. "founder", "product owner" -->
decider.address: you         <!-- how agents address them in questions -->
decider.owns: scope, releases, public text, anything irreversible            <!-- decisions only they make, e.g. "scope, releases, public text, anything irreversible" -->

## 2. Repos

<!-- One block per repository. -->
repo.name: acme/acme-notes               <!-- owner/name -->
repo.visibility: private         <!-- public | private -->
repo.licence: MIT            <!-- e.g. MIT, AGPL-3.0, proprietary -->
repo.licence_header: none     <!-- text every new source file starts with, or `none` -->
repo.default_branch: main
repo.branch_pattern: feat/<kebab-name>
repo.public_contact: none (private repo)     <!-- public address for a public repo; never a personal e-mail -->

## 3. Documents

docs.root: docs/               <!-- where long-term project docs live -->
docs.in_git: yes             <!-- yes | no (no = saving IS persistence; no PR, no history) -->
docs.runs_dir: runs/ (git-ignored)           <!-- short-term folder for run residue (reports, screenshots, transcripts) -->
docs.runs_retention: delete when the release cycle ships; findings move to a durable record first

<!-- Artefacts: `used: no` makes every skill skip the steps that need it, silently. -->
artefacts.decision_log.used: yes        <!-- default form: ADRs -->
artefacts.decision_log.path: docs/decisions/
artefacts.decision_log.name: decision log
artefacts.architecture_doc.used: no    <!-- default form: arc42 -->
artefacts.architecture_doc.path: none
artefacts.architecture_doc.name: architecture doc
artefacts.risk_analysis.used: no       <!-- default form: FMEA -->
artefacts.risk_analysis.path: none
artefacts.risk_analysis.name: risk analysis
artefacts.personas.used: no
artefacts.personas.path: none
artefacts.epics.used: no               <!-- one spec per epic -->
artefacts.epics.path: none
artefacts.tracker.used: no             <!-- list of epics and stories: a CSV, a table, or the issue tracker itself -->
artefacts.tracker.path: none
artefacts.journeys.used: no            <!-- step-by-step user journeys the walkthrough follows -->
artefacts.journeys.path: none
artefacts.public_digest.used: no       <!-- a public condensed architecture doc, when the docs are private and a repo is public -->
artefacts.public_digest.path: none

## 4. Vocabulary

vocab.cycle: release cycle         <!-- the project's name for one release cycle -->
vocab.session: work session        <!-- one sitting on one story, bug or collector line -->
vocab.retired: none                   <!-- words not to use, with their replacement -->

## 5. Tracker

tracker.forge: github
tracker.board_url: none
tracker.tier_carrier: label            <!-- issue-type (organisation repos) | label (personal repos: type:epic, type:feature, type:bug, type:task) -->
tracker.type_ids: none                <!-- issue-type ids, only when tier_carrier is issue-type -->
tracker.harm_labels: security, data-loss             <!-- labels that put a defect past the harm bar, e.g. security, data-loss -->
tracker.components: app, docs              <!-- one collector per component per cycle -->

## 6. Agents

agents.main_model: sonnet               <!-- model of the main session -->
agents.judgment_tier: sonnet            <!-- subagents for reviews, panels, refuters -->
agents.mechanical_tier: haiku          <!-- subagents for sweeps and lookups -->
agents.never: none                    <!-- models never used for subagents, and why (cost, limits) -->

## 7. Environments

env.dev_start: python3 -m acme.app (serves http://127.0.0.1:8765; open /login first)                   <!-- command to start the dev stack -->
env.dev_stop: stop the process you started, by its PID
env.agent_test_allowed: the local dev server and a copy of data/notes.json          <!-- where agents may run and test freely -->
env.off_limits: none yet (no production)                  <!-- environments agents never touch (production, shared test instances) -->

## 8. Release

release.tagger: maintainer                  <!-- who creates the release tag; agents prepare, this person tags -->
release.version_files: none yet           <!-- files that carry the version number -->
release.registry: none                <!-- where artefacts are published, or `none` -->
release.acceptance_tier: unit tests + a walk of every changed user path on the dev server         <!-- tests that must pass before the decider's acceptance, e.g. delivery run + blind review panel + adversarial pass -->

## 9. Public content

public.disclosure_rule: none          <!-- when AI involvement must be disclosed; `none` waives the disclosure gate only -->
public.disclosure_text: none          <!-- exact wording per channel, e.g. blog: "…", social: "…" -->
public.approver: maintainer                 <!-- who approves every piece before it goes out -->

## 10. Machine

machine.notes: start the dev server only for a test and stop it afterwards                   <!-- limits worth knowing: RAM, scratch on tmpfs, no background dev servers -->
