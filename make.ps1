riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -c test.S -o test.o
riscv-none-elf-ld -Ttext=0x0 -o test.elf test.o
riscv-none-elf-objcopy -O binary --only-section=.text test.elf init_memory.txt
$bytes = [IO.File]::ReadAllBytes("init_memory.txt")
$lines = @()
for ($i = 0; $i -lt $bytes.Length; $i += 4) {
    $w = [uint32]$bytes[$i] -bor ([uint32]$bytes[$i+1] -shl 8) `
       -bor ([uint32]$bytes[$i+2] -shl 16) -bor ([uint32]$bytes[$i+3] -shl 24)
    $lines += [Convert]::ToString($w, 2).PadLeft(32, '0')
}
[IO.File]::WriteAllLines("init_memory.txt", $lines)