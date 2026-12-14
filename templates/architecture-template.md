# Especificación de Arquitectura de Software

**Proyecto:** [NOMBRE_DEL_PROYECTO]  
**Aprobado por:** Ricardo (Gerente / Director Técnico)  
**Fecha de Aprobación:** [AAAA-MM-DD]  
**Estado:** VIGENTE — MANDATORIO

> [!IMPORTANT]
> Este documento manda sobre cualquier sugerencia o propuesta de los agentes de IA.
> Ningún subagente puede introducir dependencias, patrones o librerías que contradigan estas directivas sin aprobación explícita del Gerente.

---

## 1. Estilo Arquitectónico

* **Topología:** [Clean Architecture | Hexagonal (Ports & Adapters) | Domain-Driven Design (DDD) | Microservicios]
* **Dirección de Dependencias:** Hacia el Dominio/Core. El núcleo nunca referencia infraestructura, frameworks web ni librerías de persistencia.
* **Separación de Responsabilidades:**
  - **Dominio / Core:** Entidades, Value Objects inmutables, Domain Services y especificaciones de negocio puras.
  - **Aplicación:** Casos de uso, orquestación de Dataflows, DTOs y puertos/interfaces.
  - **Adaptadores / Infraestructura:** Implementación de persistencia, clientes HTTP, serializadores y controladores.

---

## 2. Política de Persistencia & Acceso a Datos (Anti-ORM)

* **Directiva:** Se prohíben terminantemente los ORMs pesados (Entity Framework clásico, Hibernate o similares con change tracking opaco y abstracciones con fugas).
* **Patrón Oficial:** **Data Mapper Desacoplado (Martin Fowler)**.
  - Biblioteca/módulo de conexión liviano y dedicado.
  - Interfaces de mapeo explícitas (`IMapper<T>`, Gateways) que convierten entre el almacenamiento y los objetos de dominio.
  - Consultas/procedimientos SQL explícitos, predecibles y de alto rendimiento.
  - Reimplementable en tests mediante fixtures o mappers en memoria.

---

## 3. Dataflows & Manejo de Flujo

* Cada feature o caso de uso se modela como un **Dataflow** unidireccional:
  `Entrada ➔ Validación Fail-Secure ➔ Lógica de Dominio ➔ Data Mapper ➔ Salida`.
* **Manejo de Errores:** Se adopta el patrón **Railway-Oriented Programming (ROP)** / `Result<T, Error>` para evitar el uso de excepciones como control de flujo normal. Las excepciones solo se reservan para fallas catastróficas o bugs imprevistos.

---

## 4. Seguridad, Privacidad y Red

* **Fail-Secure:** Ante cualquier dato no previsto, estado corrupto o timeout, el sistema rechaza por defecto; nunca deja pasar.
* **Aislamiento de Datos:** En entornos multi-cliente, el contexto sale del token/sesión autenticada; prohibido recibir IDs de tenant por parámetros modificables.
* **SSRF Shield:** Toda llamada saliente a URLs configuradas por usuarios debe validar allowlist de esquema/host, resolver DNS previamente, rechazar IPs privadas/loopback y deshabilitar redirecciones automáticas.
* **Privacidad de Datos:** Prohibido loguear contraseñas, tokens JWT, datos personales (PII) o payloads completos de configuración.

---

## 5. Decisiones de Implementación del Gerente (Innegociables)

Esta sección contiene las decisiones firmadas por Ricardo. Cualquier cambio requiere escalamiento y nueva aprobación:

1. **Decisión 1:** [Describir decisión puntual, ej. "Uso de Dapper exclusivamente como micro-mapper en capa de infraestructura"]
2. **Decisión 2:** [Describir decisión puntual, ej. "Validación de tokens exclusivamente vía ACL propia sin exponer SDK externo en Core"]
3. **Decisión 3:** [Describir decisión puntual, ej. "Manejo de transacciones atómicas a nivel de Unit of Work ligero sobre DbTransaction"]
