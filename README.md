# Framework de Orquestación Agéntica Vigía (TDD Estricto & Adversarial)

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![Methodology: Strict TDD + Adversarial](https://img.shields.io/badge/Methodology-Strict%20TDD%20%2B%20Red%20Team-blue.svg)](#topologia-y-flujo-general)
[![Cloud Compute: $0](https://img.shields.io/badge/Cloud%20CI%20Cost-%240%20Self--Hosted-orange.svg)](#4-circuit-breaker-y-control-de-costos)

**Documento Maestro y Suite de Arquitectura para Desarrollo Multi-Agente con IA**  
*Diseñado para backend (Go, C#, Python) y frontend (React/Vue/TypeScript). Presupuesto de cómputo cloud: \$0 (Self-Hosted Runners, Mutation Testing y Fuzzing/Property-Based Testing en CPU local). Optimizado para mínimo consumo de tokens de IA (Circuit Breaker 3-Strikes + Event-Driven + Graphify + Engram).*

---

## 🧭 Índice de la Documentación Completa

Para acceder al detalle exhaustivo de cada área técnica, consultá los módulos en la carpeta [`docs/`](./docs):

1. 🏛️ [**01. Gobernanza, Topología y Roles**](./docs/01-gobernanza-y-roles.md)  
   Organigrama del equipo: Tech Lead / Gerente (Humano) ➔ PM/Arquitecto Líder (Agente Orquestador) ➔ Escuadrón Técnico (Subagentes QA, Dev y Red Team). Responsabilidades y límites.
2. 🔄 [**02. Ciclo de Vida TDD y Protocolo Anti-Trampas**](./docs/02-ciclo-de-vida-tdd-y-anti-trampas.md)  
   Máquina de estados de la tarea, pirámide de validación de 4 capas (Core, Primer Nivel, Bordes y Mutación), y protocolo *Anti-Bullshit Testing*.
3. 🛠️ [**03. Escuadrón de Testing y Desarrollador**](./docs/03-escuadron-testing-y-dev.md)  
   Especialización técnica: QA Unitario, QA Integración, QA Funcional y Desarrollador. Regla sagrada de prohibición de tocar tests.
4. ⚡ [**04. Circuit Breaker y Control de Costos**](./docs/04-circuit-breaker-y-control-costos.md)  
   Mecanismo de 3 strikes, anti-oscilación, congelamiento en `BLOQUEADA`, y ahorro de tokens con Graphify, Engram y Event Watcher.
5. 📊 [**05. Matriz Adaptativa Multi-Stack**](./docs/05-matriz-adaptativa-stacks.md)  
   Herramientas y comandos CLI paso a paso para C# (.NET), Go, Python y Frontend (React/Vue/etc. para el Gerente de Front).
6. 🔒 [**06. CI/CD, Seguridad y Gestión en Jira**](./docs/06-ci-cd-seguridad-y-jira.md)  
   Integración de Jira vía MCP, creación de MRs con push options de GitLab, `glab` en background, Trivy, Semgrep y Gitleaks.
7. 📋 [**07. Prompts de Arranque y Checklist de Auditoría**](./docs/07-prompts-y-checklists.md)  
   Prompts del sistema listos para instanciar a cada agente y el checklist innegociable de 10 puntos del Supervisor.
8. 🛡️ [**08. Especificación de Tickets en Jira y Protocolo Anti-Alucinación**](./docs/08-especificacion-de-tickets-jira.md)  
   Contrato exhaustivo de especificación previa: límites IN/OUT of scope, contratos JSON estrictos, matriz de errores, persistencia SQL/SPs y directivas TDD.

---

## 📐 Topología y Flujo General

```mermaid
flowchart TD
    GERENTE["👔 Tech Lead / Gerente (Humano)<br/><i>Estrategia, alcance, desempate, merge final</i>"]
    PM["📐 PM & Arquitecto Líder (Agente Orquestador)<br/><i>Tickets, división atómica, auditoría, orquestación</i>"]
    
    subgraph TECNICOS ["🛠️ Escuadrón Técnico (Subagentes Aislados)"]
        TEST_UNIT["QA Unitario (Core & Bordes)"]
        TEST_INTEG["QA Integración (Contratos & Capas)"]
        TEST_FUNC["QA Funcional (Requerimientos / BDD)"]
        DEV["Clean Developer (Código limpio)"]
        RED_TEAM["Adversarial Red Team (Fuzzing & Property-Based)"]
    end

    RUNNERS["⚙️ Self-Hosted Runners + CPU Local<br/><i>Fuzzing, Stryker/Mutmut, Linter (0 USD SaaS CI)</i>"]

    GERENTE -->|"Directivas y Presupuesto"| PM
    PM -->|"1. Fase Roja: Órdenes atómicas"| TEST_UNIT & TEST_INTEG & TEST_FUNC
    PM -->|"2. Fase Verde: Sin tocar tests"| DEV
    PM -->|"3. Ataque Adversarial: Módulos críticos"| RED_TEAM
    RED_TEAM -.->|"Bug encontrado - Nuevo Rojo"| DEV
    TECNICOS -->|"Código y Tests"| PM
    PM -->|"Push + MR + Disparo de Jobs"| RUNNERS
    RUNNERS -->|"Reportes OSS (Verde / Rojo)"| PM
    PM -->|"Resumen Ejecutivo listo para merge"| GERENTE
```

---

## ⚡ Quick Start (3 pasos)

```powershell
# 1. Clonar el framework
git clone https://github.com/ricardodeleone/FrameworkOrquestacionTDD.git
cd FrameworkOrquestacionTDD

# 2. Sincronizar los skills con tu agente de IA preferido
# Opciones: antigravity | claude | cursor | codex | custom
.\vigia-sync.ps1 -Agent claude

# 3. Inicializar la estructura .vigia/, docs/architecture.md y AGENTS.md en tu proyecto
#    En la primera corrida detecta herramientas instaladas y genera .vigia/config.json
.\vigia-init.ps1 -TargetDir "C:\ruta\a\tu\proyecto"

# (Opcional) Sin prompts interactivos (usa valores recomendados detectados)
.\vigia-init.ps1 -TargetDir "C:\ruta\a\tu\proyecto" -NonInteractive

# (Opcional) Actualizar AGENTS.md en un repo existente sin pisar .vigia/
.\vigia-init.ps1 -TargetDir "C:\ruta\a\tu\proyecto" -Update
```

---

## 🚀 Herramientas, Skills y Sincronización

* ⚡ [`vigia-sync.ps1`](./vigia-sync.ps1): Sincroniza `skills/` hacia la carpeta de configuración de tu agente (**Claude Code**, **Cursor**, **Codex**, **Antigravity** o ruta custom) manteniendo este repositorio como **única fuente de verdad**.
* 🛠️ [`vigia-init.ps1`](./vigia-init.ps1) & [`vigia-doctor.ps1`](./vigia-doctor.ps1): Inicializa `.vigia/`, `docs/architecture.md` y copia [`AGENTS.md`](./AGENTS.md) en cualquier proyecto (soporta `-TargetDir` / `-TargetRepoPath` y `-Update` para actualizar `AGENTS.md` sin pisar `.vigia/`).
* 🧭 [`AGENTS.md`](./AGENTS.md): Directiva raíz *Thin Harness* con separación entre **Enjambre Completo** (Fase Roja → Verde → Red Team) y **Vía Rápida** (whitelist cerrada para docs, typos y lint).
* 📜 [`CHANGELOG.md`](./CHANGELOG.md): Registro de versiones y cambios del framework.
* 👁️ [`vigia-watch.ps1`](./vigia-watch.ps1): Script de PowerShell con sensor nativo `System.IO.FileSystemWatcher` (0% CPU y 0 tokens en reposo).
* 🔴 [`skills/tdd-adversarial-tester/`](./skills/tdd-adversarial-tester/SKILL.md): Agente Red Team aislado con Fuzzing nativo, Property-Based Testing (`rapid`, `fast-check`, `hypothesis`, `FsCheck`) y detección de race conditions.
* 📋 [`templates/jira-ticket-template.md`](./templates/jira-ticket-template.md): Plantilla estándar anti-alucinación de grado empresarial para tickets de Jira.
* 🏛️ [`templates/architecture-template.md`](./templates/architecture-template.md): Plantilla de anclaje de arquitectura obligatoria por repositorio.
* 📂 [`.vigia-template/`](./.vigia-template): Plantillas base listas para copiar a cualquier repositorio nuevo (`ordenes.md`, `estado.md`, `pipeline.md`, `bitacora.md`).
