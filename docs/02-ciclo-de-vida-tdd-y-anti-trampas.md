# 02. Ciclo de Vida TDD y Protocolo Anti-Trampas

Este documento describe la máquina de estados del ciclo de desarrollo y los mecanismos de defensa para evitar pruebas falsas o ineficaces.

---

## 1. Máquina de Estados de una Tarea

```mermaid
stateDiagram-v2
    [*] --> EnCurso: PM emite orden en .vigia/ordenes.md
    EnCurso --> FaseRoja: Escuadrón QA escribe suite de pruebas
    FaseRoja --> AuditoriaRoja: QA reporta tests listos
    AuditoriaRoja --> FaseRoja: Rechazado (Tests triviales / sin aserciones)
    AuditoriaRoja --> FaseVerde: Aprobado (Rojo legítimo) -> Pasa al Dev
    FaseVerde --> AuditoriaVerde: Dev reporta suite 100% verde
    AuditoriaVerde --> CorreccionDev: Cobertura < 90% o viola Clean Architecture
    CorreccionDev --> FaseVerde: Dev corrige (intento 2/3 o 3/3)
    AuditoriaVerde --> PipelineMR: Aprobada -> Dev hace Commit + Push + MR
    PipelineMR --> CorreccionDev: Pipeline GitLab Rojo
    PipelineMR --> EsperandoMerge: Pipeline GitLab Verde
    EsperandoMerge --> PipelineDev: Tech Lead mergea en GitLab
    PipelineDev --> CorreccionDev: Pipeline dev rojo (Regresión)
    PipelineDev --> [*]: Pipeline dev verde -> PM avanza a la siguiente tarea
```

---

## 2. Pirámide de Validación de 4 Capas

```mermaid
flowchart TD
    subgraph Piramide ["Pirámide de Validación Exhaustiva"]
        C1["Capa 1: Casos Core<br/><i>Camino feliz y reglas centrales de negocio</i>"]
        C2["Capa 2: Primer Nivel (Contratos)<br/><i>Validación de tipos, esquemas, interfaces y precondiciones</i>"]
        C3["Capa 3: Casos Borde & Fail-Secure<br/><i>Manejo de nulos, timeouts, límites y rechazo por defecto</i>"]
        C4["Capa 4: Mutation Testing (OSS Local)<br/><i>Resiliencia ante mutaciones con Stryker / Mutmut</i>"]
    end
```

1. **Casos Core:** Verifican el valor comercial principal que entrega la funcionalidad.
2. **Primer Nivel (Contratos):** Aseguran que la firma, tipos de datos, serializadores y precondiciones de entrada se cumplan al pie de la letra.
3. **Casos Borde & Fail-Secure:** Garantizan que cualquier entrada inesperada, caída de servicio o estado no contemplado resulte en una excepción o rechazo controlado (*Fail-Secure*), nunca en un paso silencioso o crash.
4. **Mutation Testing:** Mide si la suite realmente detecta alteraciones intencionales de lógica en el código (eliminación de líneas, inversión de condicionales).

---

## 3. Protocolo Anti-Tests Truchos (*Anti-Bullshit Testing*)

Para evitar que los agentes generen tests vacíos que digan "aprobado":

### A. Verificación del Rojo Legítimo (Red Verification)
* El QA escribe las pruebas y las ejecuta.
* El PM audita que la suite **falle** por aserciones no cumplidas (semántica), **no** por errores de compilación triviales o imports inexistentes.

### B. Inspección AST y Linters de Aserciones
* Cada test debe contar con aserciones duras (`Assert.Equal`, `Should().Be()`, etc.).
* **Regla estricta:** Quedan terminantemente prohibidos:
  - `Assert.True(true)` o aserciones triviales.
  - Bloques `try/catch` vacíos que devuelvan "aprobado" al capturar una excepción.
  - Mocks que simulen el 100% de la lógica interna sin ejercitar código real.

### C. Cobertura de Ramas (Branch Coverage $\ge$ 90%)
* No alcanza con cubrir líneas ejecutadas. Se audita la cobertura de bifurcaciones (`if`, `switch`, ternarios, operadores de coalescencia) para asegurar que todos los caminos de fallo estén probados.
