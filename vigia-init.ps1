# vigia-init.ps1 - Inicializador de Repositorio para el Framework Vigia
param(
    [string]$TargetRepoPath = (Get-Location).Path
)

$frameworkDir = $PSScriptRoot

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [VIGIA INIT] Inicializando Entorno Agentico" -ForegroundColor White
Write-Host " Repositorio Destino: $TargetRepoPath" -ForegroundColor Yellow
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Validar que la ruta existe
if (-not (Test-Path $TargetRepoPath)) {
    Write-Error "La ruta especificada no existe: $TargetRepoPath"
    exit 1
}

# 2. Validar que es un repositorio Git
$gitDir = Join-Path $TargetRepoPath ".git"
if (-not (Test-Path $gitDir)) {
    Write-Warning "El directorio no contiene una carpeta .git."
    exit 1
}

# 3. Configurar Git Locks en Windows
try {
    git -C $TargetRepoPath config core.optionalLocks false
    Write-Host "  [OK] Git configurado: core.optionalLocks = false (Anti-lock Windows)" -ForegroundColor Green
} catch {
    Write-Warning "No se pudo configurar core.optionalLocks false en Git."
}

# 4. Copiar .vigia-template a .vigia
$destVigia = Join-Path $TargetRepoPath ".vigia"
$srcTemplate = Join-Path $frameworkDir ".vigia-template"

if (-not (Test-Path $destVigia)) {
    New-Item -ItemType Directory -Path $destVigia -Force | Out-Null
    Copy-Item -Path "$srcTemplate\*" -Destination $destVigia -Recurse -Force
    Write-Host "  [OK] Canal .vigia/ creado con plantillas oficiales." -ForegroundColor Green
} else {
    Write-Host "  [--] La carpeta .vigia/ ya existe en el repositorio (no se sobreescribe)." -ForegroundColor Gray
}

# 5. Agregar .vigia/ al .gitignore
$gitignorePath = Join-Path $TargetRepoPath ".gitignore"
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

# 6. Inicializar docs/architecture.md
$docsDir = Join-Path $TargetRepoPath "docs"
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
    Write-Host "  [--] docs/architecture.md ya existe en el proyecto." -ForegroundColor Gray
}

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [OK] Repositorio inicializado con exito para Vigia." -ForegroundColor Green
Write-Host " Siguiente paso: Definir arquitectura en docs/architecture.md" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Cyan
