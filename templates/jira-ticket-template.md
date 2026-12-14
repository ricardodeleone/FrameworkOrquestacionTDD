# Plantilla Estándar Anti-Alucinación para Tickets de Jira (Framework Vigía)

> **Propósito:** Esta plantilla define el estándar innegociable de especificación para cualquier ticket de Jira que deba ser procesado por el escuadrón multiagente (Supervisor, Testing Swarm, Clean Developer). Su objetivo es eliminar ambigüedades, cortar la expansión no autorizada de alcance (*feature creep*), blindar la arquitectura limpia y garantizar contratos de API estables para el Frontend.

---

```markdown
# [ECOM-XXX] [BACK | FRONT | FULLSTACK] Título Descriptivo de la Tarea

---

## 1. Contexto, Objetivo y Delimitación de Alcance
- **Épica / Dominio:** [Logística Zipnova | Pagos Mercado Pago | Facturación ARCA | Admin Tienda | Core Resiliencia]
- **Componente / Repo:** [`ecommerce-back` (Go) | `ecommerce-front` (React/Vite)]
- **Etiquetas Oficiales (Máximo 2):**
  - **Área (elegir una):** `backend` | `frontend`
  - **Ola (elegir una):** `ola-1` | `ola-2` | `ola-3`
  *(Prohibido agregar etiquetas libres adicionales; los dominios se agrupan por Épica).*
- **Objetivo de Negocio:**
  > [Descripción concisa del problema que resuelve y el valor que entrega al usuario final o al sistema]
- **En Alcance (IN-SCOPE):**
  - [Qué SI debe hacer el agente en esta tarea]
- **Fuera de Alcance (OUT-OF-SCOPE - Prohibido Alucinar/Extender):**
  - [Qué NO debe tocar el agente en esta tarea para evitar feature creep o refactors no solicitados]

---

## 2. Anclaje Arquitectónico (Clean / Hexagonal Architecture)
El agente debe ceñirse estrictamente a las capas delimitadas:

| Capa | Archivo / Paquete Afectado | Responsabilidad Permitida |
|---|---|---|
| **Domain (Core)** | `internal/domain/...` | Entidades puras, Value Objects e invariantes de negocio. Cero dependencias externas. |
| **Use Cases (App)** | `internal/usecase/...` | Orquestación del flujo, validación de reglas de aplicación y DTOs de entrada/salida. |
| **Ports (Interfaces)** | `internal/ports/...` | Interfaces de Gateways y Data Mappers (`IShippingGateway`, `IStoreInfoRepository`). |
| **Adapters (Infra)** | `internal/infra/...` | Implementación con `database/sql` (Data Mapper) o cliente HTTP externo. **CERO ORMs PESADOS.** |
| **Delivery (HTTP)** | `internal/delivery/http/...` | Router, Middlewares, Handlers HTTP, binding de JSON y mapeo de status codes. |

---

## 3. Modelo de Datos y Persistencia (SQL / Stored Procedures)
- **Tablas Involucradas:** `[nombre_tabla]`
- **Campos Afectados:**
  - `campo_1`: `VARCHAR(100)` NOT NULL (descripción/índice)
  - `campo_2`: `DECIMAL(10,2)` DEFAULT 0.00
- **Stored Procedures / Consultas Directas:**
  - Nombre: `sp_nombre_del_procedimiento`
  - Parámetros IN: `(p_param1 VARCHAR, p_param2 INT)`
  - Retorno / SELECT: `(id, nombre, estado, created_at)`
- **Estrategia de Concurrencia e Integridad:**
  - [Transaccionalidad ACID con `db.BeginTx()` | Bloqueo pesimista | Idempotencia por constraint UNIQUE]

---

## 4. Contrato de API HTTP y Matriz de Errores Exhaustiva
- **Ruta & Verbo:** `POST /api/v1/...`
- **Autenticación & Permisos:** [Público | Bearer JWT (Roles: `admin`, `seller`, `buyer`)]
- **Request Headers:**
  - `Content-Type: application/json`
  - `Idempotency-Key: <UUID>` *(si aplica)*

### Request Payload (JSON Schema Estricto)
```json
{
  "campo_string": "string (min: 3, max: 100, requerido)",
  "monto": 1500.50, // float64 (positivo, requerido)
  "metadata_opcional": "string (opcional)"
}
```

### Response 200 OK / 201 Created
```json
{
  "status": "success",
  "data": {
    "id": 123,
    "estado": "ACTIVE",
    "updated_at": "2026-10-13T22:00:00Z"
  }
}
```

### Matriz de Códigos de Error (Manejo Explícito)
| Código HTTP | Código Interno | Causa Raíz | Payload de Error |
|---|---|---|---|
| `400 Bad Request` | `INVALID_PAYLOAD` | Falla validación de schema o tipo de dato | `{"error": "INVALID_PAYLOAD", "details": ["monto debe ser > 0"]}` |
| `401 Unauthorized` | `UNAUTHENTICATED` | Token ausente, corrupto o expirado | `{"error": "UNAUTHENTICATED", "message": "Sesión inválida"}` |
| `403 Forbidden` | `FORBIDDEN_ROLE` | Usuario autenticado pero sin rol suficiente | `{"error": "FORBIDDEN_ROLE", "message": "Acceso restringido a administradores"}` |
| `404 Not Found` | `RESOURCE_NOT_FOUND` | El ID consultado no existe en BD | `{"error": "RESOURCE_NOT_FOUND", "message": "Registro no encontrado"}` |
| `409 Conflict` | `STATE_CONFLICT` | Violación de estado (ej. ya procesado) | `{"error": "STATE_CONFLICT", "message": "La orden ya fue despachada"}` |
| `502 Bad Gateway` | `UPSTREAM_FAILURE` | Falla o timeout en servicio externo (Zipnova/MP/ARCA) | `{"error": "UPSTREAM_FAILURE", "message": "Servicio de logística no disponible"}` |

---

## 5. Resiliencia, Fallos y Seguridad (ISO 27001 / OWASP)
- **Timeouts en I/O Externo:** Timeout estricto de `X segundos` con `context.WithTimeout(ctx, 5*time.Second)`.
- **Política Fail-Secure:** Si el upstream falla, la transacción local hace `Rollback()`. Prohibido dejar registros huérfanos.
- **Protección de Secretos:** Prohibido loguear tokens de Mercado Pago, claves privadas de ARCA o datos sensibles.
- **Sanitización:** Todo input validado antes de entrar a la capa de Casos de Uso.

---

## 6. Telemetría y Logs Estructurados
- **Eventos a Emitir:**
  - `logger.Info("modulo_operacion_iniciada", zap.String("id", ...))`
  - `logger.Error("modulo_operacion_fallida", zap.Error(err), zap.String("contexto", ...))`

---

## 7. Criterios de Aceptación (Given / When / Then)
- **Escenario 1 (Camino Feliz):**
  - **Given** [El usuario es admin y envía un payload válido con credenciales correctas]
  - **When** [Se ejecuta `POST /api/v1/...`]
  - **Then** [Se persiste en BD vía Data Mapper, devuelve 200/201 con el schema exacto]
- **Escenario 2 (Validación de Entrada):**
  - **Given** [El payload omite un campo requerido o el monto es negativo]
  - **When** [Se invoca el endpoint]
  - **Then** [Devuelve 400 Bad Request sin tocar la base de datos ni servicios externos]
- **Escenario 3 (Tolerancia a Falla de Servicio Externo):**
  - **Given** [La API de Zipnova / MP / ARCA devuelve HTTP 500 o responde con timeout]
  - **When** [Se ejecuta la operación]
  - **Then** [Se captura el error, se hace rollback en BD, se loguea structured error y se retorna 502 Bad Gateway]

---

## 8. Directivas para el Escuadrón TDD (DoD - Definition of Done)
- [ ] **1. Fase Roja (Testing Swarm):**
  - `tdd-unit-tester`: Suite unitaria de casos de uso y dominio en memoria con fixtures puras (0 llamadas a BD/Red).
  - `tdd-integration-tester`: Suite de integración para Data Mapper y llamadas externas simuladas con `httptest.Server`.
  - Los tests deben fallar inicialmente por motivos de negocio legítimos.
- [ ] **2. Fase Verde (Clean Developer):**
  - Implementar el código productivo desacoplado para poner los tests en verde.
  - **PROHIBIDO MODIFICAR LOS ARCHIVOS DE TEST.**
- [ ] **3. Cobertura Innegociable:**
  - $\ge$ 90% en líneas y ramas verificado mediante `go test -coverprofile=coverage.out`.
- [ ] **4. Linter:** Compilación limpia sin errores en `golangci-lint`.

---

## 9. Vínculos, Trazabilidad y Desbloqueos en Jira
- **Origen GitLab:** `Issue #XX` en `ecommerce5990336/...`
- **Dependencias:**
  - **Bloqueado por:** [Ninguno | `ECOM-XX`]
  - **Bloquea a:** [`ECOM-YY` (Frontend Nikky)]
```
