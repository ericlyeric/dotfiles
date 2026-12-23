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
8. Check the project's critical user journeys and protected data, not only builds.
   Record rollback/restore steps and whether they were actually exercised. Use
   disposable data; never test recovery against production without authorization.
9. For hardware or subjective quality, establish a reproducible baseline and
   competing hypotheses. Prepare a small, labeled, controlled comparison batch;
   avoid changing multiple variables blindly. Batch the minimum human observations
   into one request after finishing independent local checks. Physical actions
   that consume materials require explicit authorization and agreed limits.
10. Report software behavior verified, physical/user acceptance verified, and
    remaining uncertainty separately when applicable. Simulations and previews
    cannot establish physical output quality. Missing physical evidence means
    NEEDS REVIEW or BLOCKED, not an unsupported claim of completion.
