"""Static instruction contracts; these do not establish actual agent compliance."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def text(relative):
    return (ROOT / relative).read_text()


# Prevent the documented delivery permissions from drifting from the shipped example.
def jsonc(source):
    # Fixtures only use full-line comments, not general JSONC syntax.
    return json.loads(re.sub(r"^\s*//.*$", "", source, flags=re.M))


readme = text("README.md")
examples = [jsonc(block) for block in re.findall(r"```jsonc\n(.*?)\n```", readme, re.S)]
delivery = jsonc(text("project/delivery.opencode.jsonc.example"))
assert delivery in examples, "README delivery example differs from shipped example"
assert set(delivery["agents"]) == {"orchestrator"}

def header(source):
    assert source.startswith("---\n")
    return source[4:].split("\n---\n", 1)[0]


# Both levels must be unpinned: a command agent model would also override the
# session model, even if the command itself omitted its model field.
assert not re.search(r"^model:", header(text("global/agents/orchestrator.md")), re.M)
commands = []
for path in (ROOT / "global/commands").glob("*.md"):
    metadata = header(path.read_text())
    if re.search(r"^agent: orchestrator$", metadata, re.M):
        commands.append(path.stem)
        assert not re.search(r"^model:", metadata, re.M), path
assert set(commands) == {"work", "review", "revise", "design-app", "review-deep"}

# Keep the economical default and deliberate specialist selections.
free_model = "opencode/deepseek-v4.1-flash-free"
assert jsonc(text("global/opencode.jsonc"))["model"] == free_model
for agent in ("worker-a", "worker-b", "reviewer"):
    assert f"model: {free_model}" in header(text(f"global/agents/{agent}.md"))
for command in ("local", "frontier", "mentor"):
    assert re.search(r"^model: .+$", header(text(f"global/commands/{command}.md")), re.M)

print("PASS: unpinned orchestrator commands, retained model defaults and delivery docs")
