# Project profile

<!-- Every Meisterbrief skill reads this file first. It holds everything that is
     specific to this project; the skills hold only the method. Keep one
     `key: value` per line. Write `—` for "not known yet", never leave a value
     empty. The `setup` skill fills this in; edit it by hand any time. -->

## 1. Identity

project.name: —            <!-- what the skills call the project -->
project.purpose: —         <!-- one line: what it is and for whom -->
project.uses_llm: —        <!-- yes | no — does the product call an LLM? `no` switches the LLM-specific rules off -->
decider.role: —            <!-- the word the skills use for the one person who rules, e.g. "founder", "product owner" -->
decider.address: —         <!-- how agents address them in questions -->
decider.owns: —            <!-- decisions only they make, e.g. "scope, releases, public text, anything irreversible" -->

## 2. Repos

<!-- One block per repository. -->
repo.name: —               <!-- owner/name -->
repo.visibility: —         <!-- public | private -->
repo.licence: —            <!-- e.g. MIT, AGPL-3.0, proprietary -->
repo.licence_header: —     <!-- text every new source file starts with, or `none` -->
repo.default_branch: main
repo.branch_pattern: feat/<kebab-name>
repo.public_contact: —     <!-- public address for a public repo; never a personal e-mail -->

## 3. Documents

docs.root: —               <!-- where long-term project docs live -->
docs.in_git: —             <!-- yes | no (no = saving IS persistence; no PR, no history) -->
docs.runs_dir: —           <!-- short-term folder for run residue (reports, screenshots, transcripts) -->
docs.runs_retention: delete when the release cycle ships; findings move to a durable record first

<!-- Artefacts: `used: no` makes every skill skip the steps that need it, silently. -->
artefacts.decision_log.used: —        <!-- default form: ADRs -->
artefacts.decision_log.path: —
artefacts.decision_log.name: decision log
artefacts.architecture_doc.used: —    <!-- default form: arc42 -->
artefacts.architecture_doc.path: —
artefacts.architecture_doc.name: architecture doc
artefacts.risk_analysis.used: —       <!-- default form: FMEA -->
artefacts.risk_analysis.path: —
artefacts.risk_analysis.name: risk analysis
artefacts.personas.used: —
artefacts.personas.path: —
artefacts.epics.used: —               <!-- one spec per epic -->
artefacts.epics.path: —
artefacts.tracker.used: —             <!-- list of epics and stories: a CSV, a table, or the issue tracker itself -->
artefacts.tracker.path: —
artefacts.journeys.used: —            <!-- step-by-step user journeys the walkthrough follows -->
artefacts.journeys.path: —
artefacts.public_digest.used: —       <!-- a public condensed architecture doc, when the docs are private and a repo is public -->
artefacts.public_digest.path: —

## 4. Vocabulary

vocab.cycle: release cycle         <!-- the project's name for one release cycle -->
vocab.session: work session        <!-- one sitting on one story, bug or collector line -->
vocab.retired: —                   <!-- words not to use, with their replacement -->

## 5. Tracker

tracker.forge: github
tracker.board_url: —
tracker.tier_carrier: —            <!-- issue-type (organisation repos) | label (personal repos: type:epic, type:feature, type:bug, type:task) -->
tracker.type_ids: —                <!-- issue-type ids, only when tier_carrier is issue-type -->
tracker.harm_labels: —             <!-- labels that put a defect past the harm bar, e.g. security, data-loss -->
tracker.components: —              <!-- one collector per component per cycle -->

## 6. Agents

agents.main_model: —               <!-- model of the main session -->
agents.judgment_tier: —            <!-- subagents for reviews, panels, refuters -->
agents.mechanical_tier: —          <!-- subagents for sweeps and lookups -->
agents.never: —                    <!-- models never used for subagents, and why (cost, limits) -->

## 7. Environments

env.dev_start: —                   <!-- command to start the dev stack -->
env.dev_stop: —
env.agent_test_allowed: —          <!-- where agents may run and test freely -->
env.off_limits: —                  <!-- environments agents never touch (production, shared test instances) -->

## 8. Release

release.tagger: —                  <!-- who creates the release tag; agents prepare, this person tags -->
release.version_files: —           <!-- files that carry the version number -->
release.registry: —                <!-- where artefacts are published, or `none` -->
release.acceptance_tier: —         <!-- tests that must pass before the decider's acceptance, e.g. delivery run + blind review panel + adversarial pass -->

## 9. Public content

public.disclosure_rule: —          <!-- when AI involvement must be disclosed; `none` disables the public-content skill -->
public.disclosure_text: —          <!-- exact wording per channel, e.g. blog: "…", social: "…" -->
public.approver: —                 <!-- who approves every piece before it goes out -->

## 10. Machine

machine.notes: —                   <!-- limits worth knowing: RAM, scratch on tmpfs, no background dev servers -->
