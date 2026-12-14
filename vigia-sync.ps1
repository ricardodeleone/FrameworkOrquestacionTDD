<#
.SYNOPSIS
    Sincroniza los skills del Framework Vigía hacia ~/.gemini/config/skills
    manteniendo FrameworkOrquestacion/skills como única fuente de verdad.
#>
param(
    [string]$TargetDir = (Join-Path $env:USERPROFILE ".gemini\config\skills")
)

$SourceDir = Join-Path $PSScriptRoot "skills"
if (-not (Test-Path $SourceDir)) {
    Write-Error "No se encontró el directorio origen: $SourceDir"
    exit 1
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

$skills = Get-ChildItem -Path $SourceDir -Directory
foreach ($skill in $skills) {
    $dest = Join-Path $TargetDir $skill.Name
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item -Path (Join-Path $skill.FullName "*") -Destination $dest -Recurse -Force
    Write-Host "[OK] Sincronizado skill: $($skill.Name) -> $dest" -ForegroundColor Green
}

Write-Host "`nSincronización completa ($($skills.Count) skills)." -ForegroundColor Cyan
