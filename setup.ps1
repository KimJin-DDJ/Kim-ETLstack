<#
.SYNOPSIS
  Installs (or removes) the Kim-ETLstack skills for an AI coding agent.
.DESCRIPTION
  Copies each folder in ./skills into the agent skills directory and replaces the {{KIT_ROOT}}
  placeholder in each SKILL.md with this kit's absolute path. It changes nothing else: no settings,
  hooks, sign-ins or Azure calls.
.EXAMPLE
  ./setup.ps1
  ./setup.ps1 -SkillsDir "$env:USERPROFILE\.claude\skills"
  ./setup.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [string]$SkillsDir = (Join-Path $HOME '.claude\skills'),
    [switch]$Uninstall
)
$ErrorActionPreference = 'Stop'
$kitRoot = (Resolve-Path $PSScriptRoot).Path
$source = Join-Path $kitRoot 'skills'
$skills = Get-ChildItem -Path $source -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }

if ($Uninstall) {
    foreach ($s in $skills) {
        $target = Join-Path $SkillsDir $s.Name
        if (Test-Path $target) { Remove-Item -Recurse -Force -Path $target; "removed  $($s.Name)" }
    }
    return
}

if (-not (Test-Path $SkillsDir)) { New-Item -ItemType Directory -Path $SkillsDir | Out-Null }
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$kitPathForward = $kitRoot -replace '\\', '/'

foreach ($s in $skills) {
    $target = Join-Path $SkillsDir $s.Name
    if (Test-Path $target) { Remove-Item -Recurse -Force -Path $target }
    Copy-Item -Recurse -Path $s.FullName -Destination $target
    Get-ChildItem -Path $target -Recurse -Filter '*.md' | ForEach-Object {
        $text = [System.IO.File]::ReadAllText($_.FullName)
        [System.IO.File]::WriteAllText($_.FullName, $text.Replace('{{KIT_ROOT}}', $kitPathForward), $utf8NoBom)
    }
    "installed $($s.Name)"
}
"Kit root: $kitPathForward"
"Done. Start your agent in a project folder and run /etl-start."
