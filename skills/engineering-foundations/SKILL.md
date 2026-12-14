---
name: engineering-foundations
description: "Core Engineering Standards & Bibliographic Foundations: Clean Architecture & Clean Code (Uncle Bob), Designing Data-Intensive Applications (Martin Kleppmann), Patterns of Enterprise Application Architecture (Martin Fowler), The Pragmatic Programmer (David Thomas & Andrew Hunt), Thinking in Systems (Donella Meadows), AI Engineering (Chip Huyen), Practical Malware Analysis (Sikorski & Honig), and MITRE ATT&CK / ATLAS standards. Enforces rigor in contracts, fault tolerance, telemetry pipelines, agent isolation, systems thinking, and data-driven security architecture."
---

# Core Engineering Standards & Bibliographic Foundations

Esta directiva establece los principios teóricos, patrones de diseño, pensamiento sistémico y reglas de ingeniería obligatorias derivadas de la bibliografía de referencia de Ricardo para todo el ecosistema de proyectos y el **Framework Vigía**.

---

## 📚 1. Cuerpo Bibliográfico Fundamental

### A. Arquitectura y Código Limpio (Robert C. Martin - "Uncle Bob")
* **Clean Architecture & Clean Code**:
  * **Regla de Dependencia**: Las capas internas (Entidades y Casos de Uso / Dominio) no conocen los detalles externos (bases de datos, frameworks web, mensajería, I/O).
  * **S.O.L.I.D. estricto**:
    * *Single Responsibility Principle (SRP)*: Una clase o módulo tiene una única razón para cambiar.
    * *Open/Closed Principle (OCP)*: Extensible para nuevos motores, adaptadores o transportistas sin modificar el core.
    * *Liskov Substitution Principle (LSP)*: Adaptadores e implementaciones intercambiables.
    * *Interface Segregation Principle (ISP)*: Interfaces y contratos pequeños y específicos.
    * *Dependency Inversion Principle (DIP)*: Inversión de dependencias mediante interfaces y abstracciones.
  * **Código Expresivo y Libre de Ambigüedad**: Nombres reveladores de intención, funciones pequeñas de nivel de abstracción único, manejo limpio de errores sin ensuciar la lógica de negocio.

---

### B. Pragmatismo y Artesanía de Software (David Thomas & Andrew Hunt - "The Pragmatic Programmer")
* **DRY (Don't Repeat Yourself)**: Toda pieza de conocimiento debe tener una representación única, no ambigua y autoritativa dentro del sistema. Cero duplicación en contratos, modelos y lógica de negocio.
* **Ortogonalidad (Orthogonality)**: Eliminar efectos secundarios entre componentes no relacionados. Cambiar la base de datos o el proveedor de mensajería/logística no altera las reglas de negocio ni el frontend.
* **Programación Defensiva (Defensive Programming)**:
  * Validación y sanitización estricta en las fronteras del sistema.
  * Timeouts duros en cada llamada externa o I/O para evitar inanición de recursos (*Resource Starvation*).
  * Manejo explícito de excepciones y errores de dominio.
* **Diseño por Contrato (Design by Contract - DBC)**: Precondiciones, postcondiciones e invariantes inmutables en cada servicio.
* **Tracer Bullets (Balas Trazadoras)**: Construcción de prototipos funcionales de punta a punta (End-to-End) verificables temprano en lugar de sobre-ingeniería aislada.
* **Ventanas Rotas (Broken Windows)**: Ningún parche rápido, *hack* o deuda técnica visible debe quedar sin reparar; la degradación de calidad se contagia si se tolera un primer compromiso de diseño.
* **Piedras en la Sopa (Stone Soup) & Progreso Incremental**: Actuar como catalizador del cambio continuo mediante incrementos pequeños, testeables y de alto valor sin paralizar la arquitectura.

---

### C. Pensamiento en Sistemas (Donella H. Meadows - "Thinking in Systems: A Primer")
* **Estructura del Sistema (Stocks, Flows & Feedback Loops)**:
  * **Stocks (Acumuladores)**: Identificar qué almacena estado en el sistema (stock de inventario, colas de órdenes pendientes, saldo de cuenta, conexiones de base de datos).
  * **Flows (Flujos de Entrada y Salida)**: Tasas a las que los stocks crecen o decrecen (tasa de compras, reposiciones, cancelaciones, expiración de órdenes).
  * **Bucles de Realimentación (Feedback Loops)**:
    * *Bucles de Equilibrio (Balancing / Stabilizing Loops)*: Mecanismos que buscan estabilidad (ej: reservas de stock con expiración automática, circuit breakers ante fallos externos).
    * *Bucles de Refuerzo (Reinforcing Loops)*: Dinámicas de crecimiento o colapso acelerado (ej: cascadas de reintentos sin backoff exponencial que saturan servicios externos).
* **Demoras (Delays) y Desfases**: Comprender que los cambios en flujos toman tiempo en reflejarse en los stocks. Diseñar con tolerancia al retraso (ej: confirmación asíncrona de transferencias bancarias, conciliación de pagos y webhooks).
* **Puntos de Apalancamiento (Leverage Points)**:
  * Intervenir donde un cambio pequeño produce el mayor impacto estabilizador:
    1. *Reglas del sistema* (invariantes de negocio, incentivos, contratos y límites de fallo).
    2. *Estructura de la información* (visibilidad en tiempo real, métricas DORA, telemetría y alertas antes del colapso).
    3. *Objetivos y paradigmas del sistema* (priorizar la resiliencia y simplicidad por sobre la sobre-optimización prematura).
* **Propiedades Emergentes & Anti-Efectos Secundarios**: No evaluar componentes de manera aislada; todo cambio en una política (ej. reordenamiento de destacados o tarifas de envío) altera el comportamiento global del usuario y la carga del servidor.

---

### D. Sistemas Intensivos en Datos (Martin Kleppmann - "Designing Data-Intensive Applications")
* **Confiabilidad (Reliability)**:
  * **Tolerancia a Fallos y Modo Degradado**: Todo componente externo (pasarelas de pago, APIs de logística, microservicios) puede fallar sin corromper el estado global.
  * **Idempotencia Transaccional**: Toda operación de escritura (cobros, cancelaciones, webhooks) debe ser estrictamente idempotente.
* **Mantenibilidad y Evolución de Esquemas (Maintainability & Schema Evolution)**:
  * Contratos JSON explícitos con compatibilidad hacia adelante y hacia atrás.
  * Versionado explícito de migraciones de base de datos sin destructividad (*up* y *down* atómicos).
* **Consistencia de Datos (Eventual Consistency & Single Source of Truth)**:
  * MySQL actúa como almacén transaccional ACID definitivo para órdenes, catálogo y facturación.
  * Redis actúa como buffer de alta velocidad y caché volátil invalidable.

---

### E. Patrones de Arquitectura Empresarial (Martin Fowler - "PoEAA")
* **Data Gateway & Repository Pattern**: Separación absoluta entre la lógica de persistencia/consultas y los controladores de aplicación.
* **Data Mappers Livianos**: Persistencia desacoplada sin dependencias de ORMs pesados monolíticos.
* **Service Layer**: Coordinación de casos de uso de negocio puros que desacoplan los controladores HTTP de la infraestructura física.
* **Transactional Outbox**: Asegurar que eventos, notificaciones por email o llamadas a pasarelas se registren transaccionalmente antes de su despacho asíncrono.

---

### F. Ingeniería de Inteligencia Artificial (Chip Huyen - "AI Engineering: Building Applications with Foundation Models")
* **Evaluación Sistemática y AI-as-a-Judge**: Separación entre agentes ejecutores y evaluadores independientes.
* **Seguridad y Guardrails en Agentes**: Contención de *Excessive Agency* y *Tool Call Abuse*; entornos acotados y herramientas de mínimo privilegio.
* **Privacidad y Telemetría**: Anonimización estricta de datos sensibles y firmas de telemetría sin fuga de datos privados.

---

## 🔬 2. Bibliografía Especializada del Dominio (Malware Analysis & Cyber Defense)

Complementando los pilares de arquitectura, el ecosistema rige su diseño de seguridad bajo las siguientes obras maestras del sector:

1. **Michael Sikorski & Andrew Honig — *Practical Malware Analysis***: Aislamiento de red, evasión de trampas de detección y análisis en entornos hostiles (*fail-secure*).
2. **Monnappa K A — *Learning Malware Analysis***: Extracción y disección de tráfico malicioso, análisis forense de eventos y telemetría de comportamiento.
3. **MITRE Corporation — *MITRE ATT&CK & MITRE ATLAS***: Taxonomías tácticas estándar para amenazas tradicionales y en sistemas de IA/agentes.
4. **OWASP Foundation — *OWASP Top 10 for LLM Applications***: Mitigación de inyecciones de prompt, fuga de credenciales y agencia excesiva.

---

## 🎯 3. Directivas de Aplicación para el Equipo

1. **Definición de Contratos Primero (Contract-First)**: Toda Story o Task debe comenzar validando los contratos de entrada/salida (JSON Schemas, interfaces de tipos) antes de codificar la lógica interna.
2. **Desacoplamiento Absoluto Frontend/Backend**: El Frontend interactúa exclusivamente contra la API RESTful y contratos documentados, sin asumir detalles internos de la base de datos ni modelos privados.
3. **Manejo de Errores Tipado y Semántico**: Toda falla de infraestructura o de negocio se traduce a un código de error de dominio con respuesta estructurada HTTP (evitando `500 Internal Server Error` sin contexto o colisiones silenciadas).
4. **Pensamiento Sistémico en cada Cambio**: Al introducir una nueva feature o refactor, analizar stocks, flujos y bucles de realimentación para prever efectos secundarios en performance, concurrencia o experiencia de usuario.
5. **No Dejar Ventanas Rotas**: Todo código tocado debe quedar en mejor estado del que se encontró, con linters en verde, pruebas sin omisiones y cero deuda técnica encubierta.
