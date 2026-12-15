# Changelog

Todos los cambios relevantes de este proyecto se documentan en este archivo siguiendo [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y [Semantic Versioning](https://semver.org/lang/es/).

## [Unreleased]

## [1.3.0] - 2026-12-15

### Added
- **Wizard de configuración inicial en `vigia-init.ps1` (`.vigia/config.json`):** En la primera corrida detecta herramientas disponibles (`gh`, `glab`, `graphify`, `engram`, `k6`, stack del repo) y consulta una única vez las preferencias con valores recomendados (incluyendo `tool_mode`: `cli-first`, `hybrid`, `cli-anything`, `mcp-first`), omitiendo herramientas no instaladas para evitar errores.
- **Flag `-NonInteractive` en `vigia-init.ps1`:** Permite inicializar repositorios sin prompts usando los valores recomendados auto-detectados.
- **`AGENTS.md`:** Regla de lectura silenciosa de `.vigia/config.json` (y fallback de única vez si falta).

## [1.2.0] - 2026-12-15

### Added
- **Modo Consejo de Arquitectura (Optativo) y `templates/adr-template.md`:** Guía optativa de 3 lentes (*Contrarian*, *First Principles*, *Executor*) en `skills/vigia-orchestrator/SKILL.md` para mitigar complacencia (*sycophancy*) en decisiones críticas, con criterios explícitos de dónde aporta valor y dónde se desaconseja su uso.

## [1.1.0] - 2026-12-15

### Changed
- **Thin Harness en `AGENTS.md` y `skills/vigia-orchestrator/SKILL.md`:** Eliminación de burocracia redundante y lenguaje de alarma, manteniendo aislamiento de contexto (`Testing Swarm` → `Clean Developer` → `tdd-adversarial-tester`), Circuit Breaker de 3 strikes + anti-oscilación, Regla Cero y prohibición de `git add .`.
- **Modos de ejecución explícitos:** Definición de **Enjambre Completo** (default) vs. **Vía Rápida** (whitelist cerrada para docs, typos, lint y config menor, con confirmación previa del humano).
- **`vigia-init.ps1`:** Parámetro principal unificado a `-TargetDir` con alias `-TargetRepoPath` para compatibilidad hacia atrás.
- **`README.md`:** Actualizado el Quick Start y el índice de herramientas para documentar `AGENTS.md`, `CHANGELOG.md` y el flag `-Update` de `vigia-init.ps1`.

### Added
- **`vigia-init.ps1`:** Copia automática de `AGENTS.md` al repositorio destino y soporte del switch `-Update` para actualizar `AGENTS.md` en repos existentes sin sobrescribir `.vigia/` ni `docs/architecture.md`.
- **`CHANGELOG.md`:** Creación del registro de versiones del framework.

## [1.0.0] - 2026-12-15

### Added
- Lanzamiento inicial del **Framework Agéntico Vigía** (agnóstico de lenguaje y de IDE/agente).
- Skills del escuadrón (`vigia-orchestrator`, `clean-developer`, `tdd-unit-tester`, `tdd-integration-tester`, `tdd-functional-tester`, `tdd-adversarial-tester`, `jira-tdd`, `engineering-foundations`).
- Scripts de entorno (`vigia-sync.ps1`, `vigia-init.ps1`, `vigia-doctor.ps1`, `vigia-watch.ps1`), documentación en `docs/` y plantillas en `templates/` y `.vigia-template/`.
