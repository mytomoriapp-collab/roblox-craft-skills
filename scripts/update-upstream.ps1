<#
.SYNOPSIS
  Pulls latest commits from upstream Roblox skill repos declared in upstream.json
  into a local read-only mirror (upstream/) using a strict non-executable allowlist.
  Updates upstream.lock.json with exact commit SHAs and mirrored skills (no GitHub fork needed).
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$cfgPath = Join-Path $root 'upstream.json'
$lockPath = Join-Path $root 'upstream.lock.json'
$mirrorRoot = Join-Path $root 'upstream'
$tmpRoot = Join-Path $env:TEMP ("roblox-craft-upstream-" + [Guid]::NewGuid().ToString('N'))

$cfg = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
$allowed = @($cfg.allowedExtensions | ForEach-Object { $_.ToLowerInvariant() })

function Copy-SafeTree {
    param(
        [string]$SourceDir,
        [string]$DestDir,
        [string[]]$AllowedExts
    )
    $copied = 0
    $skipped = 0
    if (-not (Test-Path -LiteralPath $SourceDir)) { return @{ copied = 0; skipped = 0 } }
    New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
    $baseLen = $SourceDir.TrimEnd('\').Length + 1
    foreach ($file in Get-ChildItem -LiteralPath $SourceDir -File -Recurse) {
        $ext = $file.Extension.ToLowerInvariant()
        $isLicense = $file.Name -in @('LICENSE', 'NOTICE', 'NOTICE.md')
        if (-not $isLicense -and ($AllowedExts -notcontains $ext)) {
            $skipped++
            continue
        }
        $rel = $file.FullName.Substring($baseLen)
        $target = Join-Path $DestDir $rel
        $targetDir = Split-Path -Parent $target
        if (-not (Test-Path -LiteralPath $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $file.FullName -Destination $target -Force
        $copied++
    }
    return @{ copied = $copied; skipped = $skipped }
}

New-Item -ItemType Directory -Path $tmpRoot -Force | Out-Null
New-Item -ItemType Directory -Path $mirrorRoot -Force | Out-Null

$lockEntries = @()

try {
    foreach ($src in $cfg.sources) {
        $cloneDir = Join-Path $tmpRoot $src.id
        Write-Host "[upstream] Fetching $($src.id) ($($src.repo) @ $($src.branch))..."
        & git clone --depth 1 --branch $src.branch --quiet $src.repo $cloneDir
        if ($LASTEXITCODE -ne 0) { throw "git clone failed for $($src.id)" }

        $sha = (& git -C $cloneDir rev-parse HEAD).Trim()
        $commitDate = (& git -C $cloneDir show -s --format=%cI HEAD).Trim()

        $destBase = Join-Path $mirrorRoot $src.id
        if (Test-Path -LiteralPath $destBase) {
            Remove-Item -LiteralPath $destBase -Recurse -Force
        }
        New-Item -ItemType Directory -Path $destBase -Force | Out-Null

        # Copy license & attribution files
        foreach ($meta in @('LICENSE', 'NOTICE.md', 'README.md')) {
            $mp = Join-Path $cloneDir $meta
            if (Test-Path -LiteralPath $mp) {
                Copy-Item -LiteralPath $mp -Destination (Join-Path $destBase $meta) -Force
            }
        }

        # Copy design data (allowlisted only)
        $designCount = 0
        if ($src.designRoot) {
            $resD = Copy-SafeTree -SourceDir (Join-Path $cloneDir $src.designRoot) -DestDir (Join-Path $destBase 'design') -AllowedExts $allowed
            $designCount = $resD.copied
        }

        # Copy selected skills (or all skills if includeSkills is empty)
        $skillsSrcRoot = Join-Path $cloneDir $src.skillsRoot
        $skillsDestRoot = Join-Path $destBase 'skills'
        $requested = @($src.includeSkills)
        $mirroredSkills = @()
        $totalCopied = 0
        $totalSkipped = 0

        $dirs = Get-ChildItem -LiteralPath $skillsSrcRoot -Directory
        foreach ($d in $dirs) {
            if ($requested.Count -gt 0 -and ($requested -notcontains $d.Name)) { continue }
            $res = Copy-SafeTree -SourceDir $d.FullName -DestDir (Join-Path $skillsDestRoot $d.Name) -AllowedExts $allowed
            $totalCopied += $res.copied
            $totalSkipped += $res.skipped
            $mirroredSkills += $d.Name
        }

        $mirroredSkills = @($mirroredSkills | Sort-Object)
        Write-Host "[upstream] $($src.id) @ $($sha.Substring(0, 8)): $($mirroredSkills.Count) skills, $totalCopied safe files copied, $totalSkipped executable/other files blocked."

        $lockEntries += [ordered]@{
            id            = $src.id
            repo          = $src.repo
            branch        = $src.branch
            license       = $src.license
            commit        = $sha
            commitDate    = $commitDate
            syncedAtUtc   = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
            designFiles   = $designCount
            skillsCount   = $mirroredSkills.Count
            blockedFiles  = $totalSkipped
            skills        = $mirroredSkills
        }
    }

    $lockObj = [ordered]@{
        schemaVersion = 1
        updatedAtUtc  = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
        sources       = $lockEntries
    }
    $json = $lockObj | ConvertTo-Json -Depth 6
    [IO.File]::WriteAllText($lockPath, $json + "`n", [Text.UTF8Encoding]::new($false))
    Write-Host "[upstream] Updated $lockPath"
}
finally {
    if (Test-Path -LiteralPath $tmpRoot) {
        Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
