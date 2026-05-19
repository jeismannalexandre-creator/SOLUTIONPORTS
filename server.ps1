$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
[System.IO.Directory]::SetCurrentDirectory($root)

$usersFile = Join-Path $root "data\admin-users.json"
$settingsFile = Join-Path $root "data\admin-settings.json"
$historyFile = Join-Path $root "data\admin-history.json"
$sessions = @{}
$failedAttempts = @{}
$lockSeconds = 120
$defaultSharedPassword = "ouvinte26ADM"

function Get-Sha256([string]$value) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($value)
    $hash = [System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)
    return ([System.BitConverter]::ToString($hash)).Replace("-", "")
}

function Get-ContentType([string]$path) {
    switch ([System.IO.Path]::GetExtension($path).ToLowerInvariant()) {
        ".html" { "text/html; charset=utf-8" }
        ".css" { "text/css; charset=utf-8" }
        ".js" { "application/javascript; charset=utf-8" }
        ".json" { "application/json; charset=utf-8" }
        ".png" { "image/png" }
        ".jpg" { "image/jpeg" }
        ".jpeg" { "image/jpeg" }
        ".webp" { "image/webp" }
        ".svg" { "image/svg+xml" }
        ".mp4" { "video/mp4" }
        ".woff" { "font/woff" }
        ".woff2" { "font/woff2" }
        ".ttf" { "font/ttf" }
        ".eot" { "application/vnd.ms-fontobject" }
        ".ico" { "image/x-icon" }
        default { "application/octet-stream" }
    }
}

function Read-JsonFile([string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    $raw = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    return $raw | ConvertFrom-Json
}

function Write-JsonFile([string]$path, $payload) {
    $json = $payload | ConvertTo-Json -Depth 10
    Set-Content -LiteralPath $path -Value $json -Encoding UTF8
}

function Get-DefaultUsersData() {
    return @{
        sharedPasswordHash = Get-Sha256 $defaultSharedPassword
        users = @()
    }
}

function Normalize-UserRecord($user) {
    $username = ([string]$user.username).Trim()
    if ([string]::IsNullOrWhiteSpace($username)) { return $null }

    $name = ([string]$user.name).Trim()
    if ([string]::IsNullOrWhiteSpace($name)) { $name = $username }

    $role = ([string]$user.role).Trim()
    if ([string]::IsNullOrWhiteSpace($role)) { $role = "Administrativo" }

    return [pscustomobject]@{
        username = $username
        name = $name
        role = $role
    }
}

function Get-UsersData() {
    $raw = Read-JsonFile $usersFile
    if ($null -eq $raw) { return Get-DefaultUsersData }

    $data = Get-DefaultUsersData
    if ($null -ne $raw.sharedPasswordHash -and -not [string]::IsNullOrWhiteSpace([string]$raw.sharedPasswordHash)) {
        $data.sharedPasswordHash = ([string]$raw.sharedPasswordHash).ToUpperInvariant()
    } elseif ($null -ne $raw.users) {
        $legacyUser = $raw.users | Where-Object { $_.passwordHash } | Select-Object -First 1
        if ($null -ne $legacyUser) {
            $data.sharedPasswordHash = ([string]$legacyUser.passwordHash).ToUpperInvariant()
        }
    }

    $normalizedUsers = @()
    if ($null -ne $raw.users) {
        foreach ($user in @($raw.users)) {
            $normalized = Normalize-UserRecord $user
            if ($null -ne $normalized) {
                $normalizedUsers += $normalized
            }
        }
    }
    $data.users = $normalizedUsers
    return $data
}

function Save-UsersData($data) {
    $payload = @{
        sharedPasswordHash = ([string]$data.sharedPasswordHash).ToUpperInvariant()
        users = @($data.users | ForEach-Object {
            [pscustomobject]@{
                username = [string]$_.username
                name = [string]$_.name
                role = [string]$_.role
            }
        })
    }
    Write-JsonFile $usersFile $payload
}

function Get-SettingsData() {
    $data = Read-JsonFile $settingsFile
    if ($null -eq $data) {
        return @{
            primaryColor = "#122373"
            secondaryColor = "#ffc600"
            instagramVisible = $true
            footerBannerVisible = $true
            logoDataUrl = ""
            coverDataUrl = ""
            liveTitle = ""
            liveUrl = ""
        }
    }
    return $data
}

function Save-SettingsData($data) {
    Write-JsonFile $settingsFile $data
}

function Get-HistoryData() {
    $data = Read-JsonFile $historyFile
    if ($null -eq $data -or $null -eq $data.entries) {
        return @{ entries = @() }
    }
    return $data
}

function Save-HistoryData($data) {
    Write-JsonFile $historyFile $data
}

function Get-ActorLabel($user) {
    if ($null -eq $user) { return "Sistema" }
    return "$([string]$user.name) | $([string]$user.role) | $([string]$user.username)"
}

function Add-HistoryEntry($user, [string]$action, [string]$details) {
    $history = Get-HistoryData
    $entries = @($history.entries)
    $entries = ,([pscustomobject]@{
        actor = Get-ActorLabel $user
        actorName = if ($null -ne $user) { [string]$user.name } else { "Sistema" }
        actorRole = if ($null -ne $user) { [string]$user.role } else { "" }
        actorLogin = if ($null -ne $user) { [string]$user.username } else { "" }
        action = $action
        details = $details
        at = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    }) + $entries
    if ($entries.Count -gt 50) {
        $entries = $entries[0..49]
    }
    $history.entries = $entries
    Save-HistoryData $history
}

function New-UniqueNumericLogin($usersData) {
    do {
        $candidate = "{0:D6}" -f (Get-Random -Minimum 0 -Maximum 1000000)
        $exists = $usersData.users | Where-Object { $_.username -eq $candidate } | Select-Object -First 1
    } while ($null -ne $exists)
    return $candidate
}

function Get-ClientKey($context) {
    return $context.Request.RemoteEndPoint.Address.ToString()
}

function Get-SessionId($context) {
    $cookie = $context.Request.Cookies["RNFM_ADMIN_SESSION"]
    if ($null -eq $cookie) { return $null }
    return $cookie.Value
}

function Get-CurrentUser($context) {
    $sessionId = Get-SessionId $context
    if ($sessionId -and $sessions.ContainsKey($sessionId)) {
        return $sessions[$sessionId].user
    }
    return $null
}

function Test-Authenticated($context) {
    return $null -ne (Get-CurrentUser $context)
}

function Add-CorsHeaders($context) {
    $origin = $context.Request.Headers["Origin"]
    if ([string]::IsNullOrWhiteSpace($origin)) { return }
    if ($origin -eq "null" -or $origin -like "http://localhost:*" -or $origin -like "http://127.0.0.1:*") {
        $context.Response.Headers["Access-Control-Allow-Origin"] = $origin
        $context.Response.Headers["Access-Control-Allow-Credentials"] = "true"
        $context.Response.Headers["Access-Control-Allow-Headers"] = "Content-Type"
        $context.Response.Headers["Access-Control-Allow-Methods"] = "GET, POST, DELETE, OPTIONS"
    }
}

function Write-Json($context, [int]$statusCode, $payload) {
    Add-CorsHeaders $context
    $json = $payload | ConvertTo-Json -Compress -Depth 10
    $buffer = [System.Text.Encoding]::UTF8.GetBytes($json)
    $context.Response.StatusCode = $statusCode
    $context.Response.ContentType = "application/json; charset=utf-8"
    $context.Response.OutputStream.Write($buffer, 0, $buffer.Length)
    $context.Response.OutputStream.Close()
}

function Write-Text($context, [int]$statusCode, [string]$text) {
    Add-CorsHeaders $context
    $buffer = [System.Text.Encoding]::UTF8.GetBytes($text)
    $context.Response.StatusCode = $statusCode
    $context.Response.ContentType = "text/plain; charset=utf-8"
    $context.Response.OutputStream.Write($buffer, 0, $buffer.Length)
    $context.Response.OutputStream.Close()
}

function Redirect-To($context, [string]$location) {
    Add-CorsHeaders $context
    $context.Response.StatusCode = 302
    $context.Response.RedirectLocation = $location
    $context.Response.OutputStream.Close()
}

function Require-Authenticated($context) {
    if (Test-Authenticated $context) { return $true }
    Write-Json $context 401 @{ message = "Nao autenticado." }
    return $false
}

function Protect-Admin($context) {
    if (Test-Authenticated $context) { return $true }
    Redirect-To $context "/admin-login.html"
    return $false
}

function Serve-File($context, [string]$relativePath) {
    Add-CorsHeaders $context
    $clean = $relativePath.TrimStart("/").Replace("/", "\")
    $fullPath = Join-Path $root $clean
    $resolved = [System.IO.Path]::GetFullPath($fullPath)
    if (-not $resolved.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) {
        Write-Text $context 403 "Forbidden"
        return
    }
    if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
        Write-Text $context 404 "Not Found"
        return
    }
    $bytes = [System.IO.File]::ReadAllBytes($resolved)
    $context.Response.StatusCode = 200
    $context.Response.ContentType = Get-ContentType $resolved
    $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $context.Response.OutputStream.Close()
}

function Read-RequestJson($context) {
    $reader = New-Object System.IO.StreamReader($context.Request.InputStream, $context.Request.ContentEncoding)
    $body = $reader.ReadToEnd()
    $reader.Close()
    if ([string]::IsNullOrWhiteSpace($body)) { return @{} }
    return $body | ConvertFrom-Json
}

function Handle-Login($context) {
    try {
        $data = Read-RequestJson $context
    } catch {
        Write-Json $context 400 @{ message = "Requisicao invalida." }
        return
    }

    $clientKey = Get-ClientKey $context
    if ($failedAttempts.ContainsKey($clientKey)) {
        $info = $failedAttempts[$clientKey]
        if ($info.lockUntil -gt (Get-Date)) {
            $seconds = [math]::Ceiling(($info.lockUntil - (Get-Date)).TotalSeconds)
            Write-Json $context 423 @{ message = "Acesso temporariamente bloqueado. Tente novamente em ${seconds}s." }
            return
        }
    }

    $usersData = Get-UsersData
    $username = ([string]$data.username).Trim()
    $password = [string]$data.password
    $userRecord = $usersData.users | Where-Object { $_.username -eq $username } | Select-Object -First 1
    $userOk = $null -ne $userRecord
    $passOk = ((Get-Sha256 $password) -eq ([string]$usersData.sharedPasswordHash).ToUpperInvariant())

    if ($userOk -and $passOk) {
        $sessionId = [guid]::NewGuid().ToString("N")
        $sessionUser = [pscustomobject]@{
            username = [string]$userRecord.username
            name = [string]$userRecord.name
            role = [string]$userRecord.role
        }
        $sessions[$sessionId] = @{
            createdAt = Get-Date
            client = $clientKey
            user = $sessionUser
        }
        $cookie = New-Object System.Net.Cookie("RNFM_ADMIN_SESSION", $sessionId, "/")
        $cookie.HttpOnly = $true
        $context.Response.Cookies.Add($cookie)
        if ($failedAttempts.ContainsKey($clientKey)) { $failedAttempts.Remove($clientKey) }
        Add-HistoryEntry $sessionUser "login" "Entrou no painel administrativo."
        Write-Json $context 200 @{ ok = $true; user = $sessionUser }
        return
    }

    if (-not $failedAttempts.ContainsKey($clientKey)) {
        $failedAttempts[$clientKey] = @{ count = 0; lockUntil = Get-Date }
    }
    $failedAttempts[$clientKey].count++
    if ($failedAttempts[$clientKey].count -ge 3) {
        $failedAttempts[$clientKey].count = 0
        $failedAttempts[$clientKey].lockUntil = (Get-Date).AddSeconds($lockSeconds)
    }
    Write-Json $context 401 @{ message = "login ou senha incorreto" }
}

function Handle-Logout($context) {
    $user = Get-CurrentUser $context
    $sessionId = Get-SessionId $context
    if ($sessionId -and $sessions.ContainsKey($sessionId)) {
        $sessions.Remove($sessionId)
    }
    $expired = New-Object System.Net.Cookie("RNFM_ADMIN_SESSION", "", "/")
    $expired.Expires = (Get-Date).AddDays(-1)
    $expired.HttpOnly = $true
    $context.Response.Cookies.Add($expired)
    if ($null -ne $user) {
        Add-HistoryEntry $user "logout" "Saiu do painel administrativo."
    }
    Write-Json $context 200 @{ ok = $true }
}

function Handle-GetUsers($context) {
    $usersData = Get-UsersData
    $currentUser = Get-CurrentUser $context
    $list = @($usersData.users | ForEach-Object {
        @{
            username = $_.username
            name = $_.name
            role = $_.role
            isCurrent = ($null -ne $currentUser -and $currentUser.username -eq $_.username)
        }
    })
    Write-Json $context 200 @{
        currentUser = $currentUser
        users = $list
    }
}

function Handle-CreateUser($context) {
    try {
        $data = Read-RequestJson $context
    } catch {
        Write-Json $context 400 @{ message = "Requisicao invalida." }
        return
    }

    $name = ([string]$data.name).Trim()
    $role = ([string]$data.role).Trim()
    if ([string]::IsNullOrWhiteSpace($name) -or [string]::IsNullOrWhiteSpace($role)) {
        Write-Json $context 400 @{ message = "Preencha nome e funcao." }
        return
    }

    $usersData = Get-UsersData
    $requestedUsername = ([string]$data.username).Trim()
    if (-not [string]::IsNullOrWhiteSpace($requestedUsername)) {
        if ($requestedUsername -notmatch "^\d{6}$") {
            Write-Json $context 400 @{ message = "O login deve ter exatamente 6 numeros." }
            return
        }
        $exists = $usersData.users | Where-Object { $_.username -eq $requestedUsername } | Select-Object -First 1
        if ($null -ne $exists) {
            Write-Json $context 409 @{ message = "Este login ja existe." }
            return
        }
        $username = $requestedUsername
    } else {
        $username = New-UniqueNumericLogin $usersData
    }

    $newUser = [pscustomobject]@{
        username = $username
        name = $name
        role = $role
    }
    $usersData.users += $newUser
    Save-UsersData $usersData
    Add-HistoryEntry (Get-CurrentUser $context) "create_user" "Cadastrou $name ($role) com o login $username."
    Write-Json $context 201 @{
        ok = $true
        message = "Cadastro concluido com sucesso."
        user = $newUser
    }
}

function Handle-DeleteUser($context) {
    try {
        $data = Read-RequestJson $context
    } catch {
        Write-Json $context 400 @{ message = "Requisicao invalida." }
        return
    }

    $username = ([string]$data.username).Trim()
    if ([string]::IsNullOrWhiteSpace($username)) {
        Write-Json $context 400 @{ message = "Informe o login para remover." }
        return
    }

    $currentUser = Get-CurrentUser $context
    if ($null -ne $currentUser -and $currentUser.username -eq $username) {
        Write-Json $context 400 @{ message = "Voce nao pode remover o seu proprio cadastro." }
        return
    }

    $usersData = Get-UsersData
    $targetUser = $usersData.users | Where-Object { $_.username -eq $username } | Select-Object -First 1
    if ($null -eq $targetUser) {
        Write-Json $context 404 @{ message = "Cadastro nao encontrado." }
        return
    }

    $remaining = @($usersData.users | Where-Object { $_.username -ne $username })
    if ($remaining.Count -lt 1) {
        Write-Json $context 400 @{ message = "E necessario manter ao menos um administrador cadastrado." }
        return
    }

    $usersData.users = $remaining
    Save-UsersData $usersData
    Add-HistoryEntry $currentUser "delete_user" "Removeu o cadastro de $($targetUser.name) ($($targetUser.role)) com o login $($targetUser.username)."
    Write-Json $context 200 @{ ok = $true; message = "Cadastro removido com sucesso." }
}

function Handle-GetSettings($context) {
    Write-Json $context 200 (Get-SettingsData)
}

function Handle-SaveSettings($context) {
    try {
        $data = Read-RequestJson $context
    } catch {
        Write-Json $context 400 @{ message = "Requisicao invalida." }
        return
    }

    $current = Get-SettingsData
    foreach ($property in @("primaryColor", "secondaryColor", "logoDataUrl", "coverDataUrl", "liveTitle", "liveUrl")) {
        if ($null -ne $data.$property) { $current.$property = $data.$property }
    }
    foreach ($property in @("instagramVisible", "footerBannerVisible")) {
        if ($null -ne $data.$property) { $current.$property = [bool]$data.$property }
    }
    Save-SettingsData $current
    Add-HistoryEntry (Get-CurrentUser $context) "save_settings" "Salvou alteracoes do painel."
    Write-Json $context 200 @{ ok = $true; message = "Configuracoes salvas." }
}

function Handle-GetHistory($context) {
    Write-Json $context 200 (Get-HistoryData)
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8080/")
$listener.Start()

Write-Host ""
Write-Host "Servidor iniciado em http://localhost:8080/" -ForegroundColor Green
Write-Host "Painel administrativo: http://localhost:8080/admin-login.html" -ForegroundColor Cyan
Write-Host "Pressione Ctrl+C para encerrar." -ForegroundColor Yellow
Write-Host ""

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $path = $context.Request.Url.AbsolutePath
        $method = $context.Request.HttpMethod.ToUpperInvariant()

        if ($method -eq "OPTIONS") {
            Add-CorsHeaders $context
            $context.Response.StatusCode = 204
            $context.Response.OutputStream.Close()
            continue
        }

        switch ($path) {
            "/" {
                Serve-File $context "index.html"
                continue
            }
            "/admin-login.html" {
                Serve-File $context "admin-login.html"
                continue
            }
            "/admin" {
                if (Protect-Admin $context) { Serve-File $context "admin.html" }
                continue
            }
            "/admin.html" {
                if (Protect-Admin $context) { Serve-File $context "admin.html" }
                continue
            }
            "/api/login" {
                if ($method -ne "POST") { Write-Json $context 405 @{ message = "Metodo nao permitido." } }
                else { Handle-Login $context }
                continue
            }
            "/api/users" {
                if (-not (Require-Authenticated $context)) { continue }
                if ($method -eq "GET") { Handle-GetUsers $context }
                elseif ($method -eq "POST") { Handle-CreateUser $context }
                elseif ($method -eq "DELETE") { Handle-DeleteUser $context }
                else { Write-Json $context 405 @{ message = "Metodo nao permitido." } }
                continue
            }
            "/api/settings" {
                if ($method -eq "GET") { Handle-GetSettings $context }
                elseif ($method -eq "POST") {
                    if (-not (Require-Authenticated $context)) { continue }
                    Handle-SaveSettings $context
                }
                else { Write-Json $context 405 @{ message = "Metodo nao permitido." } }
                continue
            }
            "/api/history" {
                if (-not (Require-Authenticated $context)) { continue }
                if ($method -eq "GET") { Handle-GetHistory $context }
                else { Write-Json $context 405 @{ message = "Metodo nao permitido." } }
                continue
            }
            "/api/logout" {
                if ($method -ne "POST") { Write-Json $context 405 @{ message = "Metodo nao permitido." } }
                else { Handle-Logout $context }
                continue
            }
        }

        $relative = $path.TrimStart("/")
        if ([string]::IsNullOrWhiteSpace($relative)) {
            Serve-File $context "index.html"
        } elseif ($relative -ieq "admin.html") {
            if (Protect-Admin $context) { Serve-File $context "admin.html" }
        } else {
            Serve-File $context $relative
        }
    }
}
finally {
    $listener.Stop()
    $listener.Close()
}
