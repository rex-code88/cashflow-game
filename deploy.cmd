@echo off
REM deploy.cmd - thin wrapper so you don't need to fight PowerShell ExecutionPolicy.
REM
REM Usage:
REM   deploy "what changed"
REM   deploy
REM
REM Forwards all args to deploy.ps1 sitting next to it.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy.ps1" %*
exit /b %ERRORLEVEL%
