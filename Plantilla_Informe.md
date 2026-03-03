# Informe de Laboratorio: Estructura de Computadores

**Nombre del Estudiante:** Simanca Castro Deisy Jimena, Carvajal Victoria Pilar.  
**Fecha:** 02/02/2026  
**Asignatura:** Estructura de Computadores
 
**Enlace del repositorio en GitHub:** https://github.com/JimenaSimanca/Lab1_estructura_computadores
 

---

## 1. Análisis del Código Base

### 1.1. Evidencia de Ejecución
Adjunte aquí las capturas de pantalla de la ejecución del `programa_base.asm` utilizando las siguientes herramientas de MARS:
*   **MIPS X-Ray** (Ventana con el Datapath animado).
*   **Instruction Counter** (Contador de instrucciones totales).
*   **Instruction Statistics** (Desglose por tipo de instrucción).
![alt text](Ejecucion_MIPS_X-ray.png)
![alt text](Instruction_Counter.PNG)
![alt text](Instruction_Statistics.PNG)


### 1.2. Identificación de Riesgos (Hazards)
Completa la siguiente tabla identificando las instrucciones que causan paradas en el pipeline:

| Instrucción Causante | Instrucción Afectada | Tipo de Riesgo (Load-Use, etc.) | Ciclos de Parada |
|----------------------|----------------------|---------------------------------|------------------|
| `lw $t6, 0($t5)`     | `mul $t7, $t6, $t0`  | Load-Use                        |        1         |
|                      |                      |                                 |                  |

### 1.2. Estadísticas y Análisis Teórico
Dado que MARS es un simulador funcional, el número de instrucciones ejecutadas será igual en ambas versiones. Sin embargo, en un procesador real, el tiempo de ejecución (ciclos) varía. Completa la siguiente tabla de análisis teórico:

| Métrica | Código Base | Código Optimizado |
|---------|-------------|-------------------|
| Instrucciones Totales (según MARS) |≈ 81 (solo loop) | ≈ 73 (solo loop)|
| Stalls (Paradas) por iteración |      1       |           0        |
| Total de Stalls (8 iteraciones) |     8        |         0          |
| **Ciclos Totales Estimados** (Inst + Stalls) |      81 + 8 = 89       |         73 + 0 = 73          |
| **CPI Estimado** (Ciclos / Inst) |      89 / 81 = 1.10       |         73 / 73 = 1.00          |

---

## 2. Optimización Propuesta

### 2.1. Evidencia de Ejecución (Código Optimizado)
Adjunte aquí las capturas de pantalla de la ejecución del `programa_optimizado.asm` utilizando las mismas herramientas que en el punto 1.1:
*   **MIPS X-Ray**.
*   **Instruction Counter**.
*   **Instruction Statistics**.

![alt text](Ejecucion_MIPS_X-ray_Optimizado.PNG)
![alt text](Instruction_Statistics_Optimizado.PNG)
![alt text](Instruction_Counter_optimizado.PNG)

### 2.2. Código Optimizado
Pega aquí el fragmento de tu bucle `loop` reordenado:

```asm
loop:
    beq  $t2, $zero, fin      # si n == 0 terminar

    lw   $t6, 0($s0)          # cargar X[i]

    addiu $s0, $s0, 4         # avanzar puntero X (relleno para evitar load-use)
    addiu $t2, $t2, -1        # n-- (otra instrucción independiente)

    mul  $t7, $t6, $t0        # A * X[i]
    addu $t8, $t7, $t1        # + B

    sw   $t8, 0($s1)          # guardar Y[i]
    addiu $s1, $s1, 4         # avanzar puntero Y

    j loop
```

### 2.2. Justificación Técnica de la Mejora
Explica qué instrucción moviste y por qué colocarla entre el `lw` y el `mul` elimina el riesgo de datos:
> El programa base presentaba un riesgo de datos tipo Load-Use entre las instrucciones:

lw  $t6, 0($t5)
mul $t7, $t6, $t0

Este riesgo ocurre porque el valor cargado por la instrucción lw sólo está disponible al final de la etapa MEM del pipeline. Sin embargo, la instrucción mul necesita ese valor en la etapa EX inmediatamente siguiente.

En un pipeline MIPS clásico de cinco etapas (IF, ID, EX, MEM, WB), esto provoca un stall de un ciclo, ya que el dato aún no está disponible cuando se requiere. Aunque existe forwarding, este no elimina completamente el Load-Use inmediato, por lo que se introduce una burbuja en el pipeline.

Para eliminar este riesgo, modificamos el código insertando instrucciones independientes entre lw y mul:

lw   $t6, 0($s0)

addiu $s0, $s0, 4
addiu $t2, $t2, -1

mul  $t7, $t6, $t0

Las instrucciones addiu $s0, $s0, 4 y addiu $t2, $t2, -1:

No dependen del valor cargado en $t6.

No modifican el registro $t6.

Son independientes de la operación de multiplicación.

Forman parte natural de la lógica del bucle (avance del puntero y decremento del contador).

Al colocarlas entre lw y mul, nos permite que el valor cargado complete la etapa MEM antes de ser utilizado en EX por la instrucción mul. De esta manera, el pipeline continúa ejecutando instrucciones útiles mientras el dato se estabiliza, eliminando el stall asociado al Load-Use.

Adicionalmente, la optimización sustituyó el cálculo repetitivo de direcciones (sll y addu) por el uso directo de punteros, reduciendo el número total de instrucciones por iteración y mejorando el rendimiento general del pipeline.
---

## 3. Comparativa de Resultados

| Métrica | Código Base | Código Optimizado | Mejora (%) |
|---------|-------------|-------------------|------------|
| Ciclos Totales |     93        |          85         |      8.6%      |
| Stalls (Paradas) |      8       |          0         |      100%      |
| CPI |       1.09      |        1.00           |     8.3%       |

---

## 4. Conclusiones
¿Qué impacto tiene la segmentación en el diseño de software de bajo nivel? ¿Es siempre posible eliminar todas las paradas?

La segmentación (pipeline) influye directamente en el rendimiento del software de bajo nivel, ya que el orden de las instrucciones afecta el número de ciclos de ejecución. En este laboratorio evidenciamos que un riesgo Load-Use puede generar paradas que incrementan el CPI. Mediante el reordenamiento de instrucciones e inserción de operaciones independientes, fue posible eliminar el stall sin modificar la funcionalidad del programa. Esto demuestra que comprender la arquitectura permite optimizar el desempeño acercando el CPI al ideal. Sin embargo, no siempre es posible eliminar todas las paradas, ya que algunas dependencias reales de datos y riesgos de control son inevitables.
