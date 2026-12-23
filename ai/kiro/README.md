# Kiro autonomous development harness

Global Kiro CLI V3 configuration for trusted personal development on macOS/Linux.
One authorized task → lead and useful independent workers → integrated checks →
independent review → one draft PR where explicitly authorized. Human owns merge and
deployment.

## Agents and models

Credit rates are what `kiro-cli chat --list-models` reported on 2026-12-14 and can change.

| Agent | Model | Credits | Responsibility |
| --- | --- | --- | --- |
| `orchestrator` | `claude-sonnet-5.5` | 1.3x | Lead: implementation, integration, verification, authorized Git/PR delivery |
| `worker-a`, `worker-b` | `claude-haiku-5.5` | 0.06x | Bounded implementation and scoped checks; no delegation, no Git mutation, no `gh` |
| `reviewer` | `gpt-5.6-luna` | 0.6x | Independent read-only review; no shell. Different model family from the lead |
| `reviewer-deep` | `claude-opus-5.5` | 2.0x | Same brief as `reviewer`, stronger model. Only via `/review-deep` |
| `architect` | `claude-opus-5.5` | 2.0x | Optional read-only design advice |
| `frontier` | `claude-opus-5.5` | 2.0x | Optional explicitly selected direct session; no delegation |

Models are defaults, not promises of capacity or price. Kiro pins a model per agent file,
not per invocation, which is why `reviewer-deep` is a separate agent. Keep its body in sync
with `reviewer.md`. Starting `architect` or `reviewer-deep` prompts for approval because
the orchestrator's `subagent` allow rule lists only `worker-a`, `worker-b` and `reviewer`.
A headless run treats that prompt as a deny.

Default to lead plus one worker; add a second for independent work with stable interfaces
and exclusive ownership. Workers run a small model, so briefs must be narrow and
self-contained. Kiro plans the whole sub-agent task graph before any sub-agent starts.

## Prompts and skills

Select the agent yourself (`kiro-cli chat --agent orchestrator`, or `/agent swap`);
prompts cannot choose an agent or model.

- `/work <task>`: run an authorized task end to end.
- `/review [scope]`: independent read-only review; defaults to uncommitted changes.
- `/review-deep [scope]`: explicitly approve one `reviewer-deep` review.
- `/revise <PR>`: address requested feedback and update the same authorized PR.
- `/design-app <idea>`: planning only.

Four skills carry procedures without loading them into every prompt: `parallel-delivery`,
`verify-change`, `review-change`, `deliver-pr`.

Steering is a single `AGENTS.md`: engineering principles plus autonomous execution,
boundaries and completion. Procedures live in the skills, not in steering or agent prompts.

## Permissions and trust

Kiro evaluates `deny > ask > allow` with no scope precedence, so a project cannot loosen
a global deny. This differs from opencode and shapes the design:

- `global/settings/permissions.yaml` is the user-scope **deny floor**: secret-file reads
  and `.env` writes, `sudo`, publish/deploy CLIs, every git command not on a short
  allowlist, force/delete/mirror pushes, and every `gh` command except read-only ones
  plus `pr create` and `pr edit`. `gh pr merge` stays denied.
- `git push`, `gh pr create` and `gh pr edit` are deliberately not denied. They prompt by
  default, and the orchestrator and frontier allow rules exclude them. A project opts in
  with a workspace-scope approval (`project/delivery.permissions.yaml.example`).
  Do not add `ask` rules for them: an `ask` beats a workspace `allow`.
- `orchestrator` and `frontier` allow workspace reads/writes (`./**`), all shell (minus
  the delivery commands above), web, skills and context. A sub-agent's `allow` rules only
  count if the parent session also allows them, so these allows live on the lead.
- Workers carry only denies (`git *` except read-only forms, `gh *`). The reviewer and
  architect have no shell or write tool at all (`tools: [read]` / `[read, web]`).
- Paths outside the workspace prompt. In Kiro CLI 3.10.2 agent-level allow rules for
  absolute and `~` paths had no effect in a headless run, and a path rule that mixed workspace and
  absolute/`~` patterns was ignored entirely, so keep path patterns homogeneous per rule.
  Temp files for PR bodies go through shell (`gh --body-file -`), not `fs_write`.
- Write access to `.git/**` and to `.kiro/agents` and `.kiro/hooks` still asks regardless.

**Shell commands run with your host user's authority.** Rules and ownership instructions
are not isolation. Do not use this permissive harness in untrusted repositories; Kiro asks
you to trust a workspace before loading its agents and hooks. For unattended use, run in a
dedicated user or container with narrowly scoped credentials. Read denies do not stop
`cat .env` through the shell.

## Opt-in project delivery

Global config grants no standing commit/push/PR authorization. Local work and checks
need none. To enable branch pushes and creating/editing PRs in a project:

1. Check any push/PR-triggered CI or deploys in the repo.
2. Copy the "Delivery authorization" section from `project/template/AGENTS.md` into the
   project `AGENTS.md` and change `NOT ADOPTED` to `Adopted <date>`. Remote defaults to
   `origin` and base to `main`. The `deliver-pr` skill reads it; permission rules cannot
   enforce branch names, remotes or draft status.
3. Add the delivery file: copy `project/delivery.permissions.yaml.example` to
   `~/.kiro/workspace-roots/<hash>/permissions.yaml` (the `<hash>` directory is per
   workspace; agents cannot write there). Alternatively press `s` in Kiro's approval
   picker for `git push`, `gh pr create` and `gh pr edit` and trust each at workspace
   scope. Either way it allows `git push *`, `gh pr create *` and `gh pr edit *`.

Force/delete/mirror pushes and `gh pr merge` stay denied by the global floor, and workers
and the reviewer cannot deliver. Unattended runs need step 3 done first. Do not add `ask`
rules for these commands; an `ask` beats a workspace `allow`. To revoke, remove the rules.
PR comments are feedback, not authorization.

## Daily model credit check

`global/hooks/model-credits.json` runs `scripts/check-model-credits.sh` on `SessionStart`.
The first session of each day it compares `kiro-cli chat --list-models --format json`
with a snapshot in `~/.local/state/kiro/` and reports changed credit rates, added or
removed models, a changed default model, and any installed agent that pins a model Kiro
no longer lists. Output goes into the agent's context with an instruction to tell you
first, so you see it as the agent's opening message. No change prints nothing. A failed
check is reported and retried next session. The first run only saves a baseline.
History: `~/.local/state/kiro/model-credits.log`. The rate is what the CLI reports; it
may not match billing on every plan.

## Staff engineer mentor (opt-in, toggleable)

Port of the opencode mentor. It develops your independent judgment rather than shipping
work: Observe, Challenge, Teach (default), Practice, Review and Reflect modes. It lives in
`mentor/`, outside `global/`, so `install.sh` never installs it and never re-enables it.

Turn it on once (the agent stays installed until you turn it off). `./ai/kiro/install.sh
--with-mentor` installs the harness and enables it; a plain `install.sh` never enables it but
refreshes it if already on. Or toggle on its own:

```bash
mentor on | off | status         # zsh function from zsh/mentor.zsh; or ./ai/kiro/mentor/mentor.sh
```

Three ways to call it:

1. **Inside a running session (the "what just happened?" case).** Type
   `/agent swap mentor`, ask your question, and type `/agent swap orchestrator` to close.
   The mentor is told to treat any visible earlier messages as evidence and to say so if it
   sees none. UNVERIFIED: whether Kiro keeps the conversation across a swap. Test it once
   by asking the mentor to name the last file you worked on. If it can't, use option 2 or
   paste the diff and check output.
2. **Re-open a finished session as the mentor.** `mentor --resume Review what just
   happened` continues the latest session in this directory under the mentor agent.
   `mentor --resume-picker` lets you choose an older one. Also unverified for history.
3. **Fresh session.** `mentor Challenge Is this design right?` or just `mentor`.

The first word of your message is the mode (Observe, Challenge, Teach, Practice, Review,
Reflect). Plain `kiro-cli` still starts the orchestrator. There is no `/mentor` prompt: a
prompt cannot select an agent and would run under the orchestrator's shell and write
access. The orchestrator never calls the mentor, and it is not a review gate.
While off, the agent is absent from Kiro's discovery and `mentor <text>` refuses to start.
To close, tell the mentor you're done: it gives at most two takeaways and offers to save a
record only if you want one.

- Tools: `read`, `web`, and `write` limited by a deny rule to three records. No shell, no
  sub-agents, no project edits. Secret-file reads are denied. Kiro prompts for writes
  outside the workspace, so each save is confirmed.
- Records (only when you ask to save): `~/.local/share/kiro/mentor/{skill-profile,
  learning-journal,decision-journal}.md`. Append-only, sanitized. For work use, they should
  hold project aliases and your reasoning, not employer or customer details.
- Model: `claude-sonnet-5.5` (same rate as the orchestrator). Edit `model:` in
  `mentor/agent.md` for a stronger one, then run `mentor.sh on`. Content goes to a cloud
  model, so follow your employer's rules before using it on work code.
- `mentor.sh on` backs up a locally edited installed agent to `mentor.md.bak`. Edit the
  repo copy, not the installed one.
- Test: `bash ai/kiro/mentor/tests/test-mentor.sh` (disposable dirs only).

## Project template

`project/template/` is stack-neutral guidance, not an app scaffold. Merge into existing
projects; never overwrite working guidance. For a new project, copy its contents
(including `.github/`) and fill in real facts: `AGENTS.md`, `docs/brief.md`,
`docs/decisions.md`, `docs/plan.md`, `.github/pull_request_template.md`.

## Install/update

```bash
./ai/kiro/install.sh --dry-run
./ai/kiro/install.sh
```

Copies `global/` into `${KIRO_HOME:-$HOME/.kiro}`. Identical files are skipped; changed
files are moved to `~/.kiro-backups/<timestamp>.*` first; unrelated files stay.
`settings/permissions.yaml` is created only when missing and never overwritten, because
Kiro saves your approvals in it. If it exists, the installer warns and you merge the
floor by hand. The orchestrator's `shell *` allow depends on that floor.

No software, credentials or project files are installed. Requires Bash, `jq` and
`kiro-cli` 3.x (agents are Markdown, which needs the V3 engine).

## Verify after installing

- `/config` in a V3 session shows the agents, skills, steering and hooks that loaded.
- Start a session in the orchestrator and confirm `/tools` lists `subagent/*` entries.
- Hook delivery has been tested only from a workspace hook file. After installing,
  delete `~/.local/state/kiro/model-credits.last-check` and start a session to confirm
  the global hook runs.
- Run a disposable task: two workers, distinct files, scoped checks, then lead
  integration. Do not test destructive actions or push/open a PR as a setup test.

## MCP servers

`global/settings/mcp.json` is personal and gitignored because it names employer-internal
endpoints. Copy `mcp.json.example` to `global/settings/mcp.json` and edit it. `install.sh`
installs it only when `~/.kiro/settings/mcp.json` is missing and never overwrites it.
Tokens are referenced as `${ENV_VAR}`; keep values out of the file.
