# 06. CI/CD, Seguridad y Gestión en Jira

Este documento describe la integración de herramientas de gestión, control de versiones y seguridad continua sin costos de licencias.

---

## 1. Integración con Jira (vía MCP Atlassian)

El PM gestiona el ciclo de vida del ticket de Jira de forma automatizada mediante llamadas al MCP de Atlassian:

```mermaid
flowchart LR
    BACKLOG["Backlog / To Do"] -->|"PM toma la tarea"| IN_PROGRESS["In Progress"]
    IN_PROGRESS -->|"MR Creado + CI Verde"| IN_REVIEW["In Review"]
    IN_REVIEW -->|"Tech Lead mergea en GitLab"| DONE["Done"]
```

1. **Al iniciar la tarea:** El PM transiciona el ticket a **`In Progress`**, asocia la rama Git creada (`feat/PROY-12-nombre`) y carga los criterios de aceptación en las notas del issue.
2. **Al finalizar la tarea:** Al crearse el Merge Request con pipeline verde, el PM transiciona el ticket a **`In Review`** y lo asigna al Tech Lead.
3. **Al confirmar el merge:** El PM transiciona el ticket a **`Done`** y registra el worklog correspondiente.

---

## 2. Creación Automática de MR en GitLab

El desarrollador utiliza las *push options* nativas de GitLab, eliminando la necesidad de tokens con permisos de API para crear el Merge Request:

```bash
git push origin feat/PROY-12-auth \
  -o merge_request.create \
  -o merge_request.target=dev \
  -o merge_request.title="feat(auth): PROY-12 Validador de firma de tokens" \
  -o merge_request.remove_source_branch
```

---

## 3. Monitoreo de Pipelines con `glab`

El humano autentica la CLI de GitLab una única vez en su máquina local:
```bash
glab auth login --hostname gitlab.com
```

Comandos ejecutados por el orquestador en background:
```bash
# 1. Espera reactiva del pipeline de la rama feature
glab ci status --branch feat/PROY-12-auth --live

# 2. Verificación del pipeline de dev tras el merge
glab ci status --branch dev

# 3. Inspección del log si un job falló
glab ci trace <job-name>
```

---

## 4. Stack de Seguridad Open Source

```mermaid
flowchart LR
    subgraph Auditoria ["Inspección de Seguridad Local & CI"]
        GL["Gitleaks<br/><i>Pre-commit: Bloqueo de API keys & secrets</i>"]
        SG["Semgrep OSS<br/><i>SAST: Patrones de código y fail-secure</i>"]
        TV["Trivy<br/><i>SCA: CVEs en dependencias y filesystem</i>"]
    end
```

* **Gitleaks (Pre-Commit & Runner):**
  ```bash
  gitleaks detect --source . --verbose
  ```
  Si se detecta cualquier clave privada, token JWT o credencial en código o configuración, el commit o pipeline se cancela automáticamente.

* **Semgrep OSS (Análisis Estático de Código):**
  ```bash
  semgrep scan --config auto --error
  ```
  Audita código buscando vulnerabilidades de inyección, referencias prohibidas y violación de patrones de diseño seguros.

* **Trivy (Aqua Security):**
  ```bash
  trivy fs --severity HIGH,CRITICAL .
  ```
  Escanea todas las dependencias del proyecto y falla el build si encuentra vulnerabilidades de severidad alta o crítica sin mitigar.
