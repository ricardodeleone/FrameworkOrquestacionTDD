# 03. Escuadrón de Testing y Desarrollador

Este documento especifica la división del equipo técnico en subagentes especializados, sus alcances y límites de operación.

---

## 1. Topología del Escuadrón Técnico

```mermaid
flowchart LR
    PM["PM / Arquitecto<br/>(Agente Orquestador)"]
    
    subgraph Testing_Swarm ["Escuadrón QA (Testing TDD)"]
        UNIT["QA Unitario"]
        INTEG["QA Integración"]
        FUNC["QA Funcional"]
    end

    DEV["Subagente Desarrollador"]

    PM -->|"Casos de Uso & Specs"| FUNC
    PM -->|"Contratos & Capas"| INTEG
    PM -->|"Lógica Dominio & Bordes"| UNIT

    UNIT & INTEG & FUNC -->|"Suite Roja Consolidada"| PM
    PM -->|"Orden de Implementación"| DEV
    DEV -->|"Código de Producción Limpio"| PM
```

---

## 2. Detalle de los Subagentes de QA

### 1. QA Unitario (Dominio & Casos Borde)
* **Objetivo:** Probar la lógica pura, algoritmos, transformaciones de datos y reglas de negocio del dominio.
* **Características:**
  - Pruebas ultra-rápidas en memoria (sin I/O, sin red, sin base de datos).
  - Casos de borde: desbordes numéricos, cadenas nulas/vacías, colecciones vacías, caracteres especiales.
  - Comprobación de reglas *Fail-Secure*: ante estados inconsistentes, las entidades del dominio deben arrojar excepciones de dominio controladas.

### 2. QA Integración (Contratos entre Capas)
* **Objetivo:** Validar la interacción entre capas (Dominio ↔ Aplicación ↔ Infraestructura).
* **Características:**
  - Comprobación de repositorios (usando bases en memoria o SQLite efímero).
  - Serialización y deserialización de DTOs / Payloads.
  - Contratos de clientes HTTP o adaptadores de servicios externos (usando mocks de transporte, ej. `MockHttpMessageHandler` o `httptest` en Go).
  - Verificación de políticas de seguridad, autorización y headers de seguridad.

### 3. QA Funcional / Aceptación (BDD & Requerimientos)
* **Objetivo:** Probar el comportamiento del sistema desde la perspectiva del consumidor o usuario de negocio.
* **Características:**
  - Sintaxis declarativa estilo Given / When / Then.
  - Validación de los criterios de aceptación completos definidos en el ticket de Jira.
  - Verificación de flujos transaccionales completos.

---

## 3. El Subagente Desarrollador (Dev)

* **Rol:** El ejecutor de código de producción.
* **Regla Innegociable #1:** **No puede modificar los archivos de test entregados por el Escuadrón QA.** Si un test falla, la solución reside en el código de producción.
* **Regla Innegociable #2:** No puede agregar dependencias prohibidas. El Core del sistema no puede referenciar librerías de infraestructura, frameworks web o drivers directos de base de datos.
* **Meta de Éxito:** Suite completa en VERDE, cobertura $\ge$ 90% en líneas y ramas, y cero advertencias del linter.
