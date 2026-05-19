# Inicia o Servidor Admin Solution Ports
# Executar como administrador é recomendado

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     Solution Ports - Servidor Admin                       ║" -ForegroundColor Cyan
Write-Host "║     Inicializando painel administrativo...                ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Verificar se Node.js está instalado
try {
    $nodeVersion = node --version 2>$null
    if ($nodeVersion) {
        Write-Host "✓ Node.js encontrado: $nodeVersion" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ Node.js não encontrado!" -ForegroundColor Red
    Write-Host "Por favor, instale Node.js em: https://nodejs.org/" -ForegroundColor Yellow
    Read-Host "Pressione ENTER para sair"
    exit 1
}

Write-Host ""

# Verificar se package.json existe
if (-Not (Test-Path "package.json")) {
    Write-Host "✗ package.json não encontrado neste diretório!" -ForegroundColor Red
    Write-Host "Certifique-se de estar no diretório correto." -ForegroundColor Yellow
    Read-Host "Pressione ENTER para sair"
    exit 1
}

# Verificar se node_modules existe
if (-Not (Test-Path "node_modules")) {
    Write-Host "⚠ Dependências não encontradas. Instalando..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Erro ao instalar dependências!" -ForegroundColor Red
        Read-Host "Pressione ENTER para sair"
        exit 1
    }
    Write-Host "✓ Dependências instaladas!" -ForegroundColor Green
}

Write-Host ""
Write-Host "🚀 Iniciando servidor..." -ForegroundColor Green
Write-Host ""

# Iniciar o servidor
node server-admin.js

# Se chegar aqui, o servidor foi encerrado
Write-Host ""
Write-Host "Servidor encerrado." -ForegroundColor Yellow
Read-Host "Pressione ENTER para sair"
