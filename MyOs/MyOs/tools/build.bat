@echo off
echo ==========================
echo Building AXOS...
echo ==========================

"C:\Users\andrii\AppData\Local\bin\NASM\nasm.exe" ..\boot\boot.asm -f bin -o ..\build\boot.bin

if errorlevel 1 (
    echo.
    echo BUILD FAILED boot.asm
    pause
    exit /b
)

"C:\Users\andrii\AppData\Local\bin\NASM\nasm.exe" ..\boot\stage2.asm -f bin -o ..\build\stage2.bin

if errorlevel 1 (
    echo.
    echo BUILD FAILED stage2.asm
    pause
    exit /b
)

echo.
echo Build successful
echo Creating disk image...

copy /b /y ..\build\boot.bin+..\build\stage2.bin ..\build\axos.img

echo Starting AXOS

"C:\Program Files\qemu\qemu-system-x86_64.exe" -drive format=raw,file=..\build\axos.img -display sdl

pause