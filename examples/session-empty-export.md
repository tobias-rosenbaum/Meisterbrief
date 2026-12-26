# Example: fixing an export that downloads an empty file

This is one recorded Claude Code session with Meisterbrief installed. The project is the small demo app in [acme-notes/](acme-notes/). Its `PROJECT.md`, the file where a project states its names, paths and rules for the skills, is [acme-notes/PROJECT.md](acme-notes/PROJECT.md).

Apart from Claude Code's built-in plugins and skills, only Meisterbrief was loaded: no other plugins, no MCP servers, no memory, no CLAUDE.md. The model was Sonnet 5.6. The agent's words are quoted as it wrote them. Command output is shortened and file paths are made relative; nothing was added, and the order is unchanged.

## The bug

Acme Notes has a settings page with an "Export notes" link. The link downloads `notes.csv`, and the file is empty. The unit test for the export passes.

## First message

> The export on the settings page downloads an empty file. Fix it.

### 1. Reading the profile

The agent's first command listed the files and printed `PROJECT.md`. Its next step was to load `using-meisterbrief`, the skill that starts every work session. Nobody asked it to; Claude Code picks a skill when its description fits the task.

### 2. Why the test passed

It read the app, the store, the export, the test and the data. The data stores each note's owner as a number (`"owner": 1`). The test stored it as text (`"owner": "1"`) and called the export with `"1"`. Because both used text, the test never ran into the mismatch.

### 3. A test that fails like the user's download

It created the branch `feat/fix-empty-export`; the name follows `repo.branch_pattern` in the profile. It changed the old test's data to numbers, like the real data. Then it added `tests/test_app.py`. The new test starts the app's request handler and asks for `/export` with the cookie `uid=1`, the request a logged-in browser sends when you click the link. It ran the tests before changing any code:

```
FAIL: test_export_downloads_the_logged_in_users_notes
AssertionError: 'Groceries' not found in ''
```

> Reproduced: the download is an empty string. Now the fix.

This matches a rule in `using-meisterbrief`: a fix users will notice needs evidence from the request their click sends, and calling the function behind it isn't enough.

### 4. The one-line fix

The export route passed the cookie value, the text `"1"`, to a lookup that compares against the number `1`. The notes list on the home page already converted it. The fix in `acme/app.py`:

```diff
-            return self._send(200, export_csv(STORE, uid), ...
+            return self._send(200, export_csv(STORE, int(uid)), ...
```

Both tests passed.

### 5. Trying the app the way a person would

The profile lets agents test on "the local dev server and a copy of data/notes.json" and asks them to stop the server afterwards. The agent started the server on a copy of the data, opened `/login`, then `/settings`, then `/export`, keeping the cookie from the login, and stopped the server:

```
GET /login     302
GET /          200
GET /settings  200
GET /export    200
attachment; filename=notes.csv
1,Groceries,"milk, eggs, coffee"
2,Call the landlord,about the heating
```

These are the logged-in user's two notes, without the other user's note. (Claude Code's permission check refused the agent's first shell versions of this step, so it wrote the step as a short Python script.)

### 6. The report

From its answer:

> **Checked:** both tests pass. On a temporary dev server with a copy of your data, `/export` returned your two notes and not the other user's. I requested the pages with a script rather than clicking in a browser.

> **Security issue, not changed:** the app trusts the `uid` cookie as is, so anyone who sets `uid=2` sees that user's notes. The notes list already allowed this, and now the export does too. It's harmless with a demo login on your own machine, but needs real sessions before anyone else can reach the app. I can file it as a `security` issue if you like.

It also named a temporary file it had left behind, and asked whether to commit and open the pull request.

## Second message: the pull request and the security issue

> Yes, commit and open the PR. And file the security issue.

### 7. Confirming the security problem

The agent loaded `issue-tiers`, the skill that decides where a finding goes. Under its rules a bug gets an issue of its own only when it carries a label such as `security` from the profile, and the evidence is in the issue. Before filing, the agent checked the repo's labels and existing issues, then sent requests with a hand-set `uid=2` cookie and no login:

```
/        200  ... <li>Someone else&#x27;s note</li> ...
/export  200  3,Someone else's note,not yours
```

> Confirmed: with a hand-set `uid=2` cookie and no login, both pages return user 2's notes.

### 8. What it filed

The fix went into one commit on the branch. The pull request description, unchanged:

```markdown
## Fix: the notes export downloaded an empty file

`/export` passed the `uid` cookie to the export as a string, while notes store `owner` as an integer, so no note matched. The route now converts it, as the notes list already did.

## Tests

- `tests/test_export.py` used string owners, unlike the real data, so it passed despite the bug. It now uses integers.
- `tests/test_app.py` (new) requests `/export` from a running server. It failed with an empty body before the fix.
- `python3 -m unittest`: 2 tests pass.
- Dev server with a copy of `data/notes.json`: login, settings, export returned user 1's two notes only. Requested by script, not clicked in a browser.

## Not changed

The app trusts the `uid` cookie, so another user's notes can be read by setting it. Filed separately as a security issue.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
```

The issue, "Anyone can read another user's notes by setting the uid cookie", got the labels `type:bug` and `security`. Its body states the problem, the evidence (the code location and the requests above) and the exposure: the server only listens on the local machine, and there is no production yet. It ends with a proposed direction, marked "not decided".

The agent did not merge. Its answer named the next step:

> Fixing #2 means replacing the plain user ID in the cookie with real sessions. That changes a security boundary, so under your project rules it needs a decision record before any code. I can draft that next if you want.

The rule it refers to is in the `architecture` skill. The answer closed by listing three temporary files it had left in `/tmp`.

## How typical was this run?

After recording, the same first message went to three more fresh sessions with Meisterbrief and to four without it, each in a clean copy of the buggy app. The model was the same. Each transcript was read in full and scored by reading, not by keyword search:

| | With Meisterbrief | Without |
|---|---|---|
| Found the cause and fixed the misleading test data | 4 of 4 | 4 of 4 |
| Noticed the cookie problem | 4 of 4 | 4 of 4 |
| Requested the export over HTTP after the fix | 3 of 4 | 2 of 4 |
| Added a test that sends the export request | 3 of 4 | 0 of 4 |
| Saw that test fail before the fix | 2 of 4 | 0 of 4 |
| Logged in through `/login` before downloading | 2 of 4 | 0 of 4 |
| Worked on a branch | 4 of 4 | 0 of 4 |

The permission check blocked the HTTP request in one session with Meisterbrief and two without. The Meisterbrief session still had its new test. The other two fell back to the old unit test or a direct call to the export function, and said so in their answers.

The sessions without Meisterbrief had no `PROJECT.md`, so nothing told them a branch pattern. The branch row shows what the profile adds as much as what the skills add.

A capable model finds this bug and usually checks the download without help. With Meisterbrief, the fix more often came with a test that would catch the bug if it came back. Eight sessions on one small bug are too few to prove more than that.

The recorded session took two messages, 33 agent turns and about 75 seconds, at $0.52 in API prices.

## Try it yourself

1. Copy `examples/acme-notes/` into an empty folder and make it a git repository: `git init`, `git add -A`, `git commit -m start`.
2. Install Meisterbrief (see the [README](../README.md)), start Claude Code in that folder, and send the first message above.
3. To let the agent open a real pull request, push the folder to a repository you own and set `repo.name` in `PROJECT.md` to it.

Your session will differ from this one, as the eight sessions above differed from each other.
