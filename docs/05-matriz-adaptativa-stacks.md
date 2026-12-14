# 05. Matriz Adaptativa Multi-Stack (Backend & Frontend)

Este documento contiene la matriz técnica de herramientas y comandos adaptables para equipos de C#, Go, Python y Frontend.

---

## 1. Tabla Comparativa de Herramientas OSS

| Disciplina | C# (.NET) | Go | Python | Frontend (React / Vue / Svelte) |
| :--- | :--- | :--- | :--- | :--- |
| **Test Runner** | `dotnet test` (xUnit/NUnit) | `go test -v -race` | `pytest -v` | `vitest` / `jest` |
| **Cobertura** | Coverlet + ReportGenerator | `go test -coverprofile` | `pytest-cov` (branch cov) | `@vitest/coverage-v8` |
| **Mutation Testing** | Stryker.NET (`dotnet-stryker`) | `go-mutesting` | `mutmut` | `@stryker-mutator/core` |
| **Linter & Formato** | `dotnet format` + Roslyn | `golangci-lint` | `ruff` (linter + format) | `biome` / `eslint + prettier` |
| **SAST & Seguridad** | Semgrep OSS + Trivy | Semgrep OSS + `govulncheck` | Semgrep OSS + `pip-audit` | Semgrep OSS + `npm audit` / Trivy |
| **Detección Secretos**| Gitleaks | Gitleaks | Gitleaks | Gitleaks |
| **Quality Gate CI** | SonarQube Community | SonarQube Community | SonarQube Community | SonarQube Community |

---

## 2. Comandos Operativos por Stack

### A. C# (.NET)
```bash
# 1. Tests con cobertura de líneas y ramas
dotnet test --collect:"XPlat Code Coverage" --settings coverlet.runsettings

# 2. Generar reporte consolidado de cobertura
reportgenerator -reports:"**/coverage.cobertura.xml" -targetdir:"coveragereport" -reporttypes:"Html;SummaryText"

# 3. Mutation Testing (CPU local, $0 tokens)
dotnet stryker --config-file stryker-config.json

# 4. Linter y formato de código
dotnet format --verify-no-changes
```

### B. Go
```bash
# 1. Tests con detección de race conditions y cobertura
go test -v -race -covermode=atomic -coverprofile=coverage.out ./...

# 2. Reporte de cobertura en terminal
go tool cover -func=coverage.out

# 3. Mutation Testing
go-mutesting ./...

# 4. Linter exhaustivo
golangci-lint run ./...

# 5. Detección de vulnerabilidades en dependencias
govulncheck ./...
```

### C. Python
```bash
# 1. Tests con cobertura de líneas y ramas
pytest --cov=src --cov-branch --cov-report=term-missing --cov-report=html

# 2. Mutation Testing
mutmut run

# 3. Linter y formateador ultrarrápido (Ruff)
ruff check .
ruff format --check .

# 4. Auditoría de dependencias
pip-audit
```

### D. Frontend (Para el Gerente de Front)
```bash
# 1. Tests unitarios y de componentes con Vitest
vitest run --coverage

# 2. Mutation Testing en Frontend
npx stryker run

# 3. Linter y formateador moderno (Biome o ESLint)
npx @biomejs/biome check ./src
# o bien:
npx eslint . --ext .ts,.tsx && npx prettier --check .

# 4. Auditoría de paquetes npm
npm audit --audit-level=high
```
