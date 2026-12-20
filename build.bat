@echo off
setlocal
cd /d "%~dp0"
if not exist build mkdir build
cd build

..\bin\msdos ..\bin\tasm.exe /zi ..\src\main.asm
if errorlevel 1 exit /b 1

..\bin\msdos ..\bin\tlink.exe /v main.obj
if errorlevel 1 exit /b %errorlevel%

echo --- Running main.exe ---

..\bin\msdos main.exe