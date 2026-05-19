/**
 * Solution Ports Admin Server
 * Servidor Node.js/Express para gerenciar o painel administrativo
 * com suporte a notificações SMS e sincronização em tempo real
 */

const express = require('express');
const fs = require('fs');
const path = require('path');
const cors = require('cors');
const bodyParser = require('body-parser');
const compression = require('compression');
require('dotenv').config();

// Dependências opcionais para SMS
let twilioClient = null;
try {
  const twilio = require('twilio');
  if (process.env.TWILIO_ACCOUNT_SID && process.env.TWILIO_AUTH_TOKEN) {
    twilioClient = twilio(
      process.env.TWILIO_ACCOUNT_SID,
      process.env.TWILIO_AUTH_TOKEN
    );
  }
} catch (e) {
  console.warn('Twilio não instalado. Notificações SMS desabilitadas.');
}

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(compression());
app.use(cors());
app.use(bodyParser.json({ limit: '50mb' }));
app.use(bodyParser.urlencoded({ limit: '50mb', extended: true }));
app.use(express.static('.'));

// Armazenamento de dados
const dataDir = path.join(__dirname, 'data');
if (!fs.existsSync(dataDir)) {
  fs.mkdirSync(dataDir, { recursive: true });
}

const dataFiles = {
  settings: path.join(dataDir, 'admin-settings.json'),
  users: path.join(dataDir, 'admin-users.json'),
  history: path.join(dataDir, 'admin-history.json')
};

// Função para ler dados
const readData = (filePath, defaultData = {}) => {
  try {
    if (fs.existsSync(filePath)) {
      const data = fs.readFileSync(filePath, 'utf8');
      return JSON.parse(data);
    }
  } catch (e) {
    console.error(`Erro ao ler ${filePath}:`, e.message);
  }
  return defaultData;
};

// Função para salvar dados
const saveData = (filePath, data) => {
  try {
    fs.writeFileSync(filePath, JSON.stringify(data, null, 2));
    return true;
  } catch (e) {
    console.error(`Erro ao salvar ${filePath}:`, e.message);
    return false;
  }
};

// =====================================================
// ROTAS DE CONFIGURAÇÕES
// =====================================================

/**
 * GET /api/settings
 * Retorna todas as configurações do site
 */
app.get('/api/settings', (req, res) => {
  const settings = readData(dataFiles.settings, {
    primaryColor: '#122373',
    secondaryColor: '#2443bb',
    accentColor: '#0f2159',
    heroTitle: 'Automatizando confiabilidade, protegendo com inovação.',
    heroText: 'Soluções completas e personalizadas para segurança, automação, controle de acesso, OCR, CFTV e infraestrutura de dados em empresas de todo o Brasil.'
  });

  res.json(settings);
});

/**
 * POST /api/settings
 * Salva as configurações do site
 */
app.post('/api/settings', (req, res) => {
  try {
    const settings = readData(dataFiles.settings, {});
    const updatedSettings = { ...settings, ...req.body };

    if (saveData(dataFiles.settings, updatedSettings)) {
      recordHistory('settings_updated', req.body);
      broadcastUpdate('settings', updatedSettings);

      res.json({
        success: true,
        message: 'Configurações salvas com sucesso',
        data: updatedSettings
      });
    } else {
      res.status(500).json({ success: false, message: 'Erro ao salvar' });
    }
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// =====================================================
// ROTAS DE ATUALIZAÇÃO EM TEMPO REAL
// =====================================================

/**
 * POST /api/admin-update
 * Recebe atualização do painel e propaga mudanças
 */
app.post('/api/admin-update', (req, res) => {
  try {
    const { changes, timestamp } = req.body;

    // Registrar no histórico
    recordHistory('admin_change', changes);

    // Notificar clientes conectados sobre mudanças
    broadcastUpdate('admin_change', {
      changes,
      timestamp: new Date().toISOString()
    });

    res.json({ success: true, message: 'Atualização processada' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * POST /api/admin-sync
 * Sincroniza dados do painel com servidor
 */
app.post('/api/admin-sync', (req, res) => {
  try {
    const { settings, media, feedback } = req.body;

    // Salvar cada tipo de dado
    if (settings) {
      saveData(dataFiles.settings, settings);
    }

    res.json({
      success: true,
      message: 'Dados sincronizados com sucesso'
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// =====================================================
// ROTAS DE NOTIFICAÇÕES DE SEGURANÇA
// =====================================================

/**
 * POST /api/send-security-alert
 * Envia alerta de segurança via SMS/WhatsApp
 */
app.post('/api/send-security-alert', async (req, res) => {
  try {
    const { to, message, timestamp } = req.body;

    // Registrar tentativa de alerta
    recordHistory('security_alert_sent', { to, timestamp });

    // Validar número
    if (!to || !/^\d{10,15}$/.test(to.replace(/\D/g, ''))) {
      return res.status(400).json({
        success: false,
        message: 'Número de telefone inválido'
      });
    }

    // Tentar enviar via Twilio se configurado
    if (twilioClient && process.env.TWILIO_FROM_NUMBER) {
      try {
        await twilioClient.messages.create({
          body: message,
          from: process.env.TWILIO_FROM_NUMBER,
          to: `+${to.replace(/\D/g, '')}`
        });

        res.json({
          success: true,
          message: 'Alerta enviado com sucesso',
          method: 'SMS via Twilio'
        });
      } catch (twilioError) {
        console.error('Erro ao enviar SMS:', twilioError.message);
        // Continuar mesmo se Twilio falhar
        res.json({
          success: true,
          message: 'Alerta registrado (SMS não enviado)',
          method: 'Local Log'
        });
      }
    } else {
      // Se Twilio não estiver configurado, apenas registrar
      console.log(`[SECURITY ALERT] ${timestamp} - Para: ${to}`);
      console.log(`Mensagem: ${message}`);

      res.json({
        success: true,
        message: 'Alerta registrado no sistema',
        method: 'Local Log (configure Twilio para SMS)',
        note: 'Configure TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN e TWILIO_FROM_NUMBER no .env'
      });
    }
  } catch (error) {
    console.error('Erro ao processar alerta:', error);
    res.status(500).json({ success: false, message: error.message });
  }
});

// =====================================================
// ROTAS DE BACKUP E RESTAURAÇÃO
// =====================================================

/**
 * GET /api/backup
 * Gera backup completo dos dados
 */
app.get('/api/backup', (req, res) => {
  try {
    const backup = {
      version: '1.0',
      timestamp: new Date().toISOString(),
      data: {
        settings: readData(dataFiles.settings, {}),
        history: readData(dataFiles.history, [])
      }
    };

    res.json(backup);
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

/**
 * POST /api/restore
 * Restaura backup dos dados
 */
app.post('/api/restore', (req, res) => {
  try {
    const { data } = req.body;

    if (!data) {
      return res.status(400).json({
        success: false,
        message: 'Dados de backup não fornecidos'
      });
    }

    if (data.settings) {
      saveData(dataFiles.settings, data.settings);
    }

    recordHistory('restore_completed', { timestamp: new Date().toISOString() });

    res.json({
      success: true,
      message: 'Backup restaurado com sucesso'
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});

// =====================================================
// ROTAS DE HISTÓRICO
// =====================================================

/**
 * GET /api/history
 * Retorna histórico de alterações
 */
app.get('/api/history', (req, res) => {
  const history = readData(dataFiles.history, []);
  res.json(history);
});

/**
 * GET /api/history/:date
 * Retorna histórico de uma data específica
 */
app.get('/api/history/:date', (req, res) => {
  const history = readData(dataFiles.history, []);
  const filtered = history.filter(entry =>
    entry.timestamp.startsWith(req.params.date)
  );
  res.json(filtered);
});

// =====================================================
// ROTAS DE VERSÃO
// =====================================================

/**
 * GET /api/version
 * Retorna informações de versão
 */
app.get('/api/version', (req, res) => {
  res.json({
    version: '2.0.0',
    name: 'Solution Ports Admin',
    timestamp: new Date().toISOString()
  });
});

// =====================================================
// ROTAS DE HEALTH CHECK
// =====================================================

/**
 * GET /api/health
 * Verifica se o servidor está funcionando
 */
app.get('/api/health', (req, res) => {
  res.json({
    status: 'online',
    timestamp: new Date().toISOString(),
    uptime: process.uptime()
  });
});

// =====================================================
// ROTAS ESTÁTICAS
// =====================================================

/**
 * Serve arquivos estáticos
 */
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'index.html'));
});

app.get('/admin', (req, res) => {
  res.sendFile(path.join(__dirname, 'admin-dashboard.html'));
});

// =====================================================
// FUNÇÕES AUXILIARES
// =====================================================

/**
 * Registra entrada no histórico
 */
function recordHistory(action, data) {
  try {
    const history = readData(dataFiles.history, []);
    history.push({
      timestamp: new Date().toISOString(),
      action,
      data,
      ip: '', // Você pode adicionar IP do cliente se necessário
      userAgent: '' // Você pode adicionar user agent
    });

    // Manter apenas últimos 1000 registros
    if (history.length > 1000) {
      history.splice(0, history.length - 1000);
    }

    saveData(dataFiles.history, history);
  } catch (error) {
    console.error('Erro ao registrar histórico:', error);
  }
}

/**
 * Broadcasting de atualização (simples - para implementação real, usar WebSocket)
 */
function broadcastUpdate(type, data) {
  // Esta é uma implementação simplificada
  // Para produção, implemente WebSocket ou Server-Sent Events
  console.log(`[BROADCAST] ${type}:`, JSON.stringify(data).substring(0, 100) + '...');
}

// =====================================================
// MANIPULAÇÃO DE ERROS
// =====================================================

/**
 * Middleware para erros 404
 */
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Rota não encontrada',
    path: req.path
  });
});

/**
 * Middleware para erros gerais
 */
app.use((err, req, res, next) => {
  console.error('Erro:', err);
  res.status(err.status || 500).json({
    success: false,
    message: err.message || 'Erro interno do servidor'
  });
});

// =====================================================
// INICIALIZAÇÃO DO SERVIDOR
// =====================================================

app.listen(PORT, () => {
  console.log(`
╔════════════════════════════════════════════╗
║  Solution Ports Admin Server               ║
║  Servidor iniciado com sucesso!            ║
╚════════════════════════════════════════════╝

🚀 Servidor rodando em: http://localhost:${PORT}
📱 Painel Admin em: http://localhost:${PORT}/admin
📊 API de Saúde: http://localhost:${PORT}/api/health

📝 Configurações de Segurança:
   • Login: LOGIN43adm
   • Notificações: ${twilioClient ? '✓ Twilio ativado' : '⚠ Twilio desativado'}
   • Dados: ${dataDir}

⚙️ Variáveis de Ambiente (opcional):
   TWILIO_ACCOUNT_SID
   TWILIO_AUTH_TOKEN
   TWILIO_FROM_NUMBER

Pressione Ctrl+C para parar o servidor
  `);
});

// Tratamento de erros não capturados
process.on('uncaughtException', (err) => {
  console.error('Erro não capturado:', err);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('Promise rejeitada não tratada:', reason);
});

module.exports = app;
