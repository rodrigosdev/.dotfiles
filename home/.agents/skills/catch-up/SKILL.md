---
name: catch-up
description: Summarize an existing coding thread and assess whether its work is still needed when the user says 'catch up' or 'catch me up'.
---

# Catch Up

Treat a plain catch-up request as a status check. Assess the work and give the
summary below. Only take follow-up actions the user has authorized. Never merge
or close a teammate's PR. Use `leaving-pr-comments` for every GitHub comment.

## Check if the work is still needed

Fetch latest `origin` and verify against live GitHub and the current default
branch:

- Was our PR already merged or closed?
- Does the problem still exist on the default branch (not fixed, removed, or
  obsoleted by newer architecture)?
- Is a core teammate already further along (merged fix or further-along open
  PR)?
- Is it still significant enough to deserve the user's attention?

Recommend **DROP** only when the evidence is clear. Recommend **CONTINUE** when
the work is still needed or the evidence is mixed.

## Summary

Explain the problem and why it matters in one sentence. Link the PR or issue
and report what's built, rebase or rework status, and current CI and reviews.
List up to three blockers or remaining tasks. Recommend one next action or
decision. Omit the commit log and diff play-by-play.

Stop here unless the user also asked for follow-up work. Apply only the
authorized steps below, then report what changed.

## DROP when authorized

1. **Close:** Close this thread's open PR(s) and obsolete issues we opened,
   with a one-line reason. If closing in favor of a teammate's *open* PR, leave
   the shared bug/feature issue open for their PR to close.
2. **Notify:** If closed in favor of a teammate's open PR, comment on their PR
   saying ours (link it) was closed in favor of theirs and asking them to let
   the user know directly if theirs won't merge.
3. **Clean up:** Stop task-started processes and resources (dev servers,
   watchers, tunnels, preview processes, temp databases/branches) strictly by
   recorded handle (task ID, PID after checking its command line, DB/branch
   name). Never identify resources by port, process name, or pattern. Leave
   shared data, unhandled items, and user-owned dirty worktree files untouched
   and note them. In T3 Code, call `unwatch_pull_request` if watching.
4. **Settle:** If every close and comment succeeded, call `t3_thread_organize`
   with `settle` as your last tool call when in T3 Code, then post a brief
   receipt. On any failure, report the blocker and leave the thread unsettled.

## CONTINUE when authorized

Leave the thread unsettled. If the user asked to update the PR, use
`modernize` to check for changes to APIs, invariants, or paths since divergence.
If the implementation no longer fits, explain the smallest credible rewrite
before pushing anything. Otherwise verify the rebase with `git range-diff` and
focused checks. For an authorized push, use `--force-with-lease` against the
pre-rebase head SHA. With no PR, rebase only a clean local branch and leave
uncommitted edits untouched.
