# 01. Gobernanza, Topología y Roles

Este documento detalla la estructura jerárquica y operativa del equipo de desarrollo agéntico.

---

## 1. Topología del Equipo

```mermaid
flowchart TD
    GERENTE["👔 Gerente / Director Técnico (Ricardo)<br/><i>Autoridad máxima, negocio, alcance, merge final</i>"]
    PM["📐 PM & Arquitecto Líder (Antigravity)<br/><i>Jira, descomposición atómica, auditoría, orquestación</i>"]
    
    subgraph SWARM ["🛠️ Escuadrón Técnico de Subagentes"]
        subgraph QA ["Escuadrón QA (Testing TDD)"]
            UNIT["QA Unitario<br/><i>Lógica pura y bordes</i>"]
            INTEG["QA Integración<br/><i>Contratos y capas</i>"]
            FUNC["QA Funcional<br/><i>Requerimientos BDD</i>"]
        end
        DEV["Desarrollador<br/><i>Código de producción</i>"]
    end

    RUNNERS["⚙️ GitLab Self-Hosted Runners<br/><i>Cómputo local / propio (\$0 Cloud CI)</i>"]

    GERENTE -->|Directivas & Presupuesto| PM
    PM -->|Órdenes atómicas con criterios| QA
    QA -->|Suite Roja Validada| DEV
    DEV -->|Suite Verde + Código| PM
    PM -->|Push + MR + Disparo de Jobs| RUNNERS
    RUNNERS -->|Pipeline Verde/Rojo| PM
    PM -->|Resumen Ejecutivo listo para merge| GERENTE
```

---

## 2. Definición Detallada de Roles

### A. Gerente / Director Técnico (Ricardo)
* **Responsabilidad:** Visión estratégica, desempate de decisiones de arquitectura o alcance, manejo de credenciales/tokens maestros (`glab`, accesos a repositorios).
* **Autoridad Exclusiva:** Es el **único** que realiza el Merge a ramas protegidas (`dev`, `main`).
* **Interacción:** No se involucra en el ida y vuelta de errores de compilación ni loops técnicos; solo recibe reportes ejecutivos con enlaces a MRs listos o alertas de *Circuit Breaker*.

### B. PM & Arquitecto Líder (Antigravity - Sesión Principal)
* **Responsabilidad:** 
  1. Gestionar el backlog en **Jira** vía MCP (estados *In Progress*, *In Review*, *Done*).
  2. Partir requerimientos complejos en **tareas atómicas** para evitar el *Síndrome de Superman*.
  3. Emitir órdenes numeradas en `.vigia/ordenes.md` con criterios de aceptación explícitos.
  4. Auditar que los tests no sean falsos (*Anti-Bullshit Testing*).
  5. Auditar arquitectura (Clean Architecture, sin referencias circulares o indebidas en el Core).
  6. Controlar la métrica de cobertura ($\ge$ 90% líneas y ramas).
  7. Administrar el *Circuit Breaker* (máx 3 reintentos).
* **Restricción:** No escribe código de producción. Solo ejecuta lecturas de Git con `GIT_OPTIONAL_LOCKS=0`.

### C. Escuadrón QA (Subagentes de Testing)
* **QA Unitario:** Lógica pura de dominio, reglas *fail-secure*, excepciones y valores límite. Cero I/O real.
* **QA Integración:** Contratos entre capas (Dominio ↔ Infraestructura), adaptadores, serializadores, bases de datos o mocks de transporte.
* **QA Funcional:** Casos de uso de negocio completos de punta a punta (Given/When/Then).
* **Restricción:** No escriben código de producción. La suite debe fallar con un **ROJO legítimo**.

### D. Desarrollador (Subagente Dev)
* **Responsabilidad:** Implementar el código de producción mínimo y limpio para hacer pasar los tests a VERDE.
* **Restricción:** **Prohibido tocar archivos de test.** No decide qué tarea hacer a continuación ni hace push directo a ramas protegidas.
