"""Validate design/data JSON tokens and all local SKILL.md frontmatters."""
from pathlib import Path
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
VALID_PROVENANCE = {"measured", "documented", "field", "opinion"}
ERRORS: list[str] = []


def check_leaves(obj, path: str, file_name: str) -> None:
    if isinstance(obj, dict):
        if "v" in obj and "p" in obj:
            if obj["p"] not in VALID_PROVENANCE:
                ERRORS.append(f"{file_name}:{path}: invalid provenance {obj['p']!r}")
            return
        for k, val in obj.items():
            if k in {"schema_version", "topic"}:
                continue
            check_leaves(val, f"{path}.{k}" if path else k, file_name)
    elif isinstance(obj, list):
        for i, item in enumerate(obj):
            check_leaves(item, f"{path}[{i}]", file_name)


def validate_design_data() -> int:
    count = 0
    for jf in sorted((ROOT / "design" / "data").glob("*.json")):
        count += 1
        data = json.loads(jf.read_text("utf-8"))
        for req in ("schema_version", "topic"):
            if req not in data:
                ERRORS.append(f"{jf.name}: missing {req}")
        check_leaves(data, "", jf.name)
    return count


def validate_skills() -> int:
    count = 0
    for skill_md in sorted((ROOT / "skills").glob("*/SKILL.md")):
        count += 1
        text = skill_md.read_text("utf-8")
        m = re.match(r"^---\s*\n(.*?)\n---", text, re.S)
        if not m:
            ERRORS.append(f"{skill_md.relative_to(ROOT)}: missing YAML frontmatter")
            continue
        fm = m.group(1)
        if not re.search(r"^name:\s*\S+", fm, re.M):
            ERRORS.append(f"{skill_md.relative_to(ROOT)}: missing 'name' in frontmatter")
        if not re.search(r"^description:\s*\S+", fm, re.M):
            ERRORS.append(f"{skill_md.relative_to(ROOT)}: missing 'description' in frontmatter")
        expected_name = skill_md.parent.name
        nm = re.search(r"^name:\s*['\"]?([a-z0-9-]+)['\"]?", fm, re.M)
        if nm and nm.group(1) != expected_name:
            ERRORS.append(
                f"{skill_md.relative_to(ROOT)}: name {nm.group(1)!r} != folder {expected_name!r}"
            )
    return count


def main() -> int:
    data_count = validate_design_data()
    skill_count = validate_skills()
    if ERRORS:
        print("VALIDATION FAILED:", file=sys.stderr)
        for err in ERRORS:
            print("  -", err, file=sys.stderr)
        return 1
    print(f"OK: validated {data_count} design data files and {skill_count} skills.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
