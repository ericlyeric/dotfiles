# Project Name

## Purpose

TODO: One sentence describing the application and its users.
Read `docs/brief.md` before planning or implementing features. Treat TODO fields
as unresolved, not requirements to invent.

## Collaboration

- The user owns product scope, user journeys, and acceptance criteria.
- Before a new milestone, agree on scope/non-goals and the smallest vertical slice.
- Ask about blocking ambiguities; surface reversible assumptions without stalling.
- Use the global orchestrator for routine work, architect for significant design
  decisions with approval, and reviewer for meaningful completed features.
- Do not require architecture/review delegation for every small change.
- Record approved design decisions in `docs/decisions.md` and active work in
  `docs/plan.md`. Never treat a proposal as an approved decision.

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
