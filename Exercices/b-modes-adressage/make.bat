@echo off
c:\masm32\bin\ml /c /Zd /coff ToUpperCase.asm
c:\masm32\bin\Link /SUBSYSTEM:CONSOLE ToUpperCase.obj
pause
