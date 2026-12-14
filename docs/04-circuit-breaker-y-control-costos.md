# 04. Circuit Breaker y Control de Costos (Tokens & Cómputo)

Este documento detalla las estrategias de ingeniería para garantizar \$0 en cómputo cloud y minimizar drásticamente el gasto en tokens de IA.

---

## 1. El Circuit Breaker (Anti-Loop Infinito)

Un loop descontrolado de un agente iterando a ciegas puede quemar presupuesto en minutos. El Circuit Breaker corta de raíz cualquier desperdicio.

```mermaid
flowchart TD
    START["Orden emitida al Agente"] --> RUN["Ejecuta intento"]
    RUN --> CHECK{"¿Suite verde y Cobertura >= 90%?"}
    
    CHECK -- SÍ --> PASS["✅ Continúa a Auditoría / Push"]
    CHECK -- NO --> COUNT{"¿Intento < 3?"}
    
    COUNT -- SÍ (1 o 2) --> RETRY["Incrementa contador (intento N/3)<br/>Reintenta con corrección específica"]
    RETRY --> RUN
    
    COUNT -- NO (Strike 3) --> TRIP["⛔ CIRCUIT BREAKER ACTIVADO<br/><b>Estado: BLOQUEADA</b><br/>Consumo de tokens = 0"]
    TRIP --> ALERT["🚨 Alerta en Chat al Tech Lead<br/>Detalle del error + Opciones"]
```

### Reglas de Disparo:
1. **Regla de los 3 Strikes:** Cada tarea incluye un contador explícito `intento: N/3`. Si al tercer intento la suite sigue fallando o la cobertura no alcanza el 90%, el agente aborta automáticamente.
2. **Detección de Oscilación (Efecto Sábana Corta):** Si el agente soluciona un test A pero rompe el test B, y al siguiente intento soluciona B pero rompe A, el sistema aborta de inmediato en el intento 2 sin esperar al tercero.
3. **Acción:** Pasa el estado a `BLOQUEADA` en `.vigia/estado.md`, detiene cualquier llamada a la API del modelo y notifica al Tech Lead.

---

## 2. Reducción de Tokens: Graphify + Engram

| Estrategia Naive (Sin optimizar) | Optimización con Graphify + Engram | Ahorro |
| :--- | :--- | :--- |
| El agente lee 30+ archivos para entender dependencias y arquitectura (~40.000 tokens por consulta). | **Graphify:** Consulta dirigida al grafo de conocimiento local con presupuesto acotado (`graphify query "<q>" --budget 1500`). | **~90% menos tokens de lectura** |
| El chat acumula historial de cientos de mensajes, diffs y logs gigantescos. | **Engram:** Memoria persistente en SQLite local (`mem_save`, `mem_context`). El contexto se mantiene limpio y compacto turno a turno. | **~85% menos tokens de contexto** |
| *Polling* ciego cada 15 min preguntando si cambió el repo. | **Event-Driven:** Sensor de Windows (`vigia-watch.ps1`) en background. Reposo absoluto mientras se programa. | **100% de ahorro en tiempo de espera** |

---

## 3. Cero Gasto en Cómputo Cloud (\$0 Cloud CI)

* **GitLab Self-Hosted Runners:** Las pruebas, linters y escaneos de seguridad se ejecutan en máquinas locales o infraestructura propia registrada como runner de GitLab.
* **Herramientas 100% Open Source / Locales:**
  - **Trivy:** Escaneo de dependencias y vulnerabilidades (Aqua Security OSS).
  - **Semgrep OSS:** Reglas de seguridad comunitarias.
  - **Gitleaks:** Detección de claves y secretos en local.
  - **SonarQube Community:** Servidor local Docker.
  - **Stryker / Mutmut:** Mutation testing en la CPU local.
