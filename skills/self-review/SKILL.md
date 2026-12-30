---
name: self-review
description: Review your own change with a fresh agent before opening a PR, and settle every finding.
argument-hint: "What to review or focus on, and 'autoaccept' to let the agent decide"
disable-model-invocation: true
license: MIT (LICENSES/eai-agent-toolkit.txt)
---

The session that wrote a change reads its intent, not its text. So a **fresh reviewer**, an agent that has seen none of this session, looks for what would block the merge, and the user settles each finding.

## 1. Pin the change

Review what the user named. Otherwise review the current branch, uncommitted and untracked files included, against its merge base with the open PR's base branch, or else the remote's default branch. Fetch that branch first, and state the target you chose. If the diff is empty, or the fetch or merge base fails, ask the user instead of guessing.

Ask which uncommitted or untracked files don't belong, if any look unrelated.

Write the **intent**: one or two sentences on what the change should achieve, from the ticket, PR or commits. Leave out how it was built and anything it knowingly skips, because either would steer the reviewer.

Done when you can name the target, the merge base, the files under review and the intent.

## 2. Get a fresh review

Start one reviewer in a clean context: a sub-agent, or a new non-interactive run of this tool's own command line. If neither is possible, review the diff yourself and tell the user the result is weaker because the reviewer wasn't fresh.

Give it only the intent, the commands that show the diff, the names of untracked files to read, any focus the user asked for, and this brief:

> Decide whether anything here should block the merge. Read the whole diff, and any surrounding code you need. Don't edit project files or change git state.
>
> Look for:
> - bugs and regressions, including in unchanged code the change now relies on
> - places where the change doesn't do what the intent says
> - things that should have changed too: callers, tests, docs, config, sample data
> - existing patterns the change copies that are themselves wrong
> - new checks or limits that also block harmless cases
> - broken project rules, from AGENTS.md, CLAUDE.md and the contributing or style docs
> - leftovers: debug output, commented-out code, stray files
>
> Report each finding with its file and line and the concrete failure it causes. Skip style nits and speculation. No findings is a valid result. List anything you did not read or could not test.

Keep plans, notes and your own reasoning out of the brief, and tell the reviewer which such files in the project to skip.

## 3. Settle each finding

Before recommending anything, read the cited code and the code around it: reviewers misread too. Then take the findings one at a time. Say what goes wrong in plain words, recommend one of these with a short reason, and wait for the user:

- **Fix**: make the change in the working tree.
- **Dismiss**: record a reason another maintainer could check.
- **Defer**: record where it goes next, such as a follow-up issue. Draft the text, but let the user file it.

If the user says `autoaccept`, take your own recommendations without asking. Still ask before a fix that would redesign the change or widen its scope.

Done when every finding has one of the three, including the ones you disagree with.

## 4. Review the fixes

Fixes are new, unreviewed code. After any fix, start another fresh reviewer with the same brief, the full diff for reference, and the fixes to concentrate on: does each one hold, and what else does it touch? Settle its findings the same way. A finding already dismissed or deferred stays settled unless there is new evidence.

Stop when a round leads to no fixes, or after three rounds unless the user asks for more.

## 5. Report

Run the project's own checks, then give the user a short summary to paste into the PR:

- the outcome in one line: how many findings were fixed, dismissed and deferred
- the commit or working tree that was reviewed, and the target
- one line per finding: location, failure, and what was decided and why
- the check results
- what was not reviewed or tested, including fixes no later round covered

Leave committing, pushing and posting to the user unless they ask.
