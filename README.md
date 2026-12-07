make.ps1: powershell-скрипт, компилирует test.S в init_memory.txt - файл, который читается тестбенчем.
Все файлы *.S вхордят в тестовое окружение. Для проверки теста просто переименовать нужный файл в test.S и скомпилировать с помощью make.ps1
Зависимости: riscv-none-elf-gcc https://xpack-dev-tools.github.io/riscv-none-elf-gcc-xpack/