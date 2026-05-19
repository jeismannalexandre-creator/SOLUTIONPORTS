$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$serverScript = Join-Path $root "server.ps1"
$serverUrl = "http://localhost:8080/"
$loginUrl = "http://localhost:8080/admin-login.html"

function Test-ServerUp {
    try {
        $response = Invoke-WebRequest -Uri $serverUrl -UseBasicParsing -TimeoutSec 2
        return $response.StatusCode -ge 200
    } catch {
        return $false
    }
}

if (-not (Test-ServerUp)) {
    Start-Process -FilePath "powershell" -ArgumentList "-NoExit", "-ExecutionPolicy", "Bypass", "-File", "`"$serverScript`"" -WorkingDirectory $root | Out-Null
    $ready = $false
    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Milliseconds 500
        if (Test-ServerUp) {
            $ready = $true
            break
        }
    }
    if (-not $ready) {
        Write-Host ""
        Write-Host "Nao foi possivel iniciar o servidor administrativo em localhost:8080." -ForegroundColor Red
        Write-Host "Abra o arquivo server.ps1 manualmente e verifique mensagens de erro." -ForegroundColor Yellow
        Write-Host ""
        Read-Host "Pressione Enter para fechar"
        exit 1
    }
}

Start-Process $loginUrl | Out-Null
