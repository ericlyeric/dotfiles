# OpenCode harness

Global OpenCode configuration for macOS and Linux.

## Models and routing

| Role | Model | When |
| --- | --- | --- |
| Orchestrator / routine cloud work | `opencode/deepseek-v4.1-flash-free` | Planning with you, routine implementation, integration, verification |
| Local worker | `ollama/qwen3.5:9b` | Bounded, low-risk edits with clear acceptance criteria |
| Frontier worker | `openai/gpt-6.1-sol#medium` | Hard debugging, security-sensitive work, complex implementation |
| Architect (read-only) | `openai/gpt-6.1-sol#medium` | Significant design milestones, with approval |
| Reviewer (read-only) | `opencode/deepseek-v4.1-flash-free` | Independent feature/release review |

DeepSeek is a reasonable starting point, not a claim that it wins every coding
benchmark. Its free endpoint is currently listed in the OpenCode catalog, and the
[Console documentation](https://opencode.ai/docs/console/models#free-models)
states zero retention and no training use. Free availability is temporary and
capacity is not guaranteed. Recheck pricing, availability, and privacy terms
before relying on any cloud endpoint for sensitive work. Hy4 flash Free is another
currently listed option with the same documented privacy policy; it is not an
automatic fallback.

The initial prompt runs on the selected session model. The orchestrator routes
bounded work through model-specific subagents; this is prompt-guided delegation,
not a deterministic pre-request model router. Routine cloud work stays in the
parent to avoid extra calls and context handoffs. Paid frontier/architect
delegation requires approval. Edit/shell/external-directory approval remains
enabled. The local worker cannot run shell commands; the orchestrator verifies
its changes. Architect and reviewer cannot edit, run shell commands, or delegate.
The parent supplies review diffs and test results.

Use architecture advice before expensive-to-reverse decisions, and independent
review after meaningful slices or before release. Neither role is needed for
every small change; a permanent multi-agent team adds cost and coordination.
Model review does not replace tests, device checks, or security audits.

## Daily workflow

- `/route <task>` — explicitly select the free-cloud orchestrator.
- `/local <task>` — explicitly select the local model in the current session.
- `/frontier <task>` — explicitly select GPT-6.1 Sol in the current session.
- `/design-app <idea or milestone>` — collaborative planning; no implementation
  until you approve the plan, and approval before paid architecture delegation.
- `/review-app [scope]` — gather context and request independent free review.
- `/review-deep [scope]` — explicitly approve one frontier review using the
  reviewer's read-only permissions.

Primary agent selection alone does not necessarily change a session's stored
model. These commands select both. Existing sessions retain their agent/model;
use `/route` to adopt the default workflow. `/frontier` stays on frontier until
you switch back; use `/route` afterward if appropriate.

For a fresh local session, explicitly select the local agent and model before
submitting context:

```bash
opencode run --agent local --model ollama/qwen3.5:9b "Your bounded task"
```

Routing from a cloud parent to a local child does **not** keep the initial prompt
local. `/local` does not undo earlier cloud transmissions or guarantee that
OpenCode maintenance features/plugins never use cloud services. For strict
offline use, restrict cloud access separately and verify the active configuration.
The harness tells the agent to stop on unavailable models rather than silently
substitute paid ones, but this is not a provider-level spending cap. OpenCode may
choose another default if the configured model is unavailable; check `/models`.
Use provider billing limits for a hard budget.

## Project template

`project/template/` is a stack-neutral web/mobile project harness, not an app
scaffold. It deliberately inherits global models/agents and adds no project
OpenCode configuration. It is never installed into an existing app automatically.

For a **new project with no conflicting files**, copy the template contents to its
root. For an existing project, merge manually; do not overwrite its guidance.
Fill in:

1. `docs/brief.md` — users, journeys, platforms, MVP/non-goals, acceptance criteria.
2. `AGENTS.md` — actual stack, conventions, constraints, and verification commands.
3. `docs/decisions.md` — only significant, approved design decisions.
4. `docs/plan.md` — approved milestone, small vertical slices, checks and risks.

Start with `/design-app`. Agree on the brief and design with the user, implement
one end-to-end slice, verify it, then review at meaningful milestones. Do not
assume React Native, Flutter, native apps, or a specific web/backend stack until
the requirements justify the choice. Leave non-applicable sections out.

## Install or update

Install OpenCode separately, clone this repository, then run from the repository root:

```bash
./ai/opencode/install.sh --dry-run
./ai/opencode/install.sh
```

The script works from any directory. It copies everything under `global/` into
`${XDG_CONFIG_HOME:-$HOME/.config}/opencode/`, including:

- `opencode.jsonc` — models, permissions, and agent configuration.
- `AGENTS.md` — global engineering preferences.
- `agents/` — file-based agent instructions.
- `commands/` — explicit routing, planning, and review shortcuts.

After editing the harness in this repository (or pulling updates), rerun the
same command. Identical files are skipped. Changed files and existing symlinks
are moved into a unique directory under
`${XDG_CONFIG_HOME:-$HOME/.config}/opencode-backups/` before replacement.
Unrelated files are preserved. Files removed or renamed in `global/` must be
removed manually from the installed directory.

If an existing `opencode.json` is present, installation stops to avoid loading
competing JSON and JSONC configs. Move it aside after preserving any settings
you need, or merge those settings into this repository's `global/opencode.jsonc`.

OpenCode reloads configuration changes automatically; use `/reload` if needed.

## New-machine requirements

- Bash and standard macOS/Linux command-line utilities.
- OpenCode installed separately; provider authentication stays machine-local.
- For the configured `local` agent: Ollama serving at `localhost:11434` with
  `qwen3.5:9b` available (`ollama pull qwen3.5:9b`).
- Access to the configured OpenCode and OpenAI models for the other agents.
  Use `/connect` if either is unavailable. For OpenAI, choose ChatGPT sign-in
  with an eligible plan or your API account; plan limits/API billing still apply.
  Check availability with `/models`. Credentials remain machine-local.

The installer does not install software, download models, copy credentials, or
touch the project templates under `project/`. Do not commit secrets.
