# 08 - Especificación de Tickets en Jira y Protocolo Anti-Alucinación

## 1. El Riesgo: Ambigüedad y Alucinación Multiagente
En sistemas multiagente autónomos, la causa principal de fallas críticas, generación de deuda técnica y quema innecesaria de tokens radica en la **vaguedad de los requerimientos**. Si un ticket se describe como un párrafo libre o una idea general:
1. El agente asume contratos de API que no coinciden con lo que espera el Frontend.
2. El agente viola la arquitectura limpia inventando capas intermedias o importando ORMs pesados.
3. El agente olvida manejar timeouts o errores de upstreams (Zipnova, Mercado Pago, ARCA), provocando caídas silenciosas o estados corruptos en la base de datos.
4. El agente cae en bucles de alucinación intentando refactorizar código fuera del alcance.

---

## 2. La Regla de Oro: Especificación Exhaustiva Upfront
Todo ticket que ingrese al backlog de Jira para ser procesado por el Framework Vigía debe contar con la plantilla formal ubicada en:
[`templates/jira-ticket-template.md`](../templates/jira-ticket-template.md)

### Secciones Obligatorias y su Función de Blindaje:

| Sección | Función Técnica | Efecto Anti-Alucinación |
|---|---|---|
| **1. Delimitación de Alcance** | Define `IN-SCOPE` y `OUT-OF-SCOPE`. | Corta de raíz el *feature creep* y prohíbe tocar archivos no autorizados. |
| **2. Anclaje Arquitectónico** | Mapea capas (Domain, Use Cases, Ports, Adapters, Delivery). | Impide mezclar lógica de negocio en controllers o infraestructura. |
| **3. Modelo de Datos** | Tablas, columnas y Stored Procedures exactos. | Obliga a usar Data Mappers livianos y prohíbe ORMs pesados. |
| **4. Contrato HTTP Estricto** | Payloads JSON tipados y Matriz de Errores completa. | Genera un contrato inmutable para Nikky (Front) y el escuadrón TDD. |
| **5. Resiliencia & Seguridad** | Timeouts, Rollback transaccional y protección ISO 27001. | Previene bloqueos por servicios externos caídos y fugas de secretos. |
| **6. Telemetría Estructurada** | Eventos estructurados de logging y métricas. | Garantiza observabilidad sin saturar logs con texto plano. |
| **7. Criterios de Aceptación** | Escenarios Given / When / Then (Camino feliz y bordes). | Orienta directamente la creación de pruebas unitarias y funcionales. |
| **8. Directivas TDD** | Fase Roja previa a Fase Verde, cobertura $\ge$ 90%. | Asegura la inviolabilidad de las pruebas antes de codear producción. |
| **9. Vínculos y Bloqueos** | Dependencias explícitas en Jira (`blocks` / `is blocked by`). | Evita que el frontend trabaje sobre contratos inexistentes. |

---

## 3. Protocolo de Aprobación por el Tech Lead / Gerente (Humano)
Ningún ticket puede pasar al estado **En Progreso** sin haber sido redactado o validado bajo este estándar. 

El Orquestador (Agente Orquestador) es responsable de:
1. Analizar la necesidad de negocio o bug reportado.
2. Completar la plantilla técnica exhaustiva con todos los campos tipados.
3. Presentar la especificación al Gerente.
4. Una vez aprobada, sincronizarla con Jira y delegar al Testing Swarm.

---

## 4. Taxonomía de 5 Etiquetas Oficiales y Separación Back/Front
Para evitar el *"label bloat"* (proliferación de etiquetas inútiles que destruyen los filtros en Jira), se establece un catálogo cerrado de exactamente **5 etiquetas oficiales**. Prohibido crear o asignar etiquetas por fuera de esta lista:

### A. Etiquetas de Área (Excluyentes):
- `backend`: Código Go, MySQL, Stored Procedures, APIs y Docker backend en `ecommerce-back`.
- `frontend`: Código React, Vite, CSS, componentes UI en `ecommerce-front`.

### B. Etiquetas de Ola Operativa / Prioridad (Excluyentes):
- `ola-1`: Bloqueantes de producción, hotfixes de integración y certificados caídos.
- `ola-2`: Funcionalidades de negocio core y panel administrativo dinámico.
- `ola-3`: Mantenimiento, optimización, resiliencia y telemetría.

### C. Convención Visual de Título y Bloqueos:
1. **Prefijo en Título:** Todo ticket debe iniciar con `[BACK]` o `[FRONT]` (o `[FULLSTACK]` en excepciones).
2. **Handshake de Bloqueo:** Toda tarea de Frontend dependiente de un endpoint debe vincularse mediante el enlace nativo de Jira **`is blocked by`** al ticket de Backend correspondiente. No se inicia desarrollo de UI sin contrato de Backend verificado.
3. **Agrupación de Negocio:** No se usan etiquetas de módulos. Los dominios se agrupan exclusivamente mediante las **Épicas** de Jira.
