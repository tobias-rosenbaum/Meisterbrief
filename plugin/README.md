# Meisterbrief

Skills for Claude Code that keep agent-written software traceable: decisions written down before the code, claims backed by evidence, and releases a newcomer can install. One person makes the calls, the agents do the building.

Ten skills in plain Markdown, with no scripts, hooks or servers. The plugin sends no data of its own. When a skill has the agent push a branch or open an issue, it uses the tools your session already has. The skills expect a git repository with issues and pull requests (GitHub or similar).

Start with `setup`. It writes one file in your project, `PROJECT.md`, with names, paths, who decides and which documents you keep. Every other skill reads it first. After that, Claude Code loads a skill by itself when the task matches it.

Meisterbrief handles what comes before and after the code: the user journey and its failure cases, the technical decision and its risks, an exploratory test by an agent that didn't build the change, and the release check. For planning, tests and code review it works alongside a development skillset such as [superpowers](https://github.com/obra/superpowers).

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

To install from the command line instead (Claude Code 2.1.275 or later):

```
claude plugin install meisterbrief --marketplace tobias-rosenbaum/Meisterbrief
```

The repository explains how the skills fit together, and has a recorded session and a comparison of eight sessions with and without Meisterbrief: [github.com/tobias-rosenbaum/Meisterbrief](https://github.com/tobias-rosenbaum/Meisterbrief).

## Privacy

The plugin collects, stores and sends no data. It is a set of Markdown instructions that Claude Code reads. Anything the agent does while following them, such as pushing a branch or opening an issue, goes through the tools and accounts your session already has.

Licence: MIT.
