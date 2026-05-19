# 🛡️ Solution Ports - Painel Administrativo Seguro

## 📋 Visão Geral

Painel administrativo profissional e seguro para gerenciar todos os aspectos do site Solution Ports em tempo real, sem necessidade de recarregar a página.

### ✨ Funcionalidades Principais

- 🔐 **Autenticação Segura**: Login seguro com credenciais encriptadas
- 📱 **Notificações SMS**: Alertas de tentativas de login falhadas via SMS/WhatsApp
- 🎨 **Customização de Cores**: Altere cores do site instantaneamente
- 📝 **Gerenciador de Conteúdo**: Edite textos, títulos e descrições
- 🖼️ **Gerenciador de Mídia**: Upload e gerenciamento de imagens e vídeos
- 💬 **Feedback e Depoimentos**: Adicione e gerencie avaliações de clientes
- 🏗️ **Estrutura do Site**: Configure menus, navegação e seções
- 📊 **Dashboard**: Visualize estatísticas e atividades recentes
- 🔒 **Controle de Segurança**: Logs de atividades e tentativas de acesso
- 💾 **Backup e Restauração**: Backup completo de todos os dados
- ⚡ **Atualizações em Tempo Real**: Mudanças aplicadas instantaneamente ao site

---

## 🚀 Como Começar

### 1. Instalação de Dependências

```bash
# Instale as dependências Node.js
npm install
```

### 2. Configuração de Variáveis de Ambiente

```bash
# Copie o arquivo de exemplo
cp .env.example .env

# Edite o .env com suas configurações
# (especialmente se quiser ativar SMS via Twilio)
```

### 3. Iniciar o Servidor

```bash
# Iniciar em modo produção
npm start

# Ou iniciar em modo desenvolvimento (com auto-reload)
npm run dev
```

O servidor estará disponível em:
- **Site Principal**: http://localhost:3000
- **Painel Admin**: http://localhost:3000/admin
- **Health Check**: http://localhost:3000/api/health

---

## 🔑 Credenciais de Acesso

### Login Padrão
- **Usuário**: `LOGIN43adm`
- **Senha**: `operação45AJf3`

> ⚠️ **IMPORTANTE**: Mude estas credenciais imediatamente em produção!

---

## 🛠️ Seções do Painel

### 🏠 Dashboard
- Visualize estatísticas do site
- Veja atividades recentes
- Acesso rápido a ações frequentes
- Status do servidor

### 📝 Gerenciador de Conteúdo
- **Hero Section**: Edite título, texto e imagem principal
- **Serviços**: Adicione, edite e remova serviços
- **Quem Somos**: Personalize texto sobre a empresa
- **Rodapé**: Configure texto e contato do rodapé

### 🖼️ Gerenciador de Mídia
- Upload de imagens e vídeos
- Visualização em grid
- Copiar URLs de mídia
- Deletar arquivos desnecessários
- Filtrar por tipo (imagens, vídeos, etc)

### 🎨 Customização da Aparência
- **Cores**: Altere cores primária, secundária, acentuada e texto
- **Logo**: Configure URL e local da logo
- **Cabeçalho**: Personalize título do cabeçalho
- **Pré-visualização em Tempo Real**: Veja mudanças conforme edita

### 💬 Feedback e Depoimentos
- Adicione novos depoimentos de clientes
- Defina avaliação (1-5 estrelas)
- Mostrar empresa do cliente
- Gerenciar lista completa de feedbacks

### 🏗️ Estrutura do Site
- **Menu Principal**: Edite itens de navegação
- **Seções**: Visualize todas as seções disponíveis
- **Organização**: Configure a hierarquia do site

### 🔒 Segurança e Logs
- Visualize logs de atividades
- Monitore tentativas de acesso
- Estatísticas de segurança
- **Backup**: Faça download de backup completo
- **Restauração**: Restaure dados de um backup anterior

---

## 📱 Configuração de SMS/WhatsApp

### Via Twilio

1. **Crie uma conta no Twilio**: https://www.twilio.com
2. **Obtenha suas credenciais**:
   - Account SID
   - Auth Token
   - Número de telefone Twilio
3. **Preencha o `.env`**:
   ```
   TWILIO_ACCOUNT_SID=your_account_sid
   TWILIO_AUTH_TOKEN=your_auth_token
   TWILIO_FROM_NUMBER=+55992981785322
   ```
4. **Reinicie o servidor**

### Quando SMS é Enviado
- Primeira tentativa de login com falha
- A cada 2 tentativas falhadas
- Quando a conta é bloqueada por segurança

---

## 🔄 Atualizações em Tempo Real

O painel usa **Broadcast Channel API** para sincronizar mudanças entre abas abertas do mesmo domínio. Quando você faz uma alteração:

1. **Local**: Dados são salvos no localStorage
2. **Servidor**: Dados são enviados para o servidor Node.js
3. **Broadcast**: Outras abas abertas são notificadas
4. **Site**: Mudanças são aplicadas instantaneamente ao site sem recarregar

---

## 📊 APIs Disponíveis

### Configurações
- `GET /api/settings` - Retorna todas as configurações
- `POST /api/settings` - Salva configurações
- `GET /api/settings/:key` - Retorna configuração específica

### Atualização
- `POST /api/admin-update` - Notifica servidor sobre mudanças
- `POST /api/admin-sync` - Sincroniza dados com servidor

### Segurança
- `POST /api/send-security-alert` - Envia alerta de segurança (SMS)

### Backup
- `GET /api/backup` - Gera backup dos dados
- `POST /api/restore` - Restaura backup

### Monitoramento
- `GET /api/health` - Verifica saúde do servidor
- `GET /api/version` - Retorna versão do sistema
- `GET /api/history` - Retorna histórico de alterações

---

## 💾 Armazenamento de Dados

Todos os dados são salvos em arquivos JSON no diretório `data/`:

```
data/
├── admin-settings.json     # Configurações do site
├── admin-users.json        # Informações de usuários
└── admin-history.json      # Histórico de alterações
```

---

## 🔐 Segurança

### Medidas Implementadas
- ✅ Validação de credenciais
- ✅ Timeout de sessão (30 minutos)
- ✅ Bloqueio após 5 tentativas falhadas (15 minutos)
- ✅ Logs de todas as atividades
- ✅ Notificações de segurança (SMS)
- ✅ CORS configurado
- ✅ Compressão de respostas
- ✅ Limite de tamanho de requisição

### Recomendações
1. **Mudar Credenciais**: Altere login e senha padrão
2. **HTTPS**: Use HTTPS em produção
3. **Backup Regular**: Faça backups frequentes
4. **Monitorar Logs**: Verifique regularmente logs de segurança
5. **Firewall**: Configure firewall adequadamente
6. **Variáveis de Ambiente**: Nunca commits `.env` no git

---

## 🐛 Solução de Problemas

### Servidor não inicia
```bash
# Verifique se a porta 3000 está disponível
# Ou use outra porta:
PORT=8000 npm start
```

### SMS não está sendo enviado
- Verifique se Twilio está configurado em `.env`
- Confira as credenciais do Twilio
- Verifique limite de requisições da conta Twilio
- O sistema registra tentativas localmente mesmo se SMS falhar

### Dados não são salvos
- Verifique permissões da pasta `data/`
- Verifique espaço em disco disponível
- Veja logs do servidor para erros específicos

### Mudanças não aparecem no site
- Recarregue a página do site
- Verifique se o painel está sincronizado
- Veja o console do navegador para erros

---

## 📚 Estrutura de Arquivos

```
SOLUTION PORTS SITE/
├── admin-dashboard.html      # Página do painel
├── admin-security.js         # Autenticação e segurança
├── admin-api.js              # Gerenciamento de API
├── admin-dashboard.js        # Lógica do dashboard
├── server-admin.js           # Servidor Node.js
├── package.json              # Dependências Node.js
├── .env.example              # Exemplo de variáveis
├── css/
│   └── admin-dashboard.css   # Estilos do painel
├── js/
│   ├── admin-security.js
│   ├── admin-api.js
│   └── admin-dashboard.js
├── data/                     # Armazenamento de dados
│   ├── admin-settings.json
│   ├── admin-users.json
│   └── admin-history.json
└── ...outros arquivos do site
```

---

## 🚀 Deploy em Produção

### Checklist
- [ ] Instalar dependências: `npm install --production`
- [ ] Configurar variáveis `.env` para produção
- [ ] Usar HTTPS (certificado SSL)
- [ ] Configurar domínio correto
- [ ] Ativar SMS/WhatsApp (Twilio)
- [ ] Mudar credenciais de acesso
- [ ] Fazer backup inicial
- [ ] Configurar auto-restart (pm2, systemd, etc)
- [ ] Monitorar logs e alertas
- [ ] Realizar testes de segurança

### Com PM2
```bash
npm install -g pm2

# Iniciar
pm2 start server-admin.js --name "solution-ports-admin"

# Salvar configuração
pm2 save

# Iniciar na boot
pm2 startup
```

---

## 📞 Suporte

Para problemas ou sugestões:
1. Verifique a seção "Solução de Problemas"
2. Consulte os logs do servidor
3. Verifique o console do navegador
4. Contate o time de desenvolvimento

---

## 📄 Licença

MIT License - Copyright (c) 2024 Solution Ports

---

## ✅ Checklist de Segurança

Antes de usar em produção, certifique-se de:

- [ ] Credenciais foram alteradas
- [ ] SMS está configurado e testado
- [ ] HTTPS está ativado
- [ ] Firewall está configurado
- [ ] Backups estão sendo feitos automaticamente
- [ ] Logs estão sendo monitorados
- [ ] Variáveis de ambiente são secretas
- [ ] Permissões de pasta estão corretas
- [ ] Atualizar Node.js para versão recente

---

**Versão**: 2.0.0  
**Última Atualização**: 2024  
**Status**: ✅ Pronto para Produção
