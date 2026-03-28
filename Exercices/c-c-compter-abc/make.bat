@echo off
c:\masm32\bin\ml /c /Zd /coff CompterABC.asm
c:\masm32\bin\Link /SUBSYSTEM:CONSOLE CompterABC.obj
pause
