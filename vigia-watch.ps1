<#
.SYNOPSIS
    vigia-watch.ps1 - File Watcher ultra-liviano para orquestación de agentes Vigía.
.DESCRIPTION
    Monitorea cambios en la carpeta .vigia/ usando System.IO.FileSystemWatcher del SO.
    Consume 0% de CPU y 0 tokens de IA mientras está en reposo.
    Finaliza con código 0 tan pronto como detecta que .vigia/estado.md o .vigia/pipeline.md cambia.
.PARAMETER TargetDir
    Ruta raíz del repositorio que contiene la carpeta .vigia/ (por defecto el directorio actual).
.EXAMPLE
    .\vigia-watch.ps1 -TargetDir "C:\Users\Ricardo De Leone\Documents\Repositorios\Poke_o_Pana"
#>

param(
    [string]$TargetDir = (Get-Location).Path
)

$vigiaPath = Join-Path $TargetDir ".vigia"

if (-not (Test-Path $vigiaPath)) {
    Write-Warning "La carpeta .vigia no existe en '$TargetDir'. Creándola..."
    New-Item -ItemType Directory -Path $vigiaPath -Force | Out-Null
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [VIGIA-WATCH] Sensor de Eventos Activo (0 tokens en idle)" -ForegroundColor Green
Write-Host " Monitoreando: $vigiaPath" -ForegroundColor Yellow
Write-Host "==========================================================" -ForegroundColor Cyan

$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $vigiaPath
$watcher.Filter = "*.md"
$watcher.IncludeSubdirectories = $false
$watcher.EnableRaisingEvents = $true

# Espera síncrona en SO hasta que ocurra un evento de cambio o creación
$event = WaitFor-Event -SourceIdentifier "VigiaFileChanged" -Timeout 3600 -ErrorAction SilentlyContinue

# Alternativa directa con WaitForChanged (más simple y atómica)
$change = $watcher.WaitForChanged([System.IO.WatcherChangeTypes]::Changed -bor [System.IO.WatcherChangeTypes]::Created, 3600000)

if ($change.TimedOut) {
    Write-Host "[VIGIA-WATCH] Timeout alcanzado (1 hora sin actividad). Pausando sensor." -ForegroundColor Gray
    exit 2
} else {
    Write-Host "[VIGIA-WATCH] ¡Evento detectado! Archivo: $($change.Name) ($($change.ChangeType))" -ForegroundColor Green
    $watcher.Dispose()
    exit 0
}
