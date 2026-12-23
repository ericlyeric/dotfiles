# Project Name

## Purpose

TODO: One sentence describing the application and its users.
Read `docs/brief.md` before planning or implementing features. Treat TODO fields
as unresolved, not requirements to invent.

## Collaboration

- The user owns product scope, user journeys, and acceptance criteria.
- A requested task authorizes routine implementation planning and execution.
  Before a materially new product direction, agree on scope/non-goals.
- Ask about blocking ambiguities; surface reversible assumptions without stalling.
- Use the global orchestrator for routine work, architect for significant design
  decisions with approval, and reviewer for meaningful completed features.
- Do not require architecture/review delegation for every small change.
- Record significant approved decisions in `docs/decisions.md` and substantial
  active work in `docs/plan.md`. Never treat a proposal as an approved decision.
- Default to one implementation agent; delegate only when independent work with
  stable interfaces outweighs briefing, coordination and integration cost.
  Lead owns shared interfaces, dependencies/lockfiles, migrations, services, Git,
  delivery and the task record. Assign exclusive file ownership.
- Workers run scoped checks; lead verifies the integrated result. Coordinate ports,
  disposable databases and generated files; serialize shared mutable checks.

## Architecture

- Platforms: TODO (web, iOS, Android; minimum supported versions/browsers).
- Stack and package manager: TODO (agree before scaffolding).
- Major components, responsibilities, and integration boundaries: TODO.
- Data ownership, authentication/authorization, and offline/sync strategy: TODO
  or explicitly not applicable.
- Deployment/distribution and environment strategy: TODO.

## Conventions

- TODO: Project-specific conventions not obvious from the code.
- Follow established repository patterns; avoid unrelated refactoring.
- Prefer vertical slices and shared domain logic over premature abstraction.
- Build accessible, responsive UI with loading, empty, error, and success states.

## Constraints

- TODO: Compatibility, privacy, security, accessibility, and performance needs.
- No secrets or real user data in prompts, fixtures, logs, or committed files.
- Enforce authorization server-side where a backend exists.
- Ask before new paid services, destructive migrations, or production changes.

## Safe-to-use contract

Fill only relevant fields with project facts; unresolved fields are not permission
to invent requirements. Keep this short for personal/family projects.

- Critical user journeys (two or three) and observable acceptance criteria: TODO.
- Data that must never be lost or exposed, and access boundaries: TODO.
- Important failure scenario and expected recovery behavior: TODO.
- Backup location/policy, restore steps and last restore verification: TODO or N/A.
- Known-good version/configuration and rollback steps: TODO.
- Changes requiring explicit approval (including production/data/hardware effects):
  TODO; existing global restrictions still apply.

## Verification

- Install: TODO.
- Development: TODO.
- Type check: TODO.
- Lint/format: TODO.
- Unit/integration tests: TODO.
- Web E2E / mobile smoke tests: TODO.
- Production build: TODO.

Replace TODOs with real commands once the stack exists; never run placeholders.
Verify acceptance criteria and important failure paths. For web, check keyboard
access and mobile/desktop layouts; for mobile, check relevant iOS/Android behavior,
permissions, network loss, navigation/back, and safe areas. Report untested device
or simulator behavior explicitly. Finish with changed files, checks, and risks.
Use verify-change for recovery checks and controlled physical-output comparisons
when relevant; report untested acceptance or recovery steps explicitly.

## Delivery authorization (opt-in; inactive until adopted)

No standing delivery authorization is granted by copying this template.
Before adopting it, confirm:

- Repository remote: TODO (exact owner/repository and remote).
- Base/protected branches: TODO.
- Push/PR-triggered CI, deployment and paid-resource effects: TODO.

After the owner explicitly adopts a policy for the confirmed remote, record its
scope and date here. Suggested scope: the lead may create ai/<task> branches,
commit task-only changes, push those branches and create/update one draft PR per
requested task without repeated approval. Never merge, force-push, delete remote
branches, release, change repo settings, deploy or spend money.

Use `deliver-pr`; read relevant review comments when asked and update the same PR.
Adopt the permission exceptions in `ai/opencode/project/delivery.opencode.jsonc.example`
from the dotfiles harness only after checking automation side effects. Those rules
enable commands; they do not enforce branch names or grant user authorization.
