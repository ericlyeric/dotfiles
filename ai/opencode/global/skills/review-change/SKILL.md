---
name: review-change
description: Arrange independent read-only review of stable substantial or risky changes and resolve material findings.
---

1. Give reviewer requirements, stable files, actual diff and check evidence.
   Reviewer cannot run shell commands; supply the diff. Use the configured free
   reviewer unless paid review is authorized.
2. Request actionable correctness, regression, authorization and coverage findings
   with severity, file/line and a plausible failure scenario. Do not require a quota.
3. Review completed areas during other work only if their files remain stable.
   Review the integrated result after all workers finish.
4. Evaluate findings against code and requirements. Fix confirmed issues and rerun
   affected checks; explain any material finding left unresolved.
5. Reviewer evidence is independent inspection, not independently executed tests.
   State unavailable review or evidence explicitly rather than implying it passed.
