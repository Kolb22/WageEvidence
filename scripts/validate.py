"""Validate release structure locally; does not imply platform approval."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads((ROOT / "plugin.json").read_text(encoding="utf-8"))
assert manifest["name"] == "careerworth"
assert re.fullmatch(r"\d+\.\d+\.\d+", manifest["version"])
assert manifest["license"] == "MIT"
interface = manifest["extensions"]["com.openai"]["interface"]
for field in ("logo", "composerIcon"):
    path = interface[field]
    assert path.startswith("./") and (ROOT / path).resolve().is_relative_to(ROOT)
    assert (ROOT / path).is_file()
skill = (ROOT / "skills/career-worth-assessment/SKILL.md").read_text(encoding="utf-8")
frontmatter = skill.split("---", 2)[1]
assert re.search(r"^name: career-worth-assessment$", frontmatter, re.M)
assert re.search(r"^description: .+", frontmatter, re.M)
assert "Methodology version: 1.2.1." in skill
weights = [int(w) for w in re.findall(r"^\| [^|]+ \| (\d+) \|$", skill, re.M)]
assert weights == [20, 20, 15, 15, 10, 10, 10] and sum(weights) == 100
for phrase in ("Identify the assessment subject", "Discover existing professional context", "Locate and review the latest available résumé/CV", "United States reference"):
    assert phrase in skill, f"Missing workflow: {phrase}"
schema_example = json.loads(re.search(r"\x60\x60\x60json\n(.*?)\n\x60\x60\x60", skill, re.S)[1])
assert schema_example["assessment_version"] == "1.2.1"
assert [market["scenario"] for market in schema_example["markets"]] == ["residence", "us_reference"]
for name in ("README.md", "LICENSE", "PRIVACY.md", "CHANGELOG.md", "scripts/install.sh", "scripts/Install.ps1"):
    assert (ROOT / name).is_file(), f"Missing {name}"
print("CareerWorth local structure, manifest paths, methodology, and JSON example passed.")
