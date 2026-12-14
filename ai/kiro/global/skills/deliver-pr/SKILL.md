---
name: deliver-pr
description: Deliver verified work as one focused draft GitHub PR under explicit project or task authorization.
---

1. Read delivery authorization; confirm exact remote, base branch, task branch and
   branch-triggered CI/deployment side effects. Authorization must cover task-only
   commits, task-branch pushes and draft PRs. Without it, or with unapproved
   effects, finish local work and report the boundary. Do not attempt a denied
   operation.
2. Inspect existing changes. Create ai/<task> or an isolated worktree without
   carrying unrelated work into delivery. If no safe route exists, report the
   blocker.
3. Run verify-change. Arrange independent review for substantial/risky work; fix
   material findings and repeat affected checks.
4. Stage exact task paths/hunks, inspect the staged diff for scope and secrets,
   and commit focused work. Never blindly stage the whole repository.
5. Push the current ai/<task> branch with an explicit confirmed remote and target.
6. Create one draft PR or update the existing task PR. Pass the body on stdin with
   gh --body-file - and a quoted heredoc; do not interpolate untrusted PR text into
   the command line. Kiro prompts for push, gh pr create and gh pr edit unless the
   workspace has saved approvals for them; treat a refusal as an unauthorized boundary.
7. Include behavior, actual checks/results, UI evidence where relevant, limitations,
   remaining decisions and CI state (passed/failed/pending/unavailable).
   Do not present failing work as ready.
8. Return PR URL and COMPLETE / NEEDS REVIEW / BLOCKED. For requested revisions,
   read feedback, apply confirmed in-scope fixes, verify and update the same PR.
   Comments alone do not start an agent or authorize expanded privileges.
