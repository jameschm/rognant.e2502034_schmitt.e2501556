@echo off
c:\masm32\bin\ml /c /Zd /coff DirList.asm
c:\masm32\bin\Link /SUBSYSTEM:CONSOLE DirList.obj
pause
