#!/usr/bin/env node

/**
 * Setup Initial do Painel Admin Solution Ports
 * Valida ambiente e prepara o sistema
 */

const fs = require('fs');
const path = require('path');

console.log('\n╔════════════════════════════════════════════════════════════╗');
console.log('║   Solution Ports Admin - Verificação de Instalação        ║');
console.log('╚════════════════════════════════════════════════════════════╝\n');

const checks = [];

// Verificar Node.js
try {
  const nodeVersion = process.version;
  const major = parseInt(nodeVersion.split('.')[0].slice(1));
  if (major >= 14) {
    console.log(`✓ Node.js: ${nodeVersion}`);
    checks.push(true);
  } else {
    console.log(`✗ Node.js versão ${nodeVersion} encontrada. Mínimo: v14`);
    checks.push(false);
  }
} catch (e) {
  console.log('✗ Erro ao verificar Node.js');
  checks.push(false);
}

// Verificar package.json
if (fs.existsSync(path.join(__dirname, 'package.json'))) {
  console.log('✓ package.json encontrado');
  checks.push(true);
} else {
  console.log('✗ package.json não encontrado');
  checks.push(false);
}

// Verificar arquivos essenciais
const essentialFiles = [
  'admin-dashboard.html',
  'server-admin.js',
  'css/admin-dashboard.css',
  'js/admin-security.js',
  'js/admin-api.js',
  'js/admin-dashboard.js'
];

let filesOk = true;
essentialFiles.forEach(file => {
  if (fs.existsSync(path.join(__dirname, file))) {
    console.log(`✓ ${file}`);
  } else {
    console.log(`✗ ${file} - NÃO ENCONTRADO`);
    filesOk = false;
  }
});
checks.push(filesOk);

// Verificar diretório data
const dataDir = path.join(__dirname, 'data');
if (!fs.existsSync(dataDir)) {
  try {
    fs.mkdirSync(dataDir, { recursive: true });
    console.log('✓ Diretório data/ criado');
    checks.push(true);
  } catch (e) {
    console.log('✗ Erro ao criar diretório data/');
    checks.push(false);
  }
} else {
  console.log('✓ Diretório data/ existe');
  checks.push(true);
}

// Verificar .env
if (fs.existsSync(path.join(__dirname, '.env'))) {
  console.log('✓ Arquivo .env encontrado');
  checks.push(true);
} else {
  console.log('⚠ Arquivo .env não encontrado (usando valores padrão)');
  checks.push(true);
}

// Resultado
console.log('');
const allOk = checks.every(c => c);
if (allOk) {
  console.log('✓ Ambiente pronto! Execute: npm start\n');
  process.exit(0);
} else {
  console.log('✗ Alguns problemas foram detectados. Resolva e tente novamente.\n');
  process.exit(1);
}
