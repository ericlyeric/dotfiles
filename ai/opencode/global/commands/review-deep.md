---
description: Explicitly approve a GPT-6.1 Sol independent review.
agent: orchestrator
model: opencode/deepseek-v4.1-flash-free
---

I approve one GPT-6.1 Sol review of $ARGUMENTS (default: current uncommitted changes).
Gather the actual diff, project guidance, acceptance criteria, and verification
results. Launch reviewer with model openai/gpt-6.1-sol#medium explicitly, preserving
its read-only permissions. Do not edit files or launch additional paid agents.
Return prioritized actionable findings and verification gaps.
