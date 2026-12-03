# 舔屏狗动态壁纸 · 一键设置脚本
# 作用：安装 Lively Wallpaper（免费开源），并把同目录的 lick.mp4 设为桌面动态壁纸。
$ErrorActionPreference = 'Stop'
$Host.UI.RawUI.WindowTitle = '舔屏狗动态壁纸 · 一键设置'

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$video = Join-Path $dir 'lick.mp4'
if (-not (Test-Path $video)) {
    Write-Host '没找到 lick.mp4，请把视频和本脚本放在同一个文件夹里再运行。' -ForegroundColor Red
    Read-Host '按回车退出'
    exit 1
}

function Find-LivelyCu {
    $candidates = @(
        "$env:LOCALAPPDATA\Programs\Lively Wallpaper\livelycu.exe",
        "$env:ProgramFiles\Lively Wallpaper\livelycu.exe",
        "${env:ProgramFiles(x86)}\Lively Wallpaper\livelycu.exe"
    )
    foreach ($p in $candidates) { if (Test-Path $p) { return $p } }
    $found = Get-ChildItem -Path "$env:LOCALAPPDATA", "$env:ProgramFiles" -Filter 'livelycu.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.FullName }
    return $null
}

Write-Host '== 舔屏狗动态壁纸 一键设置 ==' -ForegroundColor Cyan

$livelycu = Find-LivelyCu
if (-not $livelycu) {
    Write-Host '未检测到 Lively Wallpaper，开始安装（免费开源软件）...'
    $installed = $false
    # 方式一：winget
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        try {
            winget install -e --id rocksdanister.LivelyWallpaper --accept-source-agreements --accept-package-agreements
            $installed = $true
        } catch { Write-Host 'winget 安装未成功，改用 GitHub 安装包...' }
    }
    # 方式二：GitHub 官方 Release 安装包
    if (-not $installed) {
        $api = 'https://api.github.com/repos/rocksdanister/lively/releases/latest'
        $rel = Invoke-RestMethod -Uri $api -Headers @{ 'User-Agent' = 'licking-dog-setup' }
        $asset = $rel.assets | Where-Object { $_.name -match 'lively_setup.*\.exe$' } | Select-Object -First 1
        if (-not $asset) { throw '没找到 Lively 安装包，请手动到微软商店搜索 Lively Wallpaper 安装。' }
        $installer = Join-Path $env:TEMP $asset.name
        Write-Host "正在下载 $($asset.name) ..."
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $installer
        Write-Host '正在安装 Lively（弹出安装窗口后一路点下一步即可）...'
        Start-Process $installer -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES' -Wait
    }
    Start-Sleep -Seconds 3
    $livelycu = Find-LivelyCu
}

if ($livelycu) {
    Write-Host '正在把舔屏狗设为桌面壁纸...'
    & $livelycu setwp --file $video
    Write-Host '完成！回桌面看看，狗已经在舔屏了。' -ForegroundColor Green
} else {
    Write-Host 'Lively 已安装，但没找到它的命令行工具。' -ForegroundColor Yellow
    Write-Host '请手动打开 Lively Wallpaper，把 lick.mp4 拖进窗口，点「设为壁纸」即可。'
    Start-Process 'shell:AppsFolder\rocksdanister.LivelyWallpaper_97hta09mmv6hy!App' -ErrorAction SilentlyContinue
}
Read-Host '按回车退出'
