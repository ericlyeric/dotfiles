# Active task: trim workflow and allow orchestrator model selection

- Scope: remove duplicated workflow instructions; keep detailed hardware checks in
  verify-change; remove orchestrator and orchestrator-command model pins.
- Non-goals: printer settings, live installation, model calls, deployment or Git delivery.
- Ownership: lead only; preserve existing uncommitted mentor implementation.
- Acceptance: session model survives orchestrator commands; global free default,
  specialist models and opt-in mentor unchanged; no duplicated hardware checklists.
- Verification: `bash ai/opencode/tests/test-harness.sh`, `git diff --check` and
  `bash ai/opencode/install.sh --dry-run` passed. Model precedence checked against
  current OpenCode commands/models docs; no live model invocation performed.
- Result: source complete; no live installation, permission changes or Git delivery.
- Limitations: static instruction checks do not prove model behavior or live
  enforcement; no paid/independent agent review or CI claimed.
