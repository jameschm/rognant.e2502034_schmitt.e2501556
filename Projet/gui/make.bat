@echo off
c:\masm32\bin\ml /c /Zd /coff DirListGUI.asm
c:\masm32\bin\Link /SUBSYSTEM:WINDOWS DirListGUI.obj
pause
