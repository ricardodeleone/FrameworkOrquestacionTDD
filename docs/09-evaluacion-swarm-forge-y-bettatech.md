# Evaluación Técnica: SwarmForge (Uncle Bob) y Análisis BettaTech
## Lineamientos para la Evolución del Framework Vigía

> **Documento:** `FrameworkOrquestacion/docs/09-evaluacion-swarm-forge-y-bettatech.md`  
> **Fecha:** 31 de Octubre de 2026  
> **Propósito:** Registro técnico del análisis comparativo de `unclebob/swarm-forge` y los conceptos de calidad, el dilema del último 10% y métricas deterministas expuestos por BettaTech.

---

## 1. Contexto y Diagnóstico: Los Riesgos del Código Asistido por IA

El análisis de Martí (BettaTech) expone la trampa principal de la IA generativa en el desarrollo de software: **genera código que funciona en la mayoría de los casos y que parece pulido, pero carece de intención de diseño y rigor en los detalles críticos.**

### Principios Identificados
1. **La Trampa del 90%:** La IA acelera drásticamente el primer 90% (esqueletos, endpoints, DTOs, tests superficiales), pero el 10% restante (casos borde, transaccionalidad, manejo de fallas silenciosas, seguridad y despliegue) requiere el mayor esfuerzo cognitivo y disciplina técnica. Abandonar este 10% produce acumulación de *AI slop*.
2. **Tests Tautológicos:** Cuando el mismo agente o prompt genera tanto la lógica como las aserciones, los tests se convierten en un espejo de sus propias asunciones probabilísticas, validando falsos positivos en lugar de reglas de negocio inmutables.
3. **Crecimiento de Código Duplicado y Superficie de Ataque:** La facilidad de generación induce la creación de capas, adaptadores y helpers innecesarios, elevando los puntos potenciales de falla y la exposición ante atacantes.
4. **Métricas DORA de Estabilidad:** El rendimiento real de un equipo no se mide en líneas, commits o tokens, sino en:
   - **Change Fail Rate (CFR):** Tasa de cambios que generan incidentes en producción.
   - **Deployment Rework Rate:** Nivel de retrabajo requerido tras un despliegue supuestamente finalizado.

---

## 2. Hallazgos en SwarmForge (`unclebob/swarm-forge`)

Robert C. Martin ("Uncle Bob") formalizó un enfoque terminal-first para mitigar estos riesgos mediante la parcelación estricta de responsabilidades:

* **Aislamiento por Git Worktrees y tmux:** Cada rol ejecuta en su propio worktree independiente, evitando pisar el índice o el árbol de trabajo de otros agentes.
* **Handoffs Basados en Sistema de Archivos:** Las transiciones entre etapas no son conversaciones informales, sino entregas atómicas con commits auditables.
* **Compuertas de Aprobación Humana:** El operador valida especificaciones formales (Gherkin) antes de permitir la codificación.

### Estructura de Roles de SwarmForge (Modelo Six-Pack)
1. **Specifier:** Modela el comportamiento en especificaciones ejecutables BDD y pausa el flujo hasta recibir visto bueno humano.
2. **Coder:** Implementación mínima sujeta a TDD estricto.
3. **Cleaner:** Refactorización, reducción de complejidad ciclomática (CRAP score) y encapsulamiento sin alterar comportamiento.
4. **Architect:** Control de la Regla de Dependencia de Clean Architecture e inversión de control.
5. **Hardener:** Pruebas de mutación (Mutation Testing) y análisis de vulnerabilidades para evitar falsos verdes.
6. **QA:** Ejecución de suites end-to-end derivadas de las especificaciones iniciales.

---

## 3. Comparativa y Correspondencia con Framework Vigía

| Dimensión | SwarmForge (Uncle Bob) | Framework Vigía | Veredicto & Sinergia |
| :--- | :--- | :--- | :--- |
| **Separación de Roles** | Specifier $\to$ Coder $\to$ Cleaner $\to$ Architect $\to$ Hardener $\to$ QA | Orquestador Líder $\to$ Testing Swarm (Rojo) $\to$ Clean Developer (Verde) $\to$ Auditor | Arquitecturas altamente compatibles. Vigía ya aplica la prohibición de que el Dev toque los tests. |
| **Aislamiento Técnico** | Worktrees locales de Git + tmux | Subagentes (`invoke_subagent`) en ramas Git de feature/bugfix | Incorporar estrategia de worktrees locales para agentes paralelos sin interferencia de index. |
| **Calidad Determinista** | Complejidad ciclomática / CRAP | Linters nativos (`go vet`, `npm run lint`), suites de tests | Sumar obligatoriamente métricas deterministas (complejidad ciclomática y detección de duplicación `dupl`/`jscpd`). |
| **Gobernanza Humana** | Dashboard local con Approval Gates | Regla Cero: Plan upfront + entrega de comandos Git explícitos al usuario | Sostener la Regla Cero. El humano tiene la última palabra sobre Git y arquitectura. |

---

## 4. Próximas Líneas de Acción para el Framework Vigía

1. **Incorporación de Chequeos Anti-Bloat:**
   Auditar que el desarrollador no agregue dependencias, abstracciones o código no estrictamente exigido por las aserciones de la Fase Roja.
2. **Refuerzo de la Fase Roja (Testing Swarm):**
   Garantizar que las suites prueben casos borde, valores nulos/vacíos y condiciones de falla antes de habilitar la fase verde (como se ejecutó en ECOM-44).
3. **Compuertas Deterministas en CI/CD:**
   Integrar herramientas de complejidad ciclomática y escaneo de vulnerabilidades (Trivy / Semgrep OSS) en las pipelines locales del framework.
