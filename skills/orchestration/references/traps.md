# Operating traps of parallel runs

Each trap cost a real run. The main session reads this before the first dispatch and copies the relevant lines into the common brief.

## Agents and sessions

- **A session limit kills every running lead mid-call — repeatedly.** Verify on-disk state (worktree commits, uncommitted edits, no half-written canonical file), then resume **the same agent** with the exact state; it keeps its context. Brief leads to commit early. The main session's own turn dies too, and the decider's next message resumes it: end every turn with a status the decider can act on. Size waves so a lead's remaining work fits about three hours. Integrators and adversarial agents die too — check canonical files for half-written edits before resuming them.
- **The harness may refuse a lead's report write.** Brief leads to write the report with a shell heredoc and, failing that, to return the full text; the main session persists it verbatim.
- **Subagents cannot write to the forge.** A permission system rightly refuses a helper's issue edits as external writes: a coordinator's message is not the user's consent. Have helpers **compile** lines into a run-folder file; sweep it for security wording that must stay private (an unfixed weakness is fixed or held, never described in public); get the decider's go once; then the main session files them — fetch, append, push, re-read and diff, one issue at a time.

## Files, paths and processes

- **Run-folder appends use absolute paths.** The shell cwd resets between calls; relative appends land in the wrong tree. Same family: a merge issued in the wrong worktree reports "already up to date" and merges nothing — read the tip of the integration worktree after every merge.
- **Each lead gets its own scratch subfolder**, its own stack name and ports. Leads spawned from one session share its scratch directory and overwrite each other's helper files.
- **Kill by PID, never by pattern — dev servers and gates alike.** A lead's dev server outlives the lead, the merge and even the worktree's removal (it re-creates build folders in the deleted directory). Before removing worktrees, list dev-server processes with their working directory and kill by PID each one inside a worktree. A lead that ended its stuck gate by pattern killed two other leads' identical gates (read as red gates). Brief leads: stop your dev server before your final message; kill only PIDs you started and recorded.

## Evidence that lies

- **A replay reproduces the stack's provider settings, not only its model.** A byte-identical replay on the right model measured 0/15 defects where the delivery path had 3/3: the replay ran with reasoning on, the stack with it off. The call log did not record the switch — **latency** did. Brief measuring leads: load every provider flag from the stack's environment, record the reasoning setting per run, compare latency with the real path before trusting a negative result.
- **End-to-end green on a lead's bare dev server is not CI.** Locally an unstubbed request fails silently; in CI it reaches a real shared backend carrying state other specs wrote. Before the PR, run the end-to-end lanes once in CI's shape (CI env file, a scratch compose project with remapped ports, CI's order).
- **Agent-facing promises are proven through the real tool-call path.** A framework can wrap exceptions into text-only errors, dropping a structured field the guide told agents to read; unit tests that call the function directly stay green. A field an agent must branch on goes into the error *text* and gets a seam test through the real call path.
- **Run new tests once on CI's interpreter version.** A test that left a server connection open passed locally and hung CI on the older version.
- **A delivery run on a scratch stack pins the leading branch.** The stack mounts the worktree, so a fix committed mid-run reloads the server under the running agent. Hold edits until the run ends, or tell the agent the reload time. **Count spend from the stack's own call log**, not from the agent's report (a discarded first pass also spends).
- **A finding from the tier names a surface.** Before fixing, trace the text the tester saw to the component that rendered it, and the turn to the branch that produced it. If the decider's premise changes, correct it before they rule.
