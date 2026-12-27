<#
.SYNOPSIS
  Deploys merged skills ([1] upstream allowlisted mirror + [2] our custom overlay skills/)
  into a target Roblox project's .agents/skills and .claude/skills directories so
  Antigravity (Neon), Claude Code, and Codex all share the exact same up-to-date skill set.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Target,

    [string]$ExtraSkillsDir = '',

    [switch]$SkipUpstream
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$targetRoot = (Resolve-Path -LiteralPath $Target).Path
$mirrorRoot = Join-Path $root 'upstream'
$localSkillsRoot = Join-Path $root 'skills'

if (-not $SkipUpstream -and (-not (Test-Path -LiteralPath $mirrorRoot))) {
    Write-Host "[sync] upstream/ mirror missing; running update-upstream.ps1 first..."
    & (Join-Path $PSScriptRoot 'update-upstream.ps1')
}

$destinations = @(
    (Join-Path $targetRoot '.agents\skills'),
    (Join-Path $targetRoot '.claude\skills')
)

$summary = [ordered]@{
    upstream = @()
    custom   = @()
    extra    = @()
}

function Copy-SkillDir {
    param([string]$Src, [string]$DestParent, [string]$Name)
    $dst = Join-Path $DestParent $Name
    if (Test-Path -LiteralPath $dst) {
        Remove-Item -LiteralPath $dst -Recurse -Force
    }
    Copy-Item -LiteralPath $Src -Destination $dst -Recurse -Force
}

foreach ($dest in $destinations) {
    New-Item -ItemType Directory -Path $dest -Force | Out-Null

    # 1) Upstream mirrored skills (base layer)
    if (-not $SkipUpstream -and (Test-Path -LiteralPath $mirrorRoot)) {
        foreach ($srcDir in Get-ChildItem -LiteralPath $mirrorRoot -Directory) {
            $uSkills = Join-Path $srcDir.FullName 'skills'
            if (-not (Test-Path -LiteralPath $uSkills)) { continue }
            foreach ($sk in Get-ChildItem -LiteralPath $uSkills -Directory) {
                Copy-SkillDir -Src $sk.FullName -DestParent $dest -Name $sk.Name
                if ($dest -eq $destinations[0]) { $summary.upstream += $sk.Name }
            }
        }
    }

    # 2) Project-specific extra skills (e.g. reroll-history/.agents/skills)
    if ($ExtraSkillsDir -and (Test-Path -LiteralPath $ExtraSkillsDir)) {
        foreach ($sk in Get-ChildItem -LiteralPath $ExtraSkillsDir -Directory) {
            Copy-SkillDir -Src $sk.FullName -DestParent $dest -Name $sk.Name
            if ($dest -eq $destinations[0]) { $summary.extra += $sk.Name }
        }
    }

    # 3) Our fine-tuned custom skills (highest priority overlay - never overwritten by upstream)
    foreach ($sk in Get-ChildItem -LiteralPath $localSkillsRoot -Directory) {
        Copy-SkillDir -Src $sk.FullName -DestParent $dest -Name $sk.Name
        if ($dest -eq $destinations[0]) { $summary.custom += $sk.Name }
    }
}

# Copy design/data pack snapshot alongside .agents/design for quick reference
$designDest = Join-Path $targetRoot '.agents\design'
if (Test-Path -LiteralPath $designDest) { Remove-Item -LiteralPath $designDest -Recurse -Force }
Copy-Item -LiteralPath (Join-Path $root 'design\data') -Destination $designDest -Recurse -Force

Write-Host "[sync] Synced to $targetRoot (.agents/skills + .claude/skills):"
Write-Host "  - Upstream skills ($($summary.upstream.Count)): $($summary.upstream -join ', ')"
Write-Host "  - Project skills  ($($summary.extra.Count)): $($summary.extra -join ', ')"
Write-Host "  - Custom overlay  ($($summary.custom.Count)): $($summary.custom -join ', ')"
