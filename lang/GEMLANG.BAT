@ECHO OFF
REM GEMLANG xx   - switch GEM to language xx (DE, EN, ...): copies the resource files
REM of C:\GEMLANG\xx over the installed ones (C:\GEMBOOT\GEM.RSC, C:\GEMDESK\DESKTOP.RSC).
IF "%1"=="" GOTO usage
IF NOT EXIST C:\GEMLANG\%1\GEMBOOT\GEM.RSC GOTO usage
XCOPY /S /Y C:\GEMLANG\%1\*.* C:\ >NUL
ECHO GEM language: %1  (restart GEM)
GOTO end
:usage
ECHO usage: GEMLANG xx    languages in C:\GEMLANG:
DIR /B /AD C:\GEMLANG
:end
