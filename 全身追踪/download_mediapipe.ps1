# ================================================================
#  MediaPipe 模型文件本地下载脚本
#  从 npmmirror.com（阿里云国内镜像）下载，CDN 不可用时的替代方案
#  使用方法：右键 → 使用 PowerShell 运行
#           或在终端执行：powershell -ExecutionPolicy Bypass -File download_mediapipe.ps1
# ================================================================

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetDir = Join-Path $ScriptDir "mediapipe_local"

# 四个包
$packages = @(
    @{Name="camera_utils"; Version="0.3.1675466862"; MainFile="camera_utils.js"},
    @{Name="hands";        Version="0.4.1675469240"; MainFile="hands.js"},
    @{Name="face_mesh";    Version="0.4.1633559619"; MainFile="face_mesh.js"},
    @{Name="pose";         Version="0.5.1675469404"; MainFile="pose.js"}
)

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " MediaPipe 本地文件下载工具" -ForegroundColor Cyan
Write-Host " 源: registry.npmmirror.com (阿里云国内镜像)" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# 创建目标目录
if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}
Write-Host "📁 目标目录: $TargetDir" -ForegroundColor Green

foreach ($pkg in $packages) {
    $name = $pkg.Name
    $ver  = $pkg.Version
    $pkgDir = Join-Path $TargetDir "$name@$ver"

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Yellow
    Write-Host " 📦 @mediapipe/$name@$ver" -ForegroundColor Yellow
    Write-Host "============================================================" -ForegroundColor Yellow

    # 检查是否已下载
    $mainJs = Join-Path $pkgDir $pkg.MainFile
    if (Test-Path $mainJs) {
        Write-Host "   ✅ 已存在，跳过" -ForegroundColor Green
        continue
    }

    # 1. 下载 tgz 包
    $tgzUrl = "https://registry.npmmirror.com/@mediapipe/$name/-/$name-$ver.tgz"
    $tgzFile = Join-Path $TargetDir "$name-$ver.tgz"
    $extractDir = Join-Path $TargetDir "$name-$ver-tmp"

    Write-Host "   📥 下载: $tgzUrl" -ForegroundColor White
    try {
        # 使用多种下载方式
        $downloaded = $false

        # 方式1: Invoke-WebRequest
        try {
            Invoke-WebRequest -Uri $tgzUrl -OutFile $tgzFile -TimeoutSec 60 -ErrorAction Stop
            $downloaded = $true
        } catch {
            Write-Host "   ⚠️ Invoke-WebRequest 失败: $_" -ForegroundColor DarkYellow
        }

        # 方式2: curl (Windows 10+)
        if (-not $downloaded) {
            try {
                $tgzUrl2 = "https://registry.npmmirror.com/@mediapipe/$name/-/$name-$ver.tgz"
                & curl.exe -L -o $tgzFile $tgzUrl2 --connect-timeout 30 --max-time 120 2>$null
                if ($LASTEXITCODE -eq 0 -and (Test-Path $tgzFile) -and (Get-Item $tgzFile).Length -gt 1000) {
                    $downloaded = $true
                }
            } catch {
                Write-Host "   ⚠️ curl 也失败: $_" -ForegroundColor DarkYellow
            }
        }

        # 方式3: jsdelivr (备用)
        if (-not $downloaded) {
            try {
                $jsdUrl = "https://cdn.jsdelivr.net/npm/@mediapipe/$name@$ver/$($pkg.MainFile)"
                $mainJsDirect = Join-Path $TargetDir "$name-$ver-tmp"
                New-Item -ItemType Directory -Path $mainJsDirect -Force | Out-Null
                # 尝试直接下载主JS
                Invoke-WebRequest -Uri $jsdUrl -OutFile (Join-Path $mainJsDirect $pkg.MainFile) -TimeoutSec 60 -ErrorAction Stop
                # 只拿到了主文件，标记为部分下载
                $downloaded = $true
                $partial = $true
                Write-Host "   ⚠️ 仅下载了主JS文件（WASM可能缺失）" -ForegroundColor DarkYellow
            } catch {
                Write-Host "   ⚠️ jsdelivr 也失败: $_" -ForegroundColor DarkYellow
            }
        }

        if (-not $downloaded) {
            Write-Host "   ❌ 下载失败：所有源均不可达" -ForegroundColor Red
            Write-Host "   💡 请检查网络连接或使用 VPN/代理" -ForegroundColor Red
            continue
        }

        if ($partial) {
            # 部分下载，直接使用临时目录
            if (Test-Path $pkgDir) { Remove-Item $pkgDir -Recurse -Force }
            Rename-Item $mainJsDirect $pkgDir
            Write-Host "   ⚠️ 部分完成 — WASM文件可能需要从CDN加载" -ForegroundColor DarkYellow
            continue
        }

        Write-Host "   📦 解压中..." -ForegroundColor White

        # 2. 解压
        if (Test-Path $extractDir) { Remove-Item $extractDir -Recurse -Force }
        New-Item -ItemType Directory -Path $extractDir -Force | Out-Null

        # 使用 tar (Windows 10+ 自带)
        & tar.exe -xzf $tgzFile -C $extractDir 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "   ❌ 解压失败" -ForegroundColor Red
            continue
        }

        # 3. 移动文件（去掉 package/ 前缀）
        $packageInner = Join-Path $extractDir "package"
        if (Test-Path $packageInner) {
            if (Test-Path $pkgDir) { Remove-Item $pkgDir -Recurse -Force }
            Move-Item $packageInner $pkgDir -Force
        } else {
            if (Test-Path $pkgDir) { Remove-Item $pkgDir -Recurse -Force }
            Move-Item $extractDir $pkgDir -Force
        }

        # 4. 清理
        Remove-Item $tgzFile -Force -ErrorAction SilentlyContinue
        if (Test-Path $extractDir) { Remove-Item $extractDir -Recurse -Force -ErrorAction SilentlyContinue }

        # 5. 列出文件
        $files = Get-ChildItem $pkgDir -File | Select-Object -First 10
        Write-Host "   ✅ 完成！文件数: $($files.Count)" -ForegroundColor Green
        foreach ($f in $files) {
            $sizeKB = [math]::Round($f.Length / 1KB, 1)
            Write-Host "      📄 $($f.Name) ($sizeKB KB)" -ForegroundColor Gray
        }

    } catch {
        Write-Host "   ❌ 错误: $_" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " ✅ 下载完成！" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "如果所有文件都下载成功，现在可以打开 full-body-tracking.html 了" -ForegroundColor White
Write-Host "HTML 已配置为优先使用本地文件（mediapipe_local/ 目录）" -ForegroundColor White
Write-Host ""
Read-Host "按 Enter 退出"
