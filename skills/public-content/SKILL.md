---
name: public-content
description: Use whenever an agent writes or rewrites text a person will read outside internal working docs — product UI copy (buttons, errors, empty states, help text, e-mails, translation catalogs), a README or user doc, website, FAQ or blog copy, a social post. Also when drafting, labelling, scheduling or publishing anything public for the project — a social post, a blog post, website or FAQ copy, a release announcement, a directory or registry listing, a public video. Fires on "post about X", "draft the release announcement", "schedule this", "publish to <channel>".
license: MIT
---

# Human-facing text — two gates, one route

## Overview

Read `PROJECT.md` (repo root, else `.claude/PROJECT.md`); if missing, run the `setup` skill. Fields: `public.disclosure_rule`, `public.disclosure_text`, `public.approver`, `agents.judgment_tier` (`—` → the session's default reviewer model). `disclosure_rule: none` waives Gate 1 only; Gate 2, the critic pass and draft-only always apply. **`public.approver` empty → refuse to publish or schedule anything** until the decider names one.

**Route:** topic → audience and channel → a draft per channel → disclosure → graphic → critic pass → **draft** in the scheduling tool → approval → publish. A project strategy document, if any, decides *what* to say and wins any conflict; this skill governs *how* a piece is made and shipped.

## Scope — every text a person reads

The route above is for public pieces; every other text a person reads takes the steps its row names.

| Text | Voice + de-slop | Critic (step 5) | Gate 1 label | Approval |
|---|---|---|---|---|
| Social post the agent schedules | yes | over two sentences | yes | Gate 2, per piece and channel |
| Blog post | yes | yes | yes, unless the approver decides otherwise | Gate 2 (merge may mean live) |
| Website copy | yes | yes | no | Gate 2 (merge may mean live) |
| README, user docs | yes | yes | no | approver before merge (merge = public; private repo: decider) |
| Product UI copy (strings, e-mails, errors) | yes | yes, on the **rendered** text, one pass per PR | no | the decider sees the wording in the PR or at acceptance |

For text in a repo the unmerged PR is the draft. `public.approver` empty → README, website and blog wait until one is named; UI copy goes to the decider and never waits.

- **Voice:** a person's first-person voice (voice archive, if any) only where they speak — posts, blog, a README intro. UI and website copy follow the brand doc, if any.
- **Blind target reader** for longer first-contact text (README, landing page): a read-only agent on `agents.judgment_tier` plays the intended reader, blind to the author, and rates each rendered section: human or generated, would they read on, what stays unclear.
- String mechanics (catalogs, keys, parity) follow the project's conventions; this skill owns the wording.

**Why:** unchecked text reads machine-made: uniform sections, slogan headings, terms before their meaning.

## Gate 1 — AI disclosure

Unless `disclosure_rule` is `none`: **`public.disclosure_text` empty (`—`), or without wording for a surface you need → refuse to publish or schedule anything**; ask the approver for the wording first. The profile's `disclosure_rule` overrides the table below where it is stricter.

The threshold is **who publishes and whether a human reviewed it**, not who wrote which sentence:

| Situation | Label |
|---|---|
| Generated image, anywhere | **Always**, in the alt text |
| Text the agent schedules or publishes | **Yes** — it may go live unreviewed |
| Text a human posts by hand after reviewing it | No (don't remind them per sentence) |
| Blog post | Yes, unless the approver decides otherwise |

Use the exact wording from `public.disclosure_text`, per surface:
- **Blog:** a visible paragraph at the end of the post — not collapsed, not in the site footer; drop any sentence about generated images when the post has none.
- **Video:** the label before the description.
- **Social:** one line after the content. Language follows the post; a bilingual post carries it once per language block.
- **Image alt text:** the label **before** a real description. A label alone meets the rule and breaks accessibility.

The label goes **at the end, never in the hook**, and the hook carries no AI vocabulary — first-contact copy names the reader's job. Keep it plain, no legal argument.

**Insert the label, then count characters.** Over the limit → shorten the content, never the label. Count by the scheduling tool's rules (some count links at full length and drop line breaks).

## Gate 2 — approval per piece

Create **drafts** only (in a repo: the unmerged PR) — never scheduled, never published. Between draft and publication stands the approver's explicit go, **per piece and per channel**: approval for one post is not approval for the next, and approval for one channel is not approval for another.

## Steps

1. **Audience, channel, language** follow from the topic and the strategy — not the other way round.
2. **Blog first** when there is substance: social posts point to it with their own hook, never the full text.
3. **Before drafting:** website or blog copy → read the brand doc, if any. **Voice:** before drafting in a person's name, read the project's voice archive if one exists (their drafts → yours → what they published); add an entry after each joint text.
4. **One cut per channel**, no copy-paste. Respect each channel's limit, language and norms (e.g. links in the first comment where the platform throttles reach). Manual-only channels stay manual and value-first, never scheduled self-promotion. Videos upload private until approved; a directory or registry submission is public like a post — prepare it, submit after approval. No internal names (personas, code names) in public text. Hashtags: the reader's use case first, the technology after, CamelCase, never a community tag meant for people's own posts.
5. **Critic pass** before the approver (or, for UI copy, the decider) sees any text the Scope table sends to it. Read the brand doc first, if any. Dispatch `critic-brief.md` verbatim (placeholders only) to a read-only agent on `agents.judgment_tier`; it reads the **rendered** text, every language version. Sort its findings; verify every factual suggestion at the source; name what you rejected and why. Then your own de-slop pass; it does not replace the critic.
6. **Graphic:** the house style, if any; check for invented signatures, credits, watermarks and garbled text before use; alt text per Gate 1.
7. **Draft in the scheduling tool** (none configured or unreachable → drafts in a file for the approver; never post). On first use per session, read the tool's schema for the draft status; a queued post publishes itself.
8. **Approval package:** final text per channel **verbatim**, character count against each limit, the label visible in the text, the alt text, what stays manual, and the critic result (findings, adopted, rejected). Then wait.
9. **Archive** what went out (text, channel, date) in the project's posts folder, if any.

## Red flags — stop

| Thought | Reality |
|---|---|
| "The label doesn't fit" | The post is too long |
| "Just a short repost comment" | Agent-drafted and agent-scheduled = labelled |
| "The last post was approved" | Per piece, per channel |
| "I'll only schedule it" | Scheduled is published, later |
| Alt text = "AI-generated image" | Add the description |
| "The label looks odd on this channel" | Agree a shorter wording; never drop it |
| "I'll post to the manual channel too" | Manual channels are the approver's |

**Not for:** commit messages, code comments, internal working docs read only by agents and the decider (run notes, briefs, ledgers, decision records), the site's technical deploy, operating the scheduling tool. READMEs and user docs are in scope; they only skip Gate 1.
