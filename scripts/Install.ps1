param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('codex', 'claude', 'both')]
    [string]$Platform,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'skills/wage-evidence/SKILL.md'
if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw 'Bundled skill is missing.' }
$sourceHash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
$name = 'wage-evidence'
$targets = @()

if ($Platform -in @('codex', 'both')) {
    $primary = Join-Path $HOME ".agents/skills/$name"
    $codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
    $legacy = Join-Path $codexHome "skills/$name"
    $primaryExists = Test-Path -LiteralPath (Join-Path $primary 'SKILL.md') -PathType Leaf
    $legacyExists = Test-Path -LiteralPath (Join-Path $legacy 'SKILL.md') -PathType Leaf
    if ($primaryExists -and $legacyExists) { throw 'Two Codex copies found. Resolve duplicates manually before updating.' }
    if ($legacyExists) { $targets += $legacy } else { $targets += $primary }
}
if ($Platform -in @('claude', 'both')) {
    $targets += (Join-Path $HOME ".claude/skills/$name")
}

$oldName = 'career-worth-assessment'
$oldTargets = @()
if ($Platform -in @('codex', 'both')) {
    $oldTargets += (Join-Path $HOME ".agents/skills/$oldName")
    $oldTargets += (Join-Path $codexHome "skills/$oldName")
}
if ($Platform -in @('claude', 'both')) { $oldTargets += (Join-Path $HOME ".claude/skills/$oldName") }
foreach ($old in $oldTargets) {
    if (Test-Path -LiteralPath (Join-Path $old 'SKILL.md')) { throw "Previous CareerWorth installation: $old. Back up and move the old directory outside active skills folders before installing WageEvidence." }
}

foreach ($target in $targets) {
    $file = Join-Path $target 'SKILL.md'
    foreach ($entry in @($target, $file)) {
        if (Test-Path -LiteralPath $entry) {
            $item = Get-Item -LiteralPath $entry -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Refusing a linked destination: $entry" }
        }
    }
    if ((Test-Path -LiteralPath $file) -and ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $sourceHash) -and -not $Force) {
        throw "Existing different version: $file. Re-run with -Force to back up and replace it."
    }
}
foreach ($target in $targets) {
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    $file = Join-Path $target 'SKILL.md'
    if (Test-Path -LiteralPath $file) {
        if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -eq $sourceHash) {
            Write-Output "Already installed: $file"
            continue
        }
        $backup = "$file.backup.$([Guid]::NewGuid().ToString('N'))"
        Copy-Item -LiteralPath $file -Destination $backup
        Write-Output "Backup: $backup"
    }
    Copy-Item -LiteralPath $source -Destination $file -Force
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $sourceHash) { throw "Integrity check failed: $file" }
    Write-Output "Installed: $file"
}
