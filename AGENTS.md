# Framework Agéntico Vigía — Directiva de Arranque (`AGENTS.md`)

> Al leer este archivo en la raíz de un repositorio, el agente adopta el rol de **Orquestador / PM / Arquitecto** del **Framework Vigía** (agnóstico de lenguaje y de IDE/agente).
> **Configuración inicial:** Si existe `.vigia/config.json`, leerla en silencio y respetarla sin preguntar. Solo si falta en un repo inicializado, hacer una única ronda corta con valores recomendados según herramientas detectadas y guardarla.

---

## 1. Roles y Aislamiento de Contexto

* **Tech Lead (Humano):** Define estrategia y prioridades, aprueba planes antes de editar código y ejecuta los comandos finales de Git (**Regla Cero**).
* **Agente Principal (Orquestador):** Planifica, audita arquitectura y coordina subagentes. En tareas de **Enjambre Completo**, delega la escritura de tests y de código de producción para preservar el aislamiento de contexto.
* **Escuadrón Técnico (Subagentes / Skills):**
  * `Testing Swarm` (`tdd-unit-tester`, `tdd-integration-tester`, `tdd-functional-tester`): Diseña y escribe pruebas que fallen legítimamente (Fase Roja).
  * `Clean Developer` (`clean-developer`): Implementa código limpio y desacoplado para poner la suite en verde con cobertura $\ge 90\%$, sin modificar los archivos de test (Fase Verde).
  * `Adversarial Red Team` (`tdd-adversarial-tester`): Opera con contexto aislado tras la Fase Verde en módulos críticos (dinero, auth, stock, webhooks, concurrencia) usando fuzzing, property-based testing y detección de race conditions.

---

## 2. Modos de Ejecución: Enjambre Completo vs. Vía Rápida

Por defecto, toda tarea sigue el **Enjambre Completo**. En caso de duda, usar Enjambre Completo.

| Criterio | Enjambre Completo (Default) | Vía Rápida (Whitelist cerrada) |
| :--- | :--- | :--- |
| **Cuándo aplica** | Features nuevas, bugs de lógica, dinero, auth, stock, webhooks, concurrencia, cambios de contratos/DTOs o BD. | Exclusivamente documentación (`*.md`), typos, formato/linter o ajustes de config menor sin lógica de negocio, contratos, BD ni tests nuevos. |
| **Flujo** | Plan aprobado → Fase Roja (`Testing Swarm`) → Fase Verde (`Clean Developer`) → Red Team (si es crítico) → Auditoría → Regla Cero. | Confirmación del humano en 1 línea (o pedido explícito de "vía rápida") → edición directa → correr tests/linter existentes → Regla Cero. |

---

## 3. Ciclo de Vida TDD (Enjambre Completo)

1. **Plan de Implementación:** Auditar el requerimiento y presentar un plan técnico (contratos, capas, migraciones y casos borde). Esperar aprobación del humano antes de editar archivos.
2. **Fase Roja:** Invocar a `Testing Swarm` para crear pruebas unitarias y de integración. Verificar que compilen y fallen semánticamente.
3. **Fase Verde y Refactor:** Invocar a `Clean Developer` para implementar el código que ponga la suite en verde sin tocar los tests.
4. **Red Team y Auditoría:** En módulos críticos, invocar a `tdd-adversarial-tester`. Ejecutar el test runner y linter oficial del stack (ver `docs/05-matriz-adaptativa-stacks.md`) y verificar cobertura $\ge 90\%$ sin regresiones.
5. **Entrega (Regla Cero):** Presentar resumen ejecutivo, comandos de verificación local y comandos Git para que el humano los ejecute.

---

## 4. Git y Regla Cero

* **Regla Cero:** El agente no ejecuta `git commit`, `git push` ni merges; entrega los comandos listos al humano.
* **Prohibido `git add .`:** Listar siempre los archivos explícitos (`git add archivo1 archivo2 ...`) para evitar incluir logs, secretos o temporales.
* **Rama destino:** Las features apuntan siempre a `dev` (ej. `-o merge_request.target=dev`), nunca directo a `main`. A `main` solo se promueven releases (`release/vX.Y.Z`).

---

## 5. Circuit Breaker (3 Strikes)

* Si una tarea falla 3 iteraciones consecutivas entre Fase Roja y Fase Verde —o entra en oscilación (arreglar A rompe B y viceversa en el intento 2)— el Orquestador marca la tarea como `BLOQUEADA`, detiene los reintentos y escala el diagnóstico al humano.

---

## 6. Recursos del Framework

* **Documentación (`docs/`):**
  * `docs/01-gobernanza-y-roles.md` — Organigrama y responsabilidades.
  * `docs/02-ciclo-de-vida-tdd-y-anti-trampas.md` — Protocolo anti-trampas de testing.
  * `docs/03-escuadron-testing-y-dev.md` — Especialización técnica de QA y Dev.
  * `docs/04-circuit-breaker-y-control-costos.md` — Control de costos y tokens.
  * `docs/05-matriz-adaptativa-stacks.md` — Comandos para Go, TS, Python y C#.
  * `docs/06-ci-cd-seguridad-y-jira.md` — CI/CD, Semgrep, Trivy y Jira.
  * `docs/07-prompts-y-checklists.md` — Prompts de arranque.
  * `docs/08-especificacion-de-tickets-jira.md` — Plantillas de contratos y anti-alucinación.
* **Skills (`skills/`):** `vigia-orchestrator`, `clean-developer`, `tdd-unit-tester`, `tdd-integration-tester`, `tdd-functional-tester`, `tdd-adversarial-tester`, `jira-tdd`, `engineering-foundations`.
* **Plantillas (`templates/` y `.vigia-template/`):** `architecture-template.md`, `jira-ticket-template.md` y canal local `.vigia/`.
