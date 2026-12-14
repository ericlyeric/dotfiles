# OpenCode autonomous development harness

Global OpenCode V2 configuration for trusted personal development on Linux/macOS.
One authorized task → lead and useful independent workers → integrated checks →
independent review → one draft PR where explicitly authorized. Human owns merge
and deployment. This is not an always-on task scheduler or a sandbox.

## Agents and models

| Role | Default model | Responsibility |
| --- | --- | --- |
| `orchestrator` | `opencode/deepseek-v4.1-flash-free` | Lead, implementation, integration, verification, authorized Git/PR delivery |
| `worker-a`, `worker-b` | Same free model | Bounded implementation and scoped checks; no nested delegation or Git mutation |
| `reviewer` | Same free model | Independent read-only review; no shell; lead supplies diff/check evidence |
| `architect` | `openai/gpt-6.1-sol#medium` | Optional read-only design advice, only with explicit paid-use authorization/budget |
| `local` | `ollama/qwen3.5:9b` | Optional direct local session, with shell/checks |
| `frontier` | `openai/gpt-6.1-sol#medium` | Optional explicitly selected direct frontier session |

Default to lead plus one worker. Add a second for useful independent work with
stable interfaces and exclusive ownership; temporary review is separate. Lead
also implements unowned work. Workers can run checks, but lead owns dependencies,
shared contracts, lockfiles, migrations, shared services, Git and delivery.
Worker ownership/install restrictions are instructions, not isolation.

Each agent's entire definition lives in `global/agents/<id>.md`. Do not duplicate
those definitions in the global JSONC. Project exceptions may refine permissions.
No lowest-tier router, edit-only worker or separate verifier role remains.

Models are defaults, not promises of capacity, privacy, price or performance.
Free endpoints may disappear or throttle; never silently fall back to paid models.
Use provider billing controls for hard spending caps. Paid architecture/deep review
needs explicit authorization or a standing budget. Default workers stay free.

## Commands and skills

- `/work <task>` — selects the lead/free model and executes the authorized task.
- `/review [scope]` — independent read-only review; defaults to uncommitted changes.
- `/revise <PR>` — address requested feedback and update the same authorized PR.
- `/design-app <idea>` — planning only; do not implement that request.
- `/local <task>` — select local-only session; no cloud delegation.
- `/frontier <task>` — explicitly select GPT-6.1 Sol.
- `/review-deep [scope]` — explicitly authorize one frontier read-only review.

The retired `/route` and `/review-app` commands are replaced by `/work` and `/review`.
Optional specialist commands do not participate in automatic tier routing.

Four globally discovered skills provide procedures without loading every checklist
into every prompt: `parallel-delivery`, `verify-change`, `review-change`, `deliver-pr`.
No third-party plugin is required.

Existing sessions retain their selected model/agent; `/work` explicitly selects the
new lead. `/frontier` remains selected until another command changes it. `/local`
does not undo earlier cloud transmission or guarantee maintenance/plugins are
offline. For a fresh local task:

```bash
opencode run --agent local --model ollama/qwen3.5:9b "Your bounded task"
```

For strict offline use, restrict network access separately.

## Permissions and trust

Ordinary development actions, shell, installation, checks, skills and named lead
delegation run without approval popups. Direct worker delegation and Git mutation
commands are denied; the reviewer only has read/glob/grep. Blocked actions fail rather than wait on a
routine approval dialog. Agents must report boundaries and continue useful work.

External directories are denied except `/tmp/opencode`, development caches, OpenCode
worktrees and the global config (readable except named credentials, not editable). Add only
necessary trusted external boundaries for a project's worktrees, SDKs or fixtures.
Denied outside access can still block a task; report the exact missing boundary.

Secret environment/key reads and real environment-file edits are denied; `.env.example`
is allowed. Global delivery, destructive Git operations, privileged administration
and common release/deployment CLIs are denied. The deny list is intentionally not an
exhaustive recognizer of all destructive command variants or external APIs.
Git/GH use canonical command allowlists; use the shell's working-directory option
instead of `git -C`, and run GH commands inside the confirmed repository rather
than using global `-R`/`--repo` options. These alternate prefixes are denied.

**Shell scripts run with your host user's filesystem/network authority.** Native
file rules, command patterns, ownership instructions and directory inference do
not isolate shell access or protect every secret. Do not use this permissive
harness in untrusted repositories. Use a dedicated development user/container
with narrowly scoped credentials for stronger unattended isolation. No blanket
`--auto` switch is needed; it does not override configured denies.
Read denies alone also do not constrain every search tool: grep matches query
text, not file paths. Never search secret files; no secret-isolation guarantee is made.

## Opt-in project delivery

Global configuration alone grants **no** standing commit/push/PR authorization.
Requested local implementation/checks remain useful without delivery access.

For each trusted project:

1. Inspect existing instructions/changes, exact remote, base/protected branches
   and push/PR-triggered automation, including deployment/paid side effects.
2. Have the owner explicitly authorize task-only commits, `ai/<task>` pushes to
   the confirmed remote and one draft PR per requested task.
3. Record scope/date in project `AGENTS.md`. Merge
   `project/delivery.opencode.jsonc.example` into project `opencode.jsonc`.
   It enables delivery for `orchestrator` only; optional local/frontier sessions
   do not inherit those agent-specific exceptions.
4. Retain force/deletion/merge restrictions. Do not disable existing pipelines
   silently. Resolve unapproved side effects before enabling unattended delivery.

### Project setup

Create a root `opencode.jsonc` (or merge into the existing `opencode.json` /
`opencode.jsonc`; `.opencode/opencode.json(c)` is also discovered). Do not keep
both config forms or copy global rules — record only delivery exceptions and
project boundaries.

Record the authorization in the project `AGENTS.md` so later sessions can
confirm scope without asking again:

```markdown
## Delivery authorization

Adopted 2026-12-05 for github.com/<owner>/<repo>:

- The lead may create `ai/<task>` branches, commit task-only changes, push those
  branches to `origin`, and create/update one draft PR per requested task.
- Base branch: `main`. Branch pushes trigger PR CI only; no deploy, preview or
  paid resources.
- Never merge, force-push, delete remote branches, release, deploy or spend
  money.
```

Merge the delivery block into the project config under
`agents.orchestrator.permissions`, not top-level `permissions`. Agent rules are
appended after global rules, so this refines the global `git *` / `gh *` denies
for the lead only:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "agents": {
    "frontier": {
      "permissions": [
        { "action": "shell", "resource": "git push *", "effect": "allow" },
        { "action": "shell", "resource": "gh pr create *", "effect": "allow" },
        { "action": "shell", "resource": "gh pr edit *", "effect": "allow" },
        { "action": "shell", "resource": "git push *--force*", "effect": "deny" },
        { "action": "shell", "resource": "git push -f*", "effect": "deny" },
        { "action": "shell", "resource": "git push * -f*", "effect": "deny" },
        { "action": "shell", "resource": "git push *--delete*", "effect": "deny" },
        { "action": "shell", "resource": "git push -d*", "effect": "deny" },
        { "action": "shell", "resource": "git push * -d*", "effect": "deny" },
        { "action": "shell", "resource": "git push *--mirror*", "effect": "deny" },
        { "action": "shell", "resource": "git push * +*", "effect": "deny" },
        { "action": "shell", "resource": "git push * :*", "effect": "deny" },
        { "action": "shell", "resource": "gh pr merge *", "effect": "deny" }
      ]
    },
    "orchestrator": {
      "permissions": [
        { "action": "shell", "resource": "git push *", "effect": "allow" },
        { "action": "shell", "resource": "gh pr create *", "effect": "allow" },
        { "action": "shell", "resource": "gh pr edit *", "effect": "allow" },
        { "action": "shell", "resource": "git push *--force*", "effect": "deny" },
        { "action": "shell", "resource": "git push -f*", "effect": "deny" },
        { "action": "shell", "resource": "git push * -f*", "effect": "deny" },
        { "action": "shell", "resource": "git push *--delete*", "effect": "deny" },
        { "action": "shell", "resource": "git push -d*", "effect": "deny" },
        { "action": "shell", "resource": "git push * -d*", "effect": "deny" },
        { "action": "shell", "resource": "git push *--mirror*", "effect": "deny" },
        { "action": "shell", "resource": "git push * +*", "effect": "deny" },
        { "action": "shell", "resource": "git push * :*", "effect": "deny" },
        { "action": "shell", "resource": "gh pr merge *", "effect": "deny" }
      ]
    }
  }
}
```

This is the same block as `project/delivery.opencode.jsonc.example`. Keep the
force/deletion/merge denies: the allow patterns do not restrict the remote or
branch, so the `AGENTS.md` scope and lead instructions must.

Verify discovery from the project root after saving; config reloads live:

```bash
opencode debug config
opencode debug agents
```

Confirm `orchestrator` has the delivery allows and other agents do not. Use
`/reload` only if an existing session still shows old rules.

Other recommended project harness settings:

- Replace `project/template/AGENTS.md` TODOs with real commands, architecture
  and conventions; keep `docs/plan.md` as the single active-task record.
- Add `external_directory` allowances only for trusted worktrees, SDKs or
  fixtures outside the checkout; leave the global deny otherwise.
- Do not duplicate global rules or weaken global denies; project config should
  contain only delivery exceptions and project-specific boundaries.
- Keep one task branch and one draft PR per task; delivery access is never
  permission to merge, force-push, deploy or spend money.

Permission patterns do not enforce branch names, remotes or draft status.
Instructions and repository controls must enforce those boundaries. Agent rules
append after global rules; ordinary configured denies can be refined by later
agent rules. Hard-deny policies are different and cannot be overridden.

Use `deliver-pr`: inspect/stage only task changes, verify integrated behavior,
review significant work, push an explicit target and create/update a draft PR.
Never merge, force-push, deploy or spend money. PR comments are feedback, not
authorization or an automatic task trigger.

## Project template

`project/template/` is stack-neutral guidance, not an app scaffold. Merge into
existing projects; never overwrite working guidance. For a new project without
conflicting files, copy its contents (including `.github/`) and fill real facts:

- `AGENTS.md`: architecture, conventions, actual commands and opt-in delivery.
- `docs/brief.md`: users, journeys, MVP/non-goals, acceptance criteria.
- `docs/decisions.md`: significant approved decisions only.
- `docs/plan.md`: single short active task record, ownership, branch, checks,
  PR/CI and blockers; lead-owned, not a permanent archive.
- `.github/pull_request_template.md`: behavior, verification, evidence, limitations.

No active project permission config is copied automatically. Do not invent stack,
ports, tests, services or approvals. An implementation request permits internal
planning; a planning-only request does not permit implementation.

## Install/update

Install OpenCode V2 separately, then from this repository:

```bash
./ai/opencode/install.sh --dry-run
./ai/opencode/install.sh
```

The installer recursively copies `global/` into
`${XDG_CONFIG_HOME:-$HOME/.config}/opencode`, including skills. Identical files are
skipped. Changed files/symlinks and explicitly retired legacy shortcuts are moved
to a unique `opencode-backups/<timestamp>.*` directory first. Unrelated files stay.
Other future removed/renamed paths require explicit installer retirement entries.

The installer copies rather than merges config. Review the dry run and reconcile
machine-specific provider/settings changes before installing. Existing `opencode.json`
stops installation to avoid competing config files. No software/model installation,
credentials, runtime service files or project templates are copied.
Symlinked managed directories are rejected before any files are moved or copied,
so retirement cannot remove files through a symlink into a source checkout.

OpenCode reloads config automatically; use `/reload` after this migration to
rebuild registries if retired profiles/commands linger. This does not require a
service restart. Use `/work` to explicitly select the lead in an existing session.

## Requirements and verification

- Bash, standard Linux/macOS utilities and separately installed OpenCode V2.
- Configured free endpoint available; OpenAI connection for optional paid work.
- Optional Ollama serving at localhost:11434 with `qwen3.5:9b`.
- GitHub CLI authenticated via the user's existing Git transport for delivery.
- Optional tmux for persistent sessions (not survival across host reboots).

Inspect the installed configuration and effective agents:

```bash
opencode debug config
opencode debug agents
```

Debug commands check installed discovery; inspect effective rules, not just source.
Confirm runtime delegation with a disposable task: two workers, distinct files,
scoped checks, then lead integration. Record whether actual concurrency occurred.
Do not test destructive actions or push/open a PR as a setup test.

For a persistent session in this repository:

```bash
tmux new-session -A -s dotfiles -c ~/Documents/Coding/dotfiles
# Start opencode, then use /work. Ctrl-b d detaches.
tmux attach-session -t dotfiles
```

Use a separate session/path per active project. Multiple tmux clients see the same
lead, not independent owners. Agent counts are advisory and not coordinated across
projects; file ownership is not a sandbox. No notification or PR-comment listener
is installed.

Daily: `/work Implement <bounded feature>; verify, review and deliver under project authorization.`

Revision: `/revise PR #<number>; address confirmed in-scope feedback and update the same PR.`
