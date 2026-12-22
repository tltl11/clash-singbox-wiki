<#
.SYNOPSIS
    DailiWiki 代理百科 · Windows 虚拟网卡 (TUN)、Fake-IP DNS 防泄漏与系统代理状态诊断脚本

.DESCRIPTION
    官方文档: https://dailiwiki.com/docs/fix-timeout-disconnect/
    用于排查 Clash Verge Rev / Mihomo Party / Sing-box / v2rayN 在 Windows 10/11 环境下常见的：
    1. Windows 系统代理注册表残留 (ProxyEnable / ProxyServer 冲突)
    2. TUN 虚拟网卡 (Mihomo / Sing-box / Wintun) 接口挂载与 MTU 状态
    3. Fake-IP (198.18.0.0/15) 域名劫持生效检测与 DNS 污染泄漏诊断
    4. 海外常见开发与 AI 端点 (GitHub / Cloudflare / OpenAI / Anthropic) HTTPS 连通验证

.PARAMETER LocalMixedPort
    指定待测试的本地 HTTP/Mixed 监听端口 (如 7890, 7897, 2080, 10808)。留空则仅检测系统直连/TUN 路由。

.EXAMPLE
    .\tools\Test-ProxyDnsLeak.ps1
    .\tools\Test-ProxyDnsLeak.ps1 -LocalMixedPort 7890
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [int]$LocalMixedPort = 0,

    [Parameter(Mandatory = $false)]
    [ValidateRange(2, 15)]
    [int]$RequestTimeoutSec = 6
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkCyan
Write-Host " DailiWiki 代理百科 · Windows TUN / Fake-IP / DNS 防泄漏诊断工具" -ForegroundColor Cyan
Write-Host " 故障排查文档中心: https://dailiwiki.com/docs/fix-timeout-disconnect/" -ForegroundColor Gray
Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkCyan

# Step 1: 检查 Windows 注册表系统代理状态
Write-Host "`n[Step 1/4] 检查当前用户 WinINET 系统代理注册表项..." -ForegroundColor White
$inetKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings"
$inetProps = Get-ItemProperty -Path $inetKey -ErrorAction SilentlyContinue
if ($inetProps) {
    $enabled = [bool]$inetProps.ProxyEnable
    $server = if ($inetProps.ProxyServer) { $inetProps.ProxyServer } else { "(未设置)" }
    Write-Host ("  ProxyEnable : {0} | ProxyServer : {1}" -f $enabled, $server) -ForegroundColor Green
    if ($LocalMixedPort -eq 0 -and $enabled -and $server -match ":(\d+)$") {
        $LocalMixedPort = [int]$matches[1]
        Write-Host ("  -> 自动采纳当前系统代理端口: 127.0.0.1:{0}" -f $LocalMixedPort) -ForegroundColor DarkGreen
    }
}

# Step 2: 检查 TUN 虚拟网卡挂载状态
Write-Host "`n[Step 2/4] 扫描活动网络适配器中的 TUN / Wintun 虚拟接口..." -ForegroundColor White
$adapters = Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object {
    $_.Status -eq "Up" -and ($_.InterfaceDescription -match "Wintun|Mihomo|Meta|Sing|Clash|TAP" -or $_.Name -match "Mihomo|Meta|tun|sing")
}
if ($adapters) {
    foreach ($nic in $adapters) {
        Write-Host ("  [已激活 TUN] 名称: {0} | 驱动描述: {1}" -f $nic.Name, $nic.InterfaceDescription) -ForegroundColor Green
    }
} else {
    Write-Host "  [提示] 未发现处于 Up 状态的 TUN 虚拟网卡 (当前可能仅使用系统代理模式)。" -ForegroundColor Yellow
}

# Step 3: 检测 Fake-IP (198.18.0.0/15) 与 DNS 抢答污染特征
Write-Host "`n[Step 3/4] 检测海外域名本地 DNS 解析行为 (Fake-IP vs 真实/污染 IP)..." -ForegroundColor White
$dnsSamples = @("api.github.com", "chatgpt.com", "claude.ai")
foreach ($domain in $dnsSamples) {
    try {
        $addrs = [System.Net.Dns]::GetHostAddresses($domain) | Where-Object { $_.AddressFamily -eq "InterNetwork" }
        $ipList = ($addrs | ForEach-Object { $_.IPAddressToString }) -join ", "
        $modeTag = if ($ipList -match "^198\.1[89]\.") {
            "Fake-IP 虚拟接管正常 (零 DNS 泄漏)"
        } elseif ($ipList -match "^(0\.0\.0\.0|127\.0\.0\.1)") {
            "异常回环地址 (疑似 hosts 劫持或 DNS 污染)"
        } else {
            "返回公网 IP (若未开 TUN 请确保客户端启用远程 DoH)"
        }
        Write-Host ("  {0,-18} -> {1,-18} [{2}]" -f $domain, $ipList, $modeTag)
    } catch {
        Write-Host ("  {0,-18} -> 解析失败: {1}" -f $domain, $_.Exception.Message) -ForegroundColor Red
    }
}

# Step 4: 验证 HTTPS 连通与出口网络
Write-Host "`n[Step 4/4] 验证关键开发者与 AI 服务 HTTPS 握手..." -ForegroundColor White
$proxyArg = if ($LocalMixedPort -gt 0) { "http://127.0.0.1:$LocalMixedPort" } else { "" }
$endpoints = @(
    @{ Label = "Cloudflare 204 连通"; Uri = "https://cp.cloudflare.com/generate_204" },
    @{ Label = "GitHub API 状态";     Uri = "https://api.github.com/rate_limit" },
    @{ Label = "OpenAI Trace";        Uri = "https://chatgpt.com/cdn-cgi/trace" },
    @{ Label = "Anthropic Trace";     Uri = "https://claude.ai/cdn-cgi/trace" }
)

$rows = @()
foreach ($ep in $endpoints) {
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $params = @{
            Uri             = $ep.Uri
            Method          = "GET"
            TimeoutSec      = $RequestTimeoutSec
            UseBasicParsing = $true
            Headers         = @{ "User-Agent" = "DailiWiki-Diagnostic/1.0" }
        }
        if ($proxyArg) { $params["Proxy"] = $proxyArg }
        $res = Invoke-WebRequest @params
        $timer.Stop()
        $rows += [PSCustomObject]@{
            检测项   = $ep.Label
            HTTP状态 = [int]$res.StatusCode
            耗时毫秒 = "$([Math]::Round($timer.Elapsed.TotalMilliseconds, 0)) ms"
            诊断结论 = "连通正常"
        }
    } catch {
        $timer.Stop()
        $codeStr = if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
            "HTTP $([int]$_.Exception.Response.StatusCode)"
        } else {
            "Timeout"
        }
        $rows += [PSCustomObject]@{
            检测项   = $ep.Label
            HTTP状态 = $codeStr
            耗时毫秒 = "$([Math]::Round($timer.Elapsed.TotalMilliseconds, 0)) ms"
            诊断结论 = "需要排查订阅或切换协议"
        }
    }
}

$rows | Format-Table -AutoSize

Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "排障参考手册:" -ForegroundColor Cyan
Write-Host "  - 节点全部显示 Timeout 排查步骤: https://dailiwiki.com/docs/fix-timeout-disconnect/"
Write-Host "  - Claude / ChatGPT / Cursor 终端 TUN 代理配置: https://dailiwiki.com/docs/ai-developer-proxy/"
Write-Host "  - 经客户端兼容性验证的 AnyTLS / IEPL 订阅源参考: https://dailiwiki.com/docs/verified-providers/"
Write-Host "    (多设备/不限时: https://dailiwiki.com/out/jdy | 桌面低延迟专线: https://dailiwiki.com/out/fly | 原生AI解锁: https://dailiwiki.com/out/hyy)"
