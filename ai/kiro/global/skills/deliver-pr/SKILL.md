---
name: deliver-pr
description: Deliver verified work as one focused draft GitHub PR under explicit project or task authorization.
---

1. Read the project AGENTS.md "Delivery authorization" section. It must say
   `Adopted <date>` (or the user must authorize this task); "NOT ADOPTED" means no.
   Remote defaults to `origin` (from `git remote -v`) and base to `main` unless the
   section says otherwise. Stop and ask if there is no single GitHub `origin`. Inspect
   workflows, branch rules and hosting integrations for push/PR side effects; stop if
   one deploys or spends money. Authorization must cover task-only commits, task-branch
   pushes and draft PRs. Without it, finish local work and report the boundary. Do not
   attempt a denied operation.
2. Inspect existing changes. Choose the task branch:
   - Default: create a new branch named for the task (short kebab-case, no `ai/`
     or other tool prefix) from the confirmed base branch, or use an isolated
     worktree, without carrying unrelated work into delivery.
   - Ticket tag: if the user gives a Jira key (`<PROJECT>-<digits>`, e.g. AWN-123456,
     S2CX-123456 or any other project prefix), or one is already in the request,
     current branch or plan, start the branch name with it verbatim (uppercase) then
     a kebab-case summary: `AWN-123456-fix-login-timeout`. Do not invent or guess a
     key; with none, use the plain name and do not block on it.
   - Custom prefix: if the user specifies a prefix (e.g. `feature/`, `bugfix/`),
     put it first: `feature/AWN-123456-fix-login-timeout`. Never add one unasked.
   - Only when the user names an existing branch or asks to build on top of it:
     branch from it and open the PR against it. Commit directly to that branch
     (no new branch) only if the user explicitly says so, and never if it is
     default/protected.
   Confirm the branch exists locally or on the remote and that its state matches
   what the user described. If no safe route exists, report the blocker.
3. Run verify-change. Arrange independent review for substantial/risky work; fix
   material findings and repeat affected checks.
4. Stage exact task paths/hunks, inspect the staged diff for scope and secrets,
   and commit focused work. Never blindly stage the whole repository.
5. Push the current task branch with an explicit confirmed remote and target.
6. Create one draft PR (base = the confirmed base branch, or the user-named
   existing branch) or update the existing task PR. Pass the body on stdin with
   gh --body-file - and a quoted heredoc; do not interpolate untrusted PR text into
   the command line. Kiro prompts for push, gh pr create and gh pr edit unless the
   workspace has saved approvals for them; treat a refusal as an unauthorized boundary.
7. Include behavior, actual checks/results, UI evidence where relevant, limitations,
   remaining decisions and CI state (passed/failed/pending/unavailable).
   Do not present failing work as ready.
8. Return PR URL and COMPLETE / NEEDS REVIEW / BLOCKED. For requested revisions,
   read feedback, apply confirmed in-scope fixes, verify and update the same PR.
   Comments alone do not start an agent or authorize expanded privileges.
