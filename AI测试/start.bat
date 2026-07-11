@echo off
title Visual Test Center - Server

echo.
echo   ==========================================
echo     Visual Test Center - Starting Server
echo   ==========================================
echo.
echo     [1] Full Body Tracking
echo     [2] Virtual Character Replacement
echo.
echo     Starting server...
echo.

start "" http://localhost:8080/

node server.js

echo.
echo     Server stopped.
pause
