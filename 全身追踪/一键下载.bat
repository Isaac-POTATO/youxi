@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ============================================================
echo  MediaPipe 本地文件下载工具
echo  源: registry.npmmirror.com (阿里云国内镜像^)
echo ============================================================
echo.

echo 正在启动 PowerShell 下载脚本...
echo.

powershell -ExecutionPolicy Bypass -File "%~dp0download_mediapipe.ps1"

echo.
echo ============================================================
echo  下载完成！现在执行第2步：
echo    python -m http.server 8080
echo  然后浏览器打开 http://localhost:8080/full-body-tracking.html
echo ============================================================
echo.
pause
