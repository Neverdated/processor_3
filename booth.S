# Инициализация
addi x10, x0, 7      # M = 7
addi x11, x0, 20     # Q = 20
addi x8, x0, 0       # A = 0
addi x9, x11, 0      # сохраняем Q
addi x18, x10, 0     # сохраняем M
addi x5, x0, 32      # счетчик = 32
addi x6, x0, 0       # Q_1 = 0

loop:
    andi x7, x9, 1       # t1 = Q & 1
    xor x28, x7, x6      # t3 = Q0 ^ Q_1
    beq x28, x0, shift   # if Q0 == Q_1, пропускаем
    beq x7, x0, add_m    # if Q0 == 0, Q_1 == 1
    sub x8, x18, x8      # A = A - M
    j shift
add_m:
    add x8, x18, x8      # A = A + M
shift:
    andi x6, x9, 1       # Q_1 = Q & 1
    andi x7, x8, 1       # сохраняем младший бит A
    srli x9, x9, 1       # Q >>= 1
    slli x7, x7, 31      # (A & 1) << 31
    or x9, x9, x7        # Q = Q | (A0 << 31)
    srai x8, x8, 1       # A >>= 1
    addi x5, x5, -1      # счетчик--
    bne x5, x0, loop     # if счетчик != 0, continue

    # Результат: A = 0, Q = 140
    # x8 (A) = 0, x9 (Q) = 140