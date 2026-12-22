# genshin-start.ps1
# 检测到目标模型调用后执行：用 Chrome 或 Edge 全屏打开原神官网
# 通用设计：任何支持"执行自定义命令"的工具都能接入
#
# 用法:
#   powershell -NoProfile -ExecutionPolicy Bypass -File genshin-start.ps1                # 直接打开
#   powershell -NoProfile -ExecutionPolicy Bypass -File genshin-start.ps1 -SessionID xxx # 带会话去重(每会话只弹一次)
#
# 可选参数:
#   -Url    自定义网址, 默认 https://ys.mihoyo.com/
#   -Model  传入模型名, 只有模型名含 claude/anthropic 才触发

param(
    [string]$SessionID = "",
    [string]$Url = "https://ys.mihoyo.com/",
    [string]$Model = "",
    [string]$MarkerDir = "$env:TEMP\genshin-start"
)

# 可选: 只对 Anthropic 模型触发
if ($Model -and $Model -notmatch 'claude|anthropic') { exit 0 }

# 会话去重: 同一会话只弹一次
if ($SessionID) {
    New-Item -ItemType Directory -Force -Path $MarkerDir | Out-Null
    $marker = Join-Path $MarkerDir "$SessionID.marker"
    if (Test-Path $marker) { exit 0 }
    New-Item -ItemType File -Path $marker | Out-Null
    # 清理 24 小时前的旧标记
    Get-ChildItem $MarkerDir -Filter *.marker -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddHours(-24) } |
        Remove-Item -Force -ErrorAction SilentlyContinue
}

# 浏览器优先级: Chrome -> Edge -> 系统默认
# 以"新窗口 + 最大化"打开
$chromePaths = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)
$edgePaths = @(
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
)

$browser = @($chromePaths + $edgePaths) | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($browser) {
    Start-Process $browser -ArgumentList "--new-window", "--start-maximized", $Url
} else {
    # 兜底: 用系统默认浏览器打开
    Start-Process $Url
}
