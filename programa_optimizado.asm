
# ============================================================
# programa_optimizado.asm
# Laboratorio: Optimización de Pipeline (Load-Use Hazard)
# Descripción:
#   Implementa Y[i] = A * X[i] + B
#   Versión optimizada usando punteros para reducir hazards
# ============================================================

.data
vector_x: .word 1,2,3,4,5,6,7,8
vector_y: .space 32            # 8 palabras (8*4 bytes)
const_a:  .word 3
const_b:  .word 5
tamano:   .word 8

.text
.globl main

main:
    la   $s0, vector_x        # puntero a X[i]
    la   $s1, vector_y        # puntero a Y[i]
    lw   $t0, const_a         # A
    lw   $t1, const_b         # B
    lw   $t2, tamano          # n (cantidad de elementos)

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

fin:
    li $v0, 10
    syscall
