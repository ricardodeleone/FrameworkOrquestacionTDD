<#
.SYNOPSIS
    Sincroniza los skills del Framework Vigía hacia el directorio de configuración
    de tu agente de IA preferido, manteniendo skills/ como única fuente de verdad.
.PARAMETER Agent
    Agente destino: antigravity (default), claude, cursor, codex, o custom.
.PARAMETER TargetDir
    Ruta personalizada (requerida si -Agent custom, u opcional para sobrescribir).
#>
param(
    [ValidateSet("antigravity", "claude", "cursor", "codex", "custom")]
    [string]$Agent = "antigravity",
    [string]$TargetDir = ""
)

if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    switch ($Agent) {
        "antigravity" { $TargetDir = Join-Path $env:USERPROFILE ".gemini\config\skills" }
        "claude"      { $TargetDir = Join-Path $env:USERPROFILE ".claude\skills" }
        "cursor"      { $TargetDir = Join-Path $env:USERPROFILE ".cursor\skills" }
        "codex"       { $TargetDir = Join-Path $env:USERPROFILE ".codex\skills" }
        "custom"      {
            Write-Error "Debes especificar -TargetDir cuando -Agent es 'custom'."
            exit 1
        }
    }
}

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
    Write-Host "[OK] ($Agent) Sincronizado skill: $($skill.Name) -> $dest" -ForegroundColor Green
}

Write-Host "`nSincronización completa ($($skills.Count) skills hacia $TargetDir)." -ForegroundColor Cyan
