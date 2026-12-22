# Meisterbrief

A skillset for building software with AI agents **while one person decides**. It is for a solo founder, a maintainer or a small team that hands most of the building to coding agents (Claude Code) and wants the work to stay traceable: decisions written before code, evidence before claims, findings that land somewhere durable, and releases a stranger can install.

It is method, not code. The skills ship no scripts and fit any language or stack. A one-page project profile, `PROJECT.md`, tells them your names, paths and people.

## The concepts

### The decider and the agents
One person rules; agents build. The profile names that person's role (founder, maintainer, product owner) and which decisions are theirs: what users see, deviations from an agreed decision, trades with a visible cost, scope cuts. When an agent meets such a question mid-work, it sends the question at once, keeps building its recommendation, and applies the ruling when it arrives. A question parked in a report for "later" is the failure this rule exists to prevent. → skill `orchestration` (and `using-meisterbrief` for the session rules)

### Decide before you build
A change with architectural reach runs a fixed chain: **decision log → architecture doc → risk analysis → code**. Write the decision, then update the architecture doc, then ask how it can fail, and only then write code. Each document has one job. The chain shortens when your profile switches a document off. Before a premise moves into a decision, someone tries to refute it. → skill `architecture`

### Prompt first
When an LLM produces a wrong output, the first fix goes into the prompt, not into a guard bolted on after it. Find out which kind of failure it is, check what the model was actually asked and shown, trace where the fact got lost, and look for rules that contradict each other. Measure the fix on real calls. Code computes facts; it never takes over the model's judgement. → skill `prompt-first`

### Evidence before claims
"Done", "fixed" and "verified" each need a signal of the right kind. A new guard is proven by breaking it on purpose (mutation). A styling claim needs a screenshot, a user-facing fix needs the real user path, and an LLM change needs real calls. Before the decider looks, a fresh agent tries to break the change, and a walkthrough drives the real product as a user would. → skills `using-meisterbrief`, `journey-walkthrough`

### Work tiers
Every issue has exactly one tier. An **epic** is a new feature. A **story** is one unit of it. A **bug** is a defect past the *harm bar* — proven harm of a kind your profile names (security, data loss, …), with the evidence inline. A **collector** holds everything else, one line per finding, one collector per component per release cycle. A finding goes to the first place that fits: the PR body if it was fixed, a collector line if not, its own issue only past the harm bar. → skill `issue-tiers`

### Cycles and work packages
Work ships in **release cycles** (milestones). A larger cycle splits into **work packages** that own separate files. One lead per package works in its own worktree, and everything merges into one branch and one PR. One main session integrates, runs the gates, and is the only one talking to the decider. → skills `orchestration`, `product-artefacts`

### Releases a newcomer can install
Before a tag, a blind agent installs the product from the public README alone. The production setup is built and checked through its real entry point, docs are held to the code, and dependency fixes land first. The agent prepares everything up to the release commit and then stops twice: a person tags, and a person publishes. → skill `release-check`

### Public content gates
Anything public passes three checks. AI involvement is disclosed in the project's own words. A critic agent reads the text before the approver does. The approver gives a go for each piece and each channel. Agents create drafts, never scheduled or published posts. → skill `public-content`

### Short-term and long-term memory
Run folders (transcripts, screenshots, experience reports) are short-term and are deleted when a cycle ships. Every finding, decision and learning moves first to a durable home: an issue or collector line, the decision log, or a skill. A run folder is never the only place something is written down. → skill `using-meisterbrief`

## How they fit together

```mermaid
flowchart LR
    W[Walkthrough or review<br/>finds something] --> T{Work tier}
    T -->|fixed now| PR[PR body]
    T -->|not past harm bar| C[Collector line]
    T -->|past harm bar| B[Bug]
    T -->|new functionality| S[Story / Epic]
    B --> Q{What kind of fix?}
    S --> Q
    Q -->|architectural reach| D[Decision → architecture doc → risk analysis]
    Q -->|LLM output wrong| P[Prompt first]
    D --> WP[Work packages<br/>one branch, one PR]
    P --> WP
    C --> WP
    WP --> E[Evidence: gates, adversarial pass, real walkthrough]
    E --> R[Release check]
    R --> H[Person tags, person publishes]
    R -.public announcement.-> PC[Public content gates]
    X((Decider)) -. rules on questions live .-> WP
    X -. accepts, tags .-> H
    M[(Run folders: short-term)] -. findings move to .-> T
```

The walkthrough's findings feed the tiers. Tiered work runs the decision chain or prompt-first, then becomes work packages. Evidence gates every step, the release check closes the cycle, and the decider rules throughout.

## Install

**For a human** (details in [SETUP.md](SETUP.md)):
1. Choose one mode: install Meisterbrief as a **Claude Code plugin**, or **copy** its `skills/` folder into your project's `.claude/skills/`. Don't do both. The plugin installs in one step: `claude plugin install meisterbrief --marketplace tobias-rosenbaum/Meisterbrief` <!-- leak-ok -->
2. Start Claude Code in your project and say: "set up Meisterbrief".
3. Answer the setup questions (at most ten, each with a recommended default). It writes `PROJECT.md`.
4. Check the routing with the probes in SETUP.md.

**For an AI agent** — paste this line into your agent's session:

`Read SETUP.md at https://github.com/tobias-rosenbaum/Meisterbrief and follow it for this project.` <!-- leak-ok -->

## Licence

MIT — see [LICENSE](LICENSE). Every skill also carries `license: MIT` in its header, so a copied skill keeps it.
