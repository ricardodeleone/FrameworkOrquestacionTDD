<#
.SYNOPSIS
    vigia-doctor.ps1 - Diagnostico de Entorno de Ingenieria Vigia.
.DESCRIPTION
    Audita las herramientas de desarrollo, seguridad y CI instaladas en el sistema.
    Muestra un semaforo visual con el estado de cada componente.
.EXAMPLE
    .\vigia-doctor.ps1
#>

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [VIGIA DOCTOR] Diagnostico de Entorno de Ingenieria" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

function Check-Tool {
    param(
        [string]$Name,
        [string]$Command,
        [string]$ToolArgs = "--version",
        [string]$Category,
        [string]$InstallHint = ""
    )

    $cmd = Get-Command $Command -ErrorAction SilentlyContinue

    if ($cmd) {
        try {
            $proc = Start-Process -FilePath $Command -ArgumentList $ToolArgs -NoNewWindow -PassThru -RedirectStandardOutput "$env:TEMP\vigia_tmp.txt" -RedirectStandardError "$env:TEMP\vigia_err.txt"
            $finished = $proc.WaitForExit(3000)
            if (-not $finished) {
                $proc.Kill()
                $ver = "Detectado"
            } else {
                $ver = (Get-Content "$env:TEMP\vigia_tmp.txt" -ErrorAction SilentlyContinue | Select-Object -First 1)
                if (-not $ver) {
                    $ver = (Get-Content "$env:TEMP\vigia_err.txt" -ErrorAction SilentlyContinue | Select-Object -First 1)
                }
                if (-not $ver) { $ver = "Detectado" }
            }
            if ($ver.Length -gt 35) { $ver = $ver.Substring(0, 32) + "..." }
            Write-Host ("  [OK]  {0,-16} : {1,-18} ({2})" -f $Name, $Category, $ver.ToString().Trim()) -ForegroundColor Green
            return $true
        } catch {
            Write-Host ("  [OK]  {0,-16} : {1,-18} (Detectado)" -f $Name, $Category) -ForegroundColor Green
            return $true
        }
    } else {
        Write-Host ("  [--]  {0,-16} : {1,-18} [NO DETECTADO]" -f $Name, $Category) -ForegroundColor Yellow
        if ($InstallHint) {
            Write-Host ("        --> Tip: $InstallHint") -ForegroundColor Gray
        }
        return $false
    }
}

Write-Host "1. Control de Versiones y CI/CD:" -ForegroundColor Cyan
[void](Check-Tool -Name "Git" -Command "git" -ToolArgs "--version" -Category "VCS" -InstallHint "https://git-scm.com")
$glabOk = Check-Tool -Name "GitLab CLI" -Command "glab" -ToolArgs "--version" -Category "CI/CD" -InstallHint "winget install GitLab.glab"

if ($glabOk) {
    try {
        $authProc = Start-Process -FilePath "glab" -ArgumentList "auth status" -NoNewWindow -PassThru -RedirectStandardError "$env:TEMP\glab_auth.txt"
        $authProc.WaitForExit(3000) | Out-Null
        if ($authProc.ExitCode -eq 0) {
            Write-Host "        --> Auth GitLab: AUTENTICADO [OK]" -ForegroundColor Green
        } else {
            Write-Host "        --> Auth GitLab: NO AUTENTICADO [ALERTA] (Correr: glab auth login)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "        --> Auth GitLab: NO DETECTADO" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "2. Runtimes y Compiladores:" -ForegroundColor Cyan
[void](Check-Tool -Name ".NET SDK" -Command "dotnet" -ToolArgs "--version" -Category "Backend (C#)" -InstallHint "winget install Microsoft.DotNet.SDK.8")
[void](Check-Tool -Name "Go" -Command "go" -ToolArgs "version" -Category "Backend (Go)" -InstallHint "winget install GoLang.Go")
[void](Check-Tool -Name "Python" -Command "python" -ToolArgs "-V" -Category "Backend (Python)" -InstallHint "winget install Python.Python.3.11")
[void](Check-Tool -Name "Node.js" -Command "node" -ToolArgs "-v" -Category "Frontend / Tooling" -InstallHint "winget install OpenJS.NodeJS.LTS")

Write-Host ""
Write-Host "3. Seguridad y Escaneo Estatico (OSS Local):" -ForegroundColor Cyan
[void](Check-Tool -Name "Gitleaks" -Command "gitleaks" -ToolArgs "version" -Category "Secret Detection" -InstallHint "winget install Gitleaks.Gitleaks")
[void](Check-Tool -Name "Trivy" -Command "trivy" -ToolArgs "--version" -Category "SCA / CVEs" -InstallHint "winget install AquaSecurity.Trivy")
[void](Check-Tool -Name "Semgrep" -Command "semgrep" -ToolArgs "--version" -Category "SAST Semantico" -InstallHint "pip install semgrep")

Write-Host ""
Write-Host "4. Testing Avanzado y Mutaciones:" -ForegroundColor Cyan
[void](Check-Tool -Name "Stryker (.NET)" -Command "dotnet-stryker" -ToolArgs "--version" -Category "Mutation Testing" -InstallHint "dotnet tool install -g dotnet-stryker")
[void](Check-Tool -Name "Playwright" -Command "playwright" -ToolArgs "--version" -Category "Functional UI/UX" -InstallHint "npm install -g @playwright/test")

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Diagnostico finalizado." -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Cyan
