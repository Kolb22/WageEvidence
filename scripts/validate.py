"""Validate release structure locally; does not imply platform approval."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads((ROOT / "plugin.json").read_text(encoding="utf-8"))
assert manifest["name"] == "wageevidence"
assert re.fullmatch(r"\d+\.\d+\.\d+", manifest["version"])
assert manifest["license"] == "MIT"
interface = manifest["extensions"]["com.openai"]["interface"]
for field in ("logo", "composerIcon"):
    path = interface[field]
    assert path.startswith("./") and (ROOT / path).resolve().is_relative_to(ROOT)
    assert (ROOT / path).is_file()
skill = (ROOT / "skills/wage-evidence/SKILL.md").read_text(encoding="utf-8")
frontmatter = skill.split("---", 2)[1]
assert re.search(r"^name: wage-evidence$", frontmatter, re.M)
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
print("WageEvidence local structure, manifest paths, methodology, and JSON example passed.")

# Validate marketplace and cross-platform manifest consistency.
claude_manifest = json.loads((ROOT / '.claude-plugin/plugin.json').read_text(encoding='utf-8'))
assert (claude_manifest['name'], claude_manifest['version']) == (manifest['name'], manifest['version'])
for path in ('.agents/plugins/marketplace.json', '.claude-plugin/marketplace.json'):
    catalog = json.loads((ROOT / path).read_text(encoding='utf-8'))
    assert catalog['name'] == 'kolb22-wageevidence'
    assert len(catalog['plugins']) == 1
    entry = catalog['plugins'][0]
    assert entry['name'] == manifest['name']
    source = entry['source'] if isinstance(entry['source'], str) else entry['source']['path']
    assert (ROOT / source).resolve() == ROOT
print('Marketplace metadata and paths passed.')
