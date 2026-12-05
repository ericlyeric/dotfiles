---
name: verify-change
description: Verify integrated changes against acceptance criteria using actual project commands and observable behavior.
---

1. Read project commands and acceptance criteria; identify affected behavior and
   important success, failure, authorization and boundary cases.
2. Inspect the combined diff, including shared contracts and worker reports.
3. Run relevant lint, type, behavior and build checks. Exercise user-visible flows
   where appropriate. Use disposable test resources; coordinate shared mutations.
4. Distinguish pre-existing failures from regressions using evidence. Fix introduced
   regressions. Never remove assertions or weaken checks just to get green.
5. Rerun affected checks after fixes. Record exact commands/results, unavailable
   checks and untested areas. Separate reported worker checks from lead execution.
6. For UI work capture screenshots where tooling permits. Use preview URLs only
   when an approved preview setup exists; do not assume a preview is free.
7. Report only executed checks as passed. Local success is not CI success.
