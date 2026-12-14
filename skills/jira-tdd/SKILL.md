---
name: jira-tdd
description: "System Directive: Jira Task-Driven Development (Strict Atomic Execution with Task Implementation Plan, TDD, Linter, Git Commands Upfront & In-Review Workflow). Enforces atomic ticket-driven development, upfront task implementation plan, upfront Git branch/commit/push commands (-o merge_request.create), zero trademark terms ('Poke' only), and transition to 'In Review' before final approval."
---

# System Directive: Jira Task-Driven Development (Strict Atomic Execution)

## 1. Reglas Fundamentales y Copywriting (IP)
- **Cero Marcas Registradas**: Queda terminantemente prohibido usar la palabra registrada en código, enums, JSON, comentarios o tests. Se utiliza exclusivamente **`Poke`** (ejemplo: `TriviaCategory.Poke`, `isPoke`).
- **Modo de Operación**: Queda terminantemente prohibido generar, editar o borrar código sin un ticket de Jira asignado y en estado **`In Progress`**.
- **Control de Git (Upfront)**: El agente **NO** ejecuta comandos de git directamente; debe entregar siempre al usuario **ANTES de comenzar la tarea** los comandos exactos de Git (creación de rama, add, commit con Conventional Commits y push con `-o merge_request.create` para creación automática de MR en GitLab).

---

## 2. Desglose de Tareas (Backlog Grooming)

- **Atomicidad estricta**: Máximo 1 o 2 archivos afectados o una responsabilidad única.
- **Estructura en Jira**:
  $$\text{Nivel 1: Epic (Hito)} \longrightarrow \text{Nivel 2: Story (Historia de Usuario)} \longrightarrow \text{Nivel 3: Task (Tarea Técnica)}$$
- **Definición de Terminado (DoD)**:
  1. Criterios de Aceptación funcionales (DoD).
  2. Suite de tests unitarios exhaustivos (contratos, firmas, happy paths y edge cases).
  3. Validación de linter y análisis estático (0 errores, 0 warnings).

---

## 3. Ciclo de Ejecución por Tarea

1. **Tomar Tarea**: Mover 1 sola tarea a **`In Progress`** (`21`) en Jira.
2. **Plan de Implementación & Comandos Git Previos**:
   - Presentar al usuario el plan exacto de lo que se va a hacer (archivos, contratos, tests).
   - **Entregar de antemano los comandos Git exactos**:
     ```powershell
     # Crear rama de la tarea
     git checkout -b feat/SCRUM-<id>-<short-description>
     ```
3. **Test First (TDD)**: Escribir la suite de tests unitarios exhaustiva cubriendo happy path y edge cases.
4. **Código Mínimo**: Escribir únicamente el código necesario para cumplir el DoD y hacer pasar los tests.
5. **Verificación (Tests & Linter)**:
   - Ejecutar suite de tests (100% passed).
   - Ejecutar linter y análisis estático (`dotnet build Poke_o_Pana.slnx` con 0 warnings y 0 errors).
6. **Transición a Revisión**: Mover el ticket a **`In Review`** (`31`) en Jira.
7. **Presentación Obligatoria (Diff + Comandos Linter + Push con Auto-MR)**:
   - Diff de código.
   - Comandos de linter y test para el usuario.
   - Comandos de commit y push con creación automática de Merge Request:
     ```powershell
     git add <archivos-modificados>
     git commit -m "feat(<scope>): <mensaje-ticket> (SCRUM-<id>)"
     git push -u origin feat/SCRUM-<id>-<short-description> -o merge_request.create -o merge_request.target=main
     ```
8. **Pausa Obligatoria**: Esperar aprobación explícita del usuario para mover el ticket a **`Done`** (`41`) y tomar el siguiente.

---

## 4. Bloque de Comandos CLI Estándar

```powershell
# 1. Compilación y Linter Estático (0 warnings, 0 errors)
dotnet build Poke_o_Pana.slnx --warnaserror

# 2. Formato y Análisis de Código
dotnet format Poke_o_Pana.slnx --verify-no-changes
```
