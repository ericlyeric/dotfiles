---
name: parallel-delivery
description: Coordinate substantial implementation with independent workers, exclusive file ownership and final integration.
---

1. Inspect the request, project guidance and existing changes. Establish acceptance
   criteria, shared contracts, authorization and actual dependencies.
2. Keep small/inseparable work with the lead. Otherwise split useful independent
   work. Default to lead plus worker-a; add worker-b when another task is ready.
   Do not delegate merely to occupy slots. Workers run a smaller model: keep
   assignments narrow. Plan the full task graph before starting any worker; Kiro
   cannot change it once running.
3. Each brief includes context, objective, non-goals, allowed/forbidden paths,
   interfaces, prerequisites, acceptance criteria, checks and expected report.
4. Stabilize shared interfaces before dependent work. Lead owns shared contracts,
   manifests/lockfiles, migrations, installation, Git and delivery. Assign exclusive
   write paths; stop/reassign before changing ownership. Ownership is advisory,
   not isolation or a scheduler.
5. Launch ready independent tasks before waiting using supported background tools.
   Lead implements unowned work. Start dependents when prerequisites finish.
   Never claim concurrency if calls executed serially.
6. Children may share the checkout. Use isolated worktrees for independent features
   where needed; coordinate ports, generated files and disposable databases.
   Serialize shared mutable checks and repository-wide autofix.
7. Workers implement and run scoped checks, reporting blockers to the lead.
   Resolve/reassign blocked work and continue independent tasks.
8. Inspect all changed files and worker reports. Run verify-change on the combined
   result and review-change for substantial/risky changes. Fix confirmed findings.
9. For substantial work keep docs/plan.md short and lead-owned: goal/acceptance,
   authorization, branch/base, ownership, decisions, check evidence and blockers.
   Do not maintain a second overlapping task log.
10. Use deliver-pr where authorized. Report status, actual evidence and limitations.
