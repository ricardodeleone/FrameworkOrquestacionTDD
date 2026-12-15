# vigia-init.ps1 - Inicializador de Repositorio para el Framework Vigia
param(
    [Alias("TargetRepoPath")]
    [string]$TargetDir = (Get-Location).Path,
    [switch]$Update,
    [switch]$NonInteractive
)

$frameworkDir = $PSScriptRoot

function Test-ToolInstalled {
    param([string]$CommandName)
    return $null -ne (Get-Command $CommandName -ErrorAction SilentlyContinue)
}

function Get-DetectedStack {
    param([string]$RepoPath)
    if (Test-Path (Join-Path $RepoPath "go.mod")) { return "go" }
    if (Test-Path (Join-Path $RepoPath "package.json")) { return "ts" }
    if ((Test-Path (Join-Path $RepoPath "pyproject.toml")) -or (Test-Path (Join-Path $RepoPath "requirements.txt"))) { return "python" }
    if ((Get-ChildItem -Path $RepoPath -Filter "*.csproj" -ErrorAction SilentlyContinue) -or (Get-ChildItem -Path $RepoPath -Filter "*.sln" -ErrorAction SilentlyContinue)) { return "csharp" }
    return "auto"
}

function Get-VigiaEnvironment {
    param([string]$RepoPath)

    $hasGraphify = (Test-ToolInstalled "graphify") -or
        (Test-Path (Join-Path $RepoPath "graphify-out")) -or
        (Test-Path (Join-Path $env:USERPROFILE ".gemini\config\skills\graphify\SKILL.md")) -or
        (Test-Path (Join-Path $env:USERPROFILE ".claude\skills\graphify\SKILL.md"))

    $hasEngram = (Test-ToolInstalled "engram") -or
        (Test-Path (Join-Path $env:USERPROFILE ".engram"))

    return [ordered]@{
        stack    = Get-DetectedStack -RepoPath $RepoPath
        gh       = Test-ToolInstalled "gh"
        glab     = Test-ToolInstalled "glab"
        graphify = $hasGraphify
        engram   = $hasEngram
        k6       = Test-ToolInstalled "k6"
    }
}

function Read-ChoiceWithDefault {
    param(
        [string]$Prompt,
        [string]$Default,
        [string[]]$Allowed
    )
    $raw = Read-Host "$Prompt [Enter = $Default]"
    if ([string]::IsNullOrWhiteSpace($raw)) { return $Default }
    $val = $raw.Trim().ToLowerInvariant()
    if ($Allowed -and ($Allowed -notcontains $val)) {
        Write-Host "  [!] Valor no reconocido '$val', usando recomendado: $Default" -ForegroundColor Yellow
        return $Default
    }
    return $val
}

function Read-YesNo {
    param(
        [string]$Prompt,
        [bool]$DefaultYes
    )
    $hint = if ($DefaultYes) { "S/n" } else { "s/N" }
    $raw = Read-Host "$Prompt [$hint]"
    if ([string]::IsNullOrWhiteSpace($raw)) { return $DefaultYes }
    switch ($raw.Trim().ToLowerInvariant()) {
        { $_ -in @("s", "si", "y", "yes") } { return $true }
        { $_ -in @("n", "no") } { return $false }
        default { return $DefaultYes }
    }
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [VIGIA INIT] Inicializando Entorno Agentico" -ForegroundColor White
Write-Host " Repositorio Destino: $TargetDir" -ForegroundColor Yellow
if ($Update) {
    Write-Host " Modo: -Update (actualiza AGENTS.md sin pisar .vigia/)" -ForegroundColor Yellow
}
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Validar que la ruta existe
if (-not (Test-Path $TargetDir)) {
    Write-Error "La ruta especificada no existe: $TargetDir"
    exit 1
}

# 2. Validar que es un repositorio Git
$gitDir = Join-Path $TargetDir ".git"
if (-not (Test-Path $gitDir)) {
    Write-Warning "El directorio no contiene una carpeta .git."
    exit 1
}

# 3. Configurar Git Locks en Windows
try {
    git -C $TargetDir config core.optionalLocks false
    Write-Host "  [OK] Git configurado: core.optionalLocks = false (Anti-lock Windows)" -ForegroundColor Green
} catch {
    Write-Warning "No se pudo configurar core.optionalLocks false en Git."
}

# 4. Copiar o actualizar AGENTS.md
$srcAgents = Join-Path $frameworkDir "AGENTS.md"
$destAgents = Join-Path $TargetDir "AGENTS.md"

if (-not (Test-Path $srcAgents)) {
    Write-Error "No se encontro AGENTS.md en el framework: $srcAgents"
    exit 1
}

if (-not (Test-Path $destAgents)) {
    Copy-Item -Path $srcAgents -Destination $destAgents -Force
    Write-Host "  [OK] AGENTS.md copiado al repositorio destino." -ForegroundColor Green
} elseif ($Update) {
    Copy-Item -Path $srcAgents -Destination $destAgents -Force
    Write-Host "  [OK] AGENTS.md actualizado (-Update) sin tocar .vigia/." -ForegroundColor Green
} else {
    Write-Host "  [--] AGENTS.md ya existe en el repositorio (usa -Update para actualizarlo)." -ForegroundColor Gray
}

# 5. Copiar .vigia-template a .vigia (nunca se sobreescribe)
$destVigia = Join-Path $TargetDir ".vigia"
$srcTemplate = Join-Path $frameworkDir ".vigia-template"

if (-not (Test-Path $destVigia)) {
    New-Item -ItemType Directory -Path $destVigia -Force | Out-Null
    Copy-Item -Path "$srcTemplate\*" -Destination $destVigia -Recurse -Force
    Write-Host "  [OK] Canal .vigia/ creado con plantillas oficiales." -ForegroundColor Green
} else {
    Write-Host "  [--] La carpeta .vigia/ ya existe en el repositorio (no se sobreescribe)." -ForegroundColor Gray
}

# 6. Configuracion inicial unica (.vigia/config.json) con auto-deteccion
$configPath = Join-Path $destVigia "config.json"
if (-not (Test-Path $configPath)) {
    $detected = Get-VigiaEnvironment -RepoPath $TargetDir
    $defaultToolMode = if ($detected.engram) { "hybrid" } else { "cli-first" }

    Write-Host ""
    Write-Host "  [DETECCION DE ENTORNO]" -ForegroundColor Cyan
    Write-Host ("    Stack detectado : {0}" -f $detected.stack) -ForegroundColor Gray
    Write-Host ("    gh / glab / k6  : {0} / {1} / {2}" -f $detected.gh, $detected.glab, $detected.k6) -ForegroundColor Gray
    Write-Host ("    Graphify        : {0}" -f ($(if ($detected.graphify) { "detectado" } else { "no detectado (se omite)" }))) -ForegroundColor Gray
    Write-Host ("    Engram          : {0}" -f ($(if ($detected.engram) { "detectado" } else { "no detectado" }))) -ForegroundColor Gray

    if ($NonInteractive) {
        $stack = $detected.stack
        $redTeam = $true
        $council = "on-demand"
        $jira = $false
        $toolMode = $defaultToolMode
        $useGraphify = [bool]$detected.graphify
    } else {
        Write-Host ""
        Write-Host "  [CONFIGURACION INICIAL - Primera corrida]" -ForegroundColor Cyan
        $stack = Read-ChoiceWithDefault -Prompt "  1. Stack (auto|go|ts|python|csharp)" -Default $detected.stack -Allowed @("auto", "go", "ts", "python", "csharp")
        $redTeam = Read-YesNo -Prompt "  2. Habilitar Red Team adversarial en modulos criticos?" -DefaultYes $true
        $council = Read-ChoiceWithDefault -Prompt "  3. Modo Consejo de Arquitectura (on-demand|off)" -Default "on-demand" -Allowed @("on-demand", "off")
        $jira = Read-YesNo -Prompt "  4. Integracion Jira / ISO 27001?" -DefaultYes $false
        $toolMode = Read-ChoiceWithDefault -Prompt "  5. Herramientas externas (cli-first|hybrid|cli-anything|mcp-first)" -Default $defaultToolMode -Allowed @("cli-first", "hybrid", "cli-anything", "mcp-first")

        if ($detected.graphify) {
            $useGraphify = Read-YesNo -Prompt "  6. Usar Graphify para ahorro de tokens?" -DefaultYes $true
        } else {
            Write-Host "  [--] Graphify no detectado en el entorno -> deshabilitado para evitar errores." -ForegroundColor Gray
            $useGraphify = $false
        }
    }

    $configObj = [ordered]@{
        schema_version       = 1
        stack                = $stack
        red_team             = $redTeam
        architecture_council = $council
        jira                 = $jira
        tool_mode            = $toolMode
        graphify             = $useGraphify
        detected_tools       = [ordered]@{
            gh       = $detected.gh
            glab     = $detected.glab
            graphify = $detected.graphify
            engram   = $detected.engram
            k6       = $detected.k6
        }
    }

    $configObj | ConvertTo-Json -Depth 4 | Set-Content -Path $configPath -Encoding UTF8
    Write-Host "  [OK] .vigia/config.json generado." -ForegroundColor Green
} else {
    Write-Host "  [--] .vigia/config.json ya existe (no se vuelve a preguntar)." -ForegroundColor Gray
}

# 7. Agregar .vigia/ al .gitignore
$gitignorePath = Join-Path $TargetDir ".gitignore"
$gitignoreEntry = "`n# Canal de comunicacion agentica Vigia (local)`n.vigia/`n"

if (Test-Path $gitignorePath) {
    $content = Get-Content $gitignorePath -Raw
    if ($content -notmatch "\.vigia/?") {
        Add-Content -Path $gitignorePath -Value $gitignoreEntry
        Write-Host "  [OK] Entrada .vigia/ agregada a .gitignore." -ForegroundColor Green
    } else {
        Write-Host "  [--] .gitignore ya contiene la entrada .vigia/." -ForegroundColor Gray
    }
} else {
    Set-Content -Path $gitignorePath -Value $gitignoreEntry
    Write-Host "  [OK] .gitignore creado con entrada .vigia/." -ForegroundColor Green
}

# 8. Inicializar docs/architecture.md (nunca se sobreescribe)
$docsDir = Join-Path $TargetDir "docs"
$destArch = Join-Path $docsDir "architecture.md"
$srcArchTemplate = Join-Path $frameworkDir "templates\architecture-template.md"

if (-not (Test-Path $docsDir)) {
    New-Item -ItemType Directory -Path $docsDir -Force | Out-Null
}

if (-not (Test-Path $destArch)) {
    if (Test-Path $srcArchTemplate) {
        Copy-Item -Path $srcArchTemplate -Destination $destArch -Force
        Write-Host "  [OK] docs/architecture.md creado desde la plantilla maestra." -ForegroundColor Green
    }
} else {
    Write-Host "  [--] docs/architecture.md ya existe en el proyecto (no se sobreescribe)." -ForegroundColor Gray
}

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [OK] Repositorio inicializado con exito para Vigia." -ForegroundColor Green
Write-Host " Siguiente paso: Definir arquitectura en docs/architecture.md" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Cyan
