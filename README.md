# WageEvidence

**Know your professional market value.**

WageEvidence is an open-source Agent Skill for personal career planning and evidence-based salary benchmarking. It combines a résumé, relevant authorized professional context, demonstrated skills and current market evidence to estimate a compensation range and identify actionable growth opportunities.

> WageEvidence estimates compensation for a role and labor market, not the intrinsic value of a person. Results are not guaranteed offers, and the methodology is not statistically calibrated.

## Features

- Context-aware profile analysis and résumé review.
- Seven weighted assessment dimensions, with explicit evidence coverage and uncertainty.
- Professional evidence classification (E1–E5), distinguishing study, credentials, projects, applied work and delivered impact.
- Primary benchmark for the country or territory of residence.
- Separate US reference market and, when supported, accessible remote opportunities.
- Distinct observed wage benchmarks, personalized salary ranges and negotiation targets.
- Optional structured JSON output and practical career progression recommendations.
- No dedicated backend, API key or database required by this repository.

## Get your salary assessment

**Attach your most up-to-date résumé or CV to the same prompt when you invoke WageEvidence.** Include your latest role, responsibilities and measurable outcomes so the assessment reflects the work you do today. You can remove personal contact details before attaching it.

> Based on the résumé attached to this prompt and current labor-market data, what should my salary be today? I live in [region, country or territory].

WageEvidence delivers a complete assessment by default. It includes all seven dimensions, the local and US salary benchmarks, a personalized range, a negotiation target and next steps. If you optionally share your current base salary, currency and pay period, the report can also show your compensation gap.

## Install

### Install from the GitHub marketplace (recommended)

WageEvidence has its own public, opt-in marketplace. This is independent of the official OpenAI and Anthropic directories. Update your client first; use standalone installation below if your client does not support marketplace commands.

**Codex CLI** (run in a terminal):

```bash
codex plugin marketplace add Kolb22/WageEvidence
codex plugin add wageevidence@kolb22-wageevidence
```

Alternatively, after adding the marketplace, restart ChatGPT Desktop, open Plugins, select the WageEvidence marketplace, and install the plugin. No separate API key or MCP service is needed. See the [OpenAI plugin guide](https://developers.openai.com/plugins/build/plugins).

**Claude Code** (run in a terminal):

```bash
claude plugin marketplace add Kolb22/WageEvidence
claude plugin install wageevidence@kolb22-wageevidence
```

Start or reload Claude Code and invoke `/wageevidence:wage-evidence`. See [Claude plugin distribution](https://code.claude.com/docs/en/plugins/publish).

For both clients, review and back up any standalone installation to avoid duplicate skills. Marketplace installation is separate from standalone installation and does not automatically migrate it.


Download the [latest release](https://github.com/Kolb22/WageEvidence/releases) or clone the repository. Extract the release archive before running any commands.

### Quick install

From the repository or extracted archive, use the included installer (review it before running).

macOS/Linux:

```bash
bash scripts/install.sh both
```

Windows PowerShell:

```powershell
.\scripts\Install.ps1 -Platform both
```

Choose `codex` or `claude` instead of `both` to install only one. If an existing skill differs, the installer refuses to overwrite it unless you explicitly pass `--force` (Bash) or `-Force` (PowerShell); the old file is backed up before replacement. Existing legacy Codex installations are updated in place. If duplicate Codex copies are detected, resolve them before proceeding. Use the manual instructions below if scripts cannot run in your environment.

To clone:

```bash
git clone https://github.com/Kolb22/WageEvidence.git
cd WageEvidence
```

### Codex

On macOS or Linux, copy the skill to your personal Agent Skills directory:

```bash
mkdir -p ~/.agents/skills/wage-evidence
cp skills/wage-evidence/SKILL.md ~/.agents/skills/wage-evidence/
```

On Windows (PowerShell), run from the cloned repository:

```powershell
$target = Join-Path $HOME '.agents\skills\wage-evidence'
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item .\skills\wage-evidence\SKILL.md (Join-Path $target 'SKILL.md')
```

Some Codex installations use `~/.codex/skills` as their personal skill directory. If your skill picker already uses that location, use it instead of maintaining duplicate copies. See the [official Codex skills guide](https://developers.openai.com/codex/skills/).

Invoke:

```text
$wage-evidence
Based on my résumé, professional experience, and current labor market data, what should my salary be today?
```

### Claude Code

From the cloned repository, on macOS or Linux:

```bash
mkdir -p ~/.claude/skills/wage-evidence
cp skills/wage-evidence/SKILL.md ~/.claude/skills/wage-evidence/
```

On Windows (PowerShell):

```powershell
$target = Join-Path $HOME '.claude\skills\wage-evidence'
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item .\skills\wage-evidence\SKILL.md (Join-Path $target 'SKILL.md')
```

Invoke:

```text
/wage-evidence
Assess my current salary range and compare my local labor market with the United States.
```

See [Claude Code skills](https://code.claude.com/docs/en/skills).

### ChatGPT Desktop

Where personal skill creation or import is available, use Skill Creator to install the [SKILL.md](skills/wage-evidence/SKILL.md) file as a user-level skill. Availability depends on the product and account. A portable plugin manifest is included as a starting point for future public-directory submission. **WageEvidence is not yet published in the OpenAI Plugin Directory.**

### Updating

**Migrating from CareerWorth (v1.0.0):** The skill is now named `wage-evidence`. Back up and move the previous `career-worth-assessment` directory outside your active skills directories before installing the new skill. Installers will detect an old skill and stop rather than delete or overwrite it. Previously installed personal ChatGPT skills must be replaced manually. The old release remains available for reproducibility.

Pull the latest repository changes and repeat the copy command after reviewing them. Replacing the file overwrites a locally customized version; back up your customizations first.

## Methodology

| Dimension | Weight |
| --- | ---: |
| Relevant competencies | 20% |
| Delivered outcomes and impact | 20% |
| Complexity and responsibility | 15% |
| Experience and depth | 15% |
| Autonomy, collaboration and leadership | 10% |
| Market demand | 10% |
| Specialization and credentials | 10% |

The rubric is a diagnostic aid, not a direct salary formula. Market-specific evidence independently anchors the salary estimate. The skill should identify its sources, distinguish annual base pay from total compensation, preserve local currency and explain limitations.

## Privacy and intended use

No WageEvidence-hosted service collects résumés or conversation history. The agent may use information available in its host platform under your permissions. Avoid sharing unnecessary personal data; never submit a private résumé in a public issue. See [Privacy](PRIVACY.md).

This project supports individual career exploration, not automated hiring, candidate scoring, eligibility or compensation decisions about employees.

## Project status

- Methodology v1.2.1: initial open-source release; includes third-party assessment safeguards.
- Plugin package v1.0.2: GitHub marketplace catalogs for Codex and Claude Code; official directory publication pending.
- Claude Code support: standalone skill and GitHub marketplace packaging; client-side validation and official directory submission pending.
- Evaluation: early qualitative tests only; independent calibration and cross-model reproducibility remain ongoing.

## Validate locally

Run `python3 scripts/validate.py` (or `python scripts/validate.py` on Windows) to verify the bundled files, manifest references, unchanged assessment weights and JSON example. This is a repository-level structural check, not official platform approval or statistical calibration.

## Contributing

Open an issue with the occupation, market, methodology version and a de-identified example of the issue. Do not attach private résumés, identifying details, or raw conversation transcripts. Contributions that improve rigor, reproducibility, privacy, accessibility and international market coverage are welcome.

## License

[MIT](LICENSE).
