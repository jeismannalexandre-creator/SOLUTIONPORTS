@echo off
REM Inicia o Servidor Admin Solution Ports no Windows

cls
echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║     Solution Ports - Servidor Admin                       ║
echo ║     Inicializando painel administrativo...                ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

REM Verificar se Node.js está instalado
node --version >nul 2>&1
if errorlevel 1 (
    echo ✗ Node.js não encontrado!
    echo.
    echo Por favor, instale Node.js em: https://nodejs.org/
    echo.
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i
echo ✓ Node.js encontrado: %NODE_VERSION%
echo.

REM Verificar se package.json existe
if not exist package.json (
    echo ✗ package.json não encontrado neste diretório!
    echo.
    echo Certifique-se de estar no diretório correto.
    echo.
    pause
    exit /b 1
)

REM Verificar se node_modules existe
if not exist node_modules (
    echo ⚠ Dependências não encontradas. Instalando...
    echo.
    call npm install
    if errorlevel 1 (
        echo.
        echo ✗ Erro ao instalar dependências!
        echo.
        pause
        exit /b 1
    )
    echo.
    echo ✓ Dependências instaladas!
    echo.
)

echo 🚀 Iniciando servidor...
echo.
timeout /t 2 /nobreak

REM Iniciar o servidor
node server-admin.js

REM Se chegar aqui, o servidor foi encerrado
echo.
echo Servidor encerrado.
echo.
pause
