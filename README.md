# Meisterbrief

Skills for Claude Code that keep agent-written software traceable: decisions written down before the code, claims backed by evidence, and releases a newcomer can install. One person makes the calls, the agents do the building.

## Why

If coding agents write most of your code, you probably know this. The agent says "fixed", and it isn't. A decision from two weeks ago only ever lived in a chat. An LLM feature misbehaves, so someone adds a filter after the model, then a second one. Small findings pile up as issues nobody reads, or they vanish, and the release runs on your machine while nobody has tried the README from scratch.

These are the habits I use against that, written down as skills an agent follows. I built them for my own product, where agents write most of the code and I decide; this repository is the general version.

## What it looks like

Say you tell your agent: "The export on the settings page downloads an empty file. Fix it."

A current model often finds the cause and checks the download on its own. With Meisterbrief it more often also leaves a test behind that sends the request your click sends: three of four sessions did, against none of four without it. All four sessions with Meisterbrief worked on a branch. In the recorded one, when asked to open a pull request and file the security problem it had noticed, it put the fix and its proof into the pull request and reproduced the security problem before filing it.

[The recorded session](examples/session-empty-export.md) walks through each step and compares eight sessions, four with Meisterbrief and four without. That's a small sample, and the write-up says what it does and doesn't show.

## What you get

Ten skills in plain Markdown. There are no scripts, so they don't depend on a particular language. The plugin itself has no hooks or servers either and sends no data of its own. When a skill has the agent push a branch or open an issue, it uses the tools your session already has. They expect a git repository with issues and pull requests (GitHub or similar). Claude Code loads a skill on its own when its situation comes up; you don't have to call them.

One file in your project, `PROJECT.md`, holds everything specific to it: names, paths, who decides, and which documents you keep. A document you don't keep is switched off there, and the skills skip it. The `setup` skill writes the file with you.

| Skill | What it does |
|---|---|
| `setup` | writes `PROJECT.md` with you when you start, and updates it when the project changes |
| `using-meisterbrief` | starts every work session: picks the right skill and holds the rules for branches, reviews and evidence |
| `architecture` | makes a technical choice (storage, security, public API, deployment) go through a written decision first |
| `prompt-first` | handles wrong LLM output in your product by fixing the prompt before adding code around it |
| `issue-tiers` | decides where a finding goes: the pull request, a checklist line, or an issue of its own |
| `product-artefacts` | keeps features, stories and their scope written down and findable |
| `orchestration` | splits a large release into packages that several agents build at once |
| `journey-walkthrough` | has an agent use the running product like a real user and report what it found |
| `release-check` | lets an agent install the product from your README before you tag a release |
| `public-content` | has a critic agent check the texts people read (UI copy, READMEs, website, posts) before you approve them |

## How it works

### Who decides
`PROJECT.md` names one person as the decider, along with the calls that are theirs: what users see, scope cuts, and anything that changes an agreed decision. When an agent runs into one of those questions in the middle of its work, it asks right away and keeps going on its best guess. The question doesn't wait in a report until the end.

### Decisions before code
A change with architectural reach follows a fixed order. First the decision is written down, then the architecture document is updated, then someone works out how it could fail, and only then is code written. If you don't keep one of those documents, the chain is shorter.

### Wrong LLM output
When a model gets something wrong, the agent first looks at what the model was actually asked and shown. The fix goes into the prompt and is measured on real calls. Code may check facts, but it doesn't overrule what the model was asked to judge.

### Proof that a claim is true
"Done" needs evidence of the matching kind: a screenshot for a styling change, the real user path for a fix users will notice, real model calls for a prompt change. Before you try a new feature yourself, a second agent tries to break it.

### Where findings go
A finding that is fixed on the branch goes into the pull request description. One that stays open becomes a line in a checklist per component, called a collector. Only a bug that does real harm, of a kind you named in `PROJECT.md`, gets its own issue.

### Several agents at once
A large release can be cut into work packages that touch separate files, say the backend, the frontend and the docs. Each package has its own lead agent. Everything merges into one branch, and one main session puts it together and is the only one that talks to you.

### Releases
Before a tag, an agent that has nothing but your README installs the product. It prepares the release up to the release commit and stops there, because tagging and publishing are yours.

### Texts people read
Before a text people read ships, whether a button label, an error message, a README, a website page or a post, a critic agent reads it. It flags things like "not X but Y" sentences, slogan endings and stacked adjectives, and you approve the final wording. For a README or a landing page, a separate agent also reads it the way a newcomer would and says where it lost them. Posts and blog articles have two extra rules: agents draft but never publish, and AI involvement is disclosed the way `PROJECT.md` says.

### Test-run leftovers
Transcripts, screenshots and reports from a test run are temporary. Whatever the run taught moves to an issue, the decision log or a skill before its folder is deleted.

## From idea to release

A new feature goes through these steps. Where a Meisterbrief skill runs a step, its name is in brackets.

1. **Happy path.** Write down the user's journey for when everything works (`product-artefacts`).
2. **Unhappy paths.** Add the branches where it goes wrong: missing input, a timeout, a user who gives up (`product-artefacts`).
3. **Decision and architecture.** Record the technical choice, then update the architecture document (`architecture`).
4. **Failure modes.** Work out how each part could fail and what would catch it. The fixes for the worst risks come first (`architecture`).
5. **Plan and build**, with your development skillset.
6. **Unit tests**, with your development skillset.
7. **Integration tests**, with your development skillset.
8. **Exploratory test.** An agent that didn't build the change uses the running product the way a stranger would and tries to break it (`journey-walkthrough`).
9. **Your own test.** You try it after the agent has, so your time doesn't go into bugs an agent could have found.
10. **Release check.** An agent installs the product from your README alone and prepares the release commit (`release-check`).
11. **Tag and release.** You do this step, not an agent.

Steps 5 to 7 belong to a development skillset such as [superpowers](https://github.com/obra/superpowers), which plans the implementation, writes the tests first and reviews the code. Meisterbrief works alongside it. Where both have rules, your development skillset decides how the work is done, and Meisterbrief decides what gets written down and what counts as done (`using-meisterbrief`). For a large release, Meisterbrief can split the work across several agents (`orchestration`).

Whatever steps 8 and 9 turn up is sorted by `issue-tiers`: fixed in the pull request, noted as a line in a checklist, or filed as an issue. A fix goes back to step 5, and so does a small change that needs no new journey or decision. If you don't keep a failure analysis (you choose which documents you keep in `PROJECT.md`), step 4 drops out.

```mermaid
flowchart TD
    J[1-2 Journey: happy and unhappy paths<br/>product-artefacts] --> A[3-4 Decision, architecture, failure modes<br/>architecture]
    A --> B
    subgraph dev [Your development skillset, such as superpowers]
        B[5 Plan and build] --> U[6 Unit tests] --> IT[7 Integration tests]
    end
    IT --> X[8 Exploratory test by an agent that didn't build it<br/>journey-walkthrough]
    X --> Y[9 You try it]
    Y --> R[10 Release check<br/>release-check]
    R --> T((11 You tag and release))
    X -. finding .-> F{Where does it go?<br/>issue-tiers}
    Y -. finding .-> F
    F -->|fix in this pull request| B
    F -->|small, still open| C[Checklist line]
    F -->|real harm or new feature| I[Issue]
```

## Getting started

**Yourself** (details in [SETUP.md](SETUP.md)):
1. Install Meisterbrief as a Claude Code plugin, or copy its `plugin/skills/` folder into your project's `.claude/skills/`. Use one or the other, not both. The plugin takes one command: `claude plugin install meisterbrief --marketplace tobias-rosenbaum/Meisterbrief` <!-- leak-ok -->
2. Start Claude Code in your project and say "set up Meisterbrief".
3. Answer up to ten questions, each with a suggested default. The answers become `PROJECT.md`.
4. Try the test prompts in SETUP.md (section 4) to check that the right skill picks them up.

**Through your agent:** paste this line into its session.

`Read SETUP.md at https://github.com/tobias-rosenbaum/Meisterbrief and follow it for this project.` <!-- leak-ok -->

Feel free to try it out. If something doesn't fit your project, open an issue.

## About the name

A *Meisterbrief* is the German master craftsman's certificate. Holding one means you may run your own workshop and train apprentices. Here you are the one with the certificate, and the agents are the apprentices.

## Licence

MIT, see [LICENSE](LICENSE). Each skill also carries `license: MIT` in its header, so a copied skill keeps it.
