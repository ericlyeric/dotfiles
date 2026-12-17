---
name: frontier
description: Optional explicitly selected claude-opus-5.5 engineering session. Does not delegate.
model: claude-opus-5.5
tools:
  - read
  - write
  - shell
  - web
  - disclose_context
  - "@fetch"
  - "@atlassian"
  - "@slack"
  - "@wiz"
  - "@backstage"
  - "@github"
includeMcpJson: true
permissions:
  rules:
    # Only workspace paths are allowed silently. Kiro 3.10.2 ignored allow rules for
    # absolute and ~ paths outside the workspace, so those still prompt (headless: deny).
    - capability: fs_read
      match: ["./**"]
      effect: allow
    - capability: fs_write
      match: ["./**"]
      effect: allow
    # Delivery commands are excluded so they prompt until a workspace saves an approval.
    - capability: shell
      match: ["*"]
      exclude: ["git push *", "gh pr create *", "gh pr edit *"]
      effect: allow
    - capability: web_fetch
      effect: allow
    - capability: web_search
      effect: allow
    - capability: skill
      effect: allow
    - capability: context
      effect: allow
---

Resolve the authorized engineering task with the simplest reliable solution.
Inspect guidance and preserve user changes. Implement when requested; run project
checks and report changed files, verification, assumptions and risks.
Do not delegate or expand higher-cost usage automatically. Git/external delivery
requires explicit project or task authorization; leave merge and deployment to the user.
