"""Source-contract checks, not a substitute for OpenCode runtime permission tests."""
import fnmatch
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GLOBAL = ROOT / "global"


def definition(path):
    text = path.read_text()
    assert text.startswith("---\n"), path
    header, body = text[4:].split("\n---\n", 1)
    return header, body


header, body = definition(GLOBAL / "agents/mentor.md")
assert re.search(r"^mode: primary$", header, re.M)
assert re.search(r"^model: openai/gpt-6.1-sol#medium$", header, re.M)
rules = re.findall(
    r'  - action: "?(.*?)"?\n    resource: "?(.*?)"?\n    effect: (allow|deny|ask)',
    header,
)
assert rules and rules[0] == ("*", "*", "deny")


def effect(action, resource):
    result = "ask"
    for rule_action, rule_resource, rule_effect in rules:
        if fnmatch.fnmatchcase(action, rule_action) and fnmatch.fnmatchcase(
            resource, rule_resource
        ):
            result = rule_effect
    return result


state = "~/.local/share/opencode/mentor/"
records = {"skill-profile.md", "learning-journal.md", "decision-journal.md"}
assert {r for a, r, e in rules if a == "edit" and e == "allow"} == {
    state + name for name in records
}
for name in records:
    assert effect("edit", state + name) == "allow"
    assert (GLOBAL / "mentor/templates" / name).is_file()
for action in ("shell", "subagent", "execute", "generate_image", "arbitrary_mcp_tool"):
    assert effect(action, "*") == "deny", action
for path in ("src/app.ts", "docs/plan.md", ".opencode/agents/mentor.md",
             state + "other.md", "~/.config/opencode/opencode.jsonc"):
    assert effect("edit", path) == "deny", path
for path in (".env", "nested/.env.production", "key.pem", "private.key",
             "~/.config/opencode/service.json", "~/.local/share/opencode/auth.json"):
    assert effect("read", path) == "deny", path
assert effect("read", ".env.example") == "allow"
assert effect("external_directory", state + "notes") == "allow"
assert effect("external_directory", "~/unrelated/*") == "deny"

command_header, command_body = definition(GLOBAL / "commands/mentor.md")
assert "agent: mentor\n" in command_header
assert "model: openai/gpt-6.1-sol#medium\n" in command_header
assert "subagent: false" in command_header
assert "$ARGUMENTS" in command_body

# Orchestration remains independent: no implicit mentoring calls or journal hooks.
for path in [GLOBAL / "AGENTS.md", GLOBAL / "agents/orchestrator.md",
             GLOBAL / "commands/work.md", *list((GLOBAL / "skills").rglob("*.md"))]:
    assert "mentor" not in path.read_text().lower(), path
assert not (GLOBAL / "skills/engineering-mentor/SKILL.md").exists()
for mode in ("Observe", "Challenge", "Teach", "Practice", "Review", "Reflect"):
    assert mode in body
    assert mode in (GLOBAL / "mentor/mentor.md").read_text()
assert (GLOBAL / "mentor/competencies.md").read_text().count("\n") > 10

readme = (ROOT / "README.md").read_text()
assert '"mentor": { "disabled": true }' in readme
assert "/mentor" in readme and "state path is intentionally fixed" in readme
for block in re.findall(r"```jsonc\n(.*?)\n```", readme, re.S):
    json.loads(re.sub(r"^\s*//.*$", "", block, flags=re.M))
print("PASS: mentor opt-in, source permission intent, references and disable docs")
