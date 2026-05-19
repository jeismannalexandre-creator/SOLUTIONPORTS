# 🔧 INSTALAÇÃO - Painel Administrativo Solution Ports

## Requisitos

- **Node.js**: v14 ou superior
- **npm**: v6 ou superior
- **Espaço em disco**: 500MB
- **Navegador moderno**: Chrome, Firefox, Safari, Edge

## ✅ Verificar Pré-requisitos

### Verificar Node.js

```bash
node --version
npm --version
```

Se não aparecer versão, [instale Node.js](https://nodejs.org/)

### Verificar Git (opcional)

```bash
git --version
```

---

## 📥 Instalação Passo a Passo

### 1️⃣ Acessar o Diretório

```bash
cd "SOLUTION PORTS SITE"
```

### 2️⃣ Instalar Dependências

```bash
npm install
```

Aguarde alguns minutos. Você verá:

```
added X packages, and audited X packages in Xs
```

### 3️⃣ Validar Instalação

```bash
node setup.js
```

Você deve ver:

```
✓ Node.js: v14.x.x
✓ package.json encontrado
✓ admin-dashboard.html
✓ server-admin.js
✓ Diretório data/ criado
✓ Arquivo .env encontrado
✓ Ambiente pronto! Execute: npm start
```

### 4️⃣ Iniciar Servidor

```bash
npm start
```

Você verá:

```
╔════════════════════════════════════════════╗
║  Solution Ports Admin Server               ║
║  Servidor iniciado com sucesso!            ║
╚════════════════════════════════════════════╝

🚀 Servidor rodando em: http://localhost:3000
📱 Painel Admin em: http://localhost:3000/admin
📊 API de Saúde: http://localhost:3000/api/health
```

---

## 🌐 Acessar o Painel

1. Abra seu navegador
2. Digite: `http://localhost:3000/admin`
3. Login: `LOGIN43adm`
4. Senha: `operação45AJf3`

---

## 📱 Configurar SMS (Opcional)

### Passo 1: Criar Conta Twilio

1. Acesse [twilio.com](https://www.twilio.com)
2. Clique em "Sign Up"
3. Preencha informações pessoais
4. Confirme email

### Passo 2: Obter Credenciais

1. Após login, vá para Console
2. Copie o **Account SID**
3. Copie o **Auth Token**
4. Na seção Phones, copie seu **Número Twilio** (+55...)

### Passo 3: Configurar .env

1. Abra arquivo `.env.example`
2. Copie para novo arquivo `.env`
3. Preencha:

```env
TWILIO_ACCOUNT_SID=seu_sid_aqui
TWILIO_AUTH_TOKEN=seu_token_aqui
TWILIO_FROM_NUMBER=+5592981785322
```

### Passo 4: Reiniciar Servidor

```bash
# Parar servidor (Ctrl+C)
# Depois:
npm start
```

---

## 🖥️ Iniciar Servidor (Métodos)

### Método 1: Terminal/PowerShell

```bash
npm start
```

### Método 2: Arquivo Batch (Windows)

```bash
start-admin-server.bat
```

Duplo-clique no arquivo

### Método 3: PowerShell (Windows)

```bash
.\start-admin-server.ps1
```

---

## 🔄 Parar Servidor

```bash
Ctrl + C
```

Você verá:

```
Servidor encerrado.
```

---

## 🧪 Testar Instalação

### Teste 1: Página Inicial

- URL: `http://localhost:3000`
- Esperado: Site Solution Ports carrega

### Teste 2: Painel Admin

- URL: `http://localhost:3000/admin`
- Esperado: Página de login

### Teste 3: Login

- Usuário: `LOGIN43adm`
- Senha: `operação45AJf3`
- Esperado: Dashboard carrega

### Teste 4: API

- URL: `http://localhost:3000/api/health`
- Esperado: JSON com status online

### Teste 5: Editar Conteúdo

- Ir para: Conteúdo > Hero Section
- Editar título
- Salvar
- Esperado: Notificação de sucesso

---

## 🐛 Solução de Problemas

### Erro: "Port 3000 already in use"

```bash
# Use outra porta
PORT=8000 npm start
```

### Erro: "npm not found"

- Node.js não foi instalado
- [Instale Node.js](https://nodejs.org/)
- Reinicie o terminal

### Erro: "Cannot find module"

```bash
# Reinstale dependências
rm -rf node_modules package-lock.json
npm install
```

### Erro: "Permission denied"

```bash
# No Windows, rode como Administrador
# No Mac/Linux:
sudo npm start
```

### Servidor não responde

- Aguarde 3-5 segundos
- Recarregue a página
- Verifique console (F12) para erros

---

## 📂 Estrutura de Pastas Criada

```
SOLUTION PORTS SITE/
├── admin-dashboard.html      ← Painel
├── server-admin.js           ← Servidor
├── package.json              ← Dependências
├── .env                      ← Configuração
├── setup.js                  ← Validação
├── start-admin-server.bat    ← Script Windows
├── start-admin-server.ps1    ← Script PowerShell
├── data/                     ← Dados salvos
│   ├── admin-settings.json
│   ├── admin-users.json
│   └── admin-history.json
├── node_modules/             ← Dependências instaladas
├── css/
│   └── admin-dashboard.css
├── js/
│   ├── admin-security.js
│   ├── admin-api.js
│   └── admin-dashboard.js
└── ...outros arquivos
```

---

## 🔐 Configurações de Segurança

### Mudar Credenciais

Edite `js/admin-security.js`:

```javascript
const ADMIN_CONFIG = {
  username: 'seu_novo_login',
  password: 'sua_nova_senha',
  // ...
};
```

### Mudar Número SMS

Edite `js/admin-security.js`:

```javascript
securityPhoneNumbers: ['seu_numero_aqui'],
```

### Timeout de Sessão

Edite `js/admin-security.js`:

```javascript
sessionTimeout: 30 * 60 * 1000, // Tempo em ms
```

---

## 🌐 Acessar de Outro Computador

### Na Rede Local

1. Descubra o IP do servidor:

```bash
# Windows
ipconfig

# Mac/Linux
ifconfig
```

2. No outro computador, acesse:

```
http://192.168.1.100:3000
```

(Substitua IP pelo seu)

### Da Internet

Para acessar de fora, precisa:

1. Domínio (ex: admin.seusite.com)
2. HTTPS (SSL/TLS)
3. Port forwarding
4. Firewall configurado
5. Reverse proxy (nginx, Apache)

Veja seção "Deploy em Produção" em `README-ADMIN.md`

---

## 🚀 Próximos Passos

### Imediatamente Após Instalar

1. [ ] Acessar painel
2. [ ] Testar login
3. [ ] Explorar Dashboard
4. [ ] Fazer primeiro backup

### Nos Próximos Dias

1. [ ] Configurar SMS (se quiser)
2. [ ] Alterar credenciais padrão
3. [ ] Customizar cores
4. [ ] Adicionar feedback de clientes
5. [ ] Fazer backup regular

### Para Produção

1. [ ] Usar HTTPS
2. [ ] Configurar firewall
3. [ ] Implementar 2FA
4. [ ] Monitorar logs
5. [ ] Fazer backups automáticos
6. [ ] Testar recovery
7. [ ] Documentar processos

---

## 📞 Suporte

### Se algo não funcionar

1. Veja a seção "Solução de Problemas" acima
2. Leia `GUIA-RAPIDO.md`
3. Consulte `README-ADMIN.md`
4. Verifique console do navegador (F12)
5. Verifique logs do servidor (terminal)

### Informações Úteis

- **Documentação**: `README-ADMIN.md`
- **Guia Rápido**: `GUIA-RAPIDO.md`
- **Changelog**: `CHANGELOG.md`
- **Layout Visual**: `LAYOUT-VISUAL.md`

---

## ✅ Checklist Final

Após instalar, verifique:

- [ ] Node.js v14+ instalado
- [ ] Dependências instaladas (`npm install`)
- [ ] Servidor inicia (`npm start`)
- [ ] Painel carrega (`http://localhost:3000/admin`)
- [ ] Login funciona
- [ ] Dashboard mostra dados
- [ ] Pode editar conteúdo
- [ ] Backup funciona
- [ ] Nenhuma mensagem de erro

---

## 🎉 Pronto!

Seu painel está instalado e funcionando!

**Próximo**: Leia `GUIA-RAPIDO.md` para começar a usar.

---

**Versão**: 2.0.0  
**Data**: 2024  
**Status**: ✅ Testado e Aprovado

---

*Dúvidas? Consulte a documentação ou o código comentado nos arquivos JavaScript.*
