@echo off
@REM  if "%~1"=="" (
@REM      echo Usage: build filename_without_extension
@REM      exit /b 1
@REM  )

cd build

..\bin\msdos ..\bin\tasm.exe /zi ..\src\main.asm
if errorlevel 1 exit \b %errorlevel%

..\bin\msdos ..\bin\tlink.exe /v main.obj
if errorlevel 1 exit /b %errorlevel%

..\bin\msdos ..\bin\tlink.exe /v main.obj
if errorlevel 1 exit /b %errorlevel%

echo --- Running main.exe ---

..\bin\msdos main.exe