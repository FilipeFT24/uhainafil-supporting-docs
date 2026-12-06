@echo off
setlocal

set "DIR=/mnt/d/Documents/fortetenreiro/OneDrive - BRGM/Bureau/scripts"

echo Looking for .msh files in "%DIR%":
wsl find "%DIR%" -type f -name "*.msh"
wsl find "%DIR%" -type f -name "*.msh" -delete
pause

endlocal