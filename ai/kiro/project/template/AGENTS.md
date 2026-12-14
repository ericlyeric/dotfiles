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
- Use the orchestrator agent for routine work, architect for significant design
  decisions with approval, and reviewer for meaningful completed features.
- Do not require architecture/review delegation for every small change.
- Record significant approved decisions in `docs/decisions.md` and substantial
  active work in `docs/plan.md`. Never treat a proposal as an approved decision.
- Parallel work follows the `parallel-delivery` skill.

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
Enable delivery commands only after checking automation side effects: when Kiro
prompts for `git push *`, `gh pr create *` or `gh pr edit *`, trust each at
workspace scope (see `ai/kiro/project/delivery.permissions.yaml.example`). Saved
approvals enable commands; they do not enforce branch names or grant user authorization.
