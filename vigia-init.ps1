# vigia-init.ps1 - Inicializador de Repositorio para el Framework Vigia
param(
    [Alias("TargetRepoPath")]
    [string]$TargetDir = (Get-Location).Path,
    [switch]$Update
)

$frameworkDir = $PSScriptRoot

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

# 6. Agregar .vigia/ al .gitignore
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

# 7. Inicializar docs/architecture.md (nunca se sobreescribe)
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
