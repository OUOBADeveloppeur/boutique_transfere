const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 3000;
const ROOT_DIR = __dirname;
const DATA_DIR = path.join(ROOT_DIR, 'data');
const STORE_FILE = path.join(DATA_DIR, 'store.json');

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
};

function createInitialStore() {
  const now = Date.now();
  const hour = 3600 * 1000;
  const day = 24 * hour;

  return {
    settings: {
      shopName: 'Réseau FasoTransfert & Co',
      ownerName: 'Issouf Ouédraogo',
      ownerEmail: 'admin@fasotransfert.bf',
      adminPin: 'admin123',
      cnibThreshold: 50000,
      autoLaunchUssd: true,
      currency: 'FCFA',
    },
    cashBalance: 645000,
    networks: [
      {
        id: 'orange',
        name: 'Orange Money',
        shortName: 'Orange',
        initial: 'O',
        currentBalance: 485000,
        minAlertThreshold: 100000,
        commissionRate: 0.65,
        depositUssdTemplate: '*144*2*1*{phone}*{amount}#',
        withdrawalUssdTemplate: '*144*3*1*{phone}*{amount}#',
        isActive: true,
      },
      {
        id: 'moov',
        name: 'Moov Money',
        shortName: 'Moov',
        initial: 'M',
        currentBalance: 340000,
        minAlertThreshold: 80000,
        commissionRate: 0.60,
        depositUssdTemplate: '*155*4*1*{phone}*{amount}#',
        withdrawalUssdTemplate: '*155*5*1*{phone}*{amount}#',
        isActive: true,
      },
      {
        id: 'telecel',
        name: 'Telecel Money',
        shortName: 'Telecel',
        initial: 'T',
        currentBalance: 58000,
        minAlertThreshold: 75000,
        commissionRate: 0.70,
        depositUssdTemplate: '*166*2*1*{phone}*{amount}#',
        withdrawalUssdTemplate: '*166*3*1*{phone}*{amount}#',
        isActive: true,
      },
    ],
    agents: [
      {
        id: 'usr_agent_01',
        name: 'Aminata Sawadogo',
        email: 'aminata@fasotransfert.bf',
        phone: '70 44 55 66',
        kioskName: 'Guichet N°1 • Centre-Ville',
        role: 'agent',
        isActive: true,
        lastSeen: new Date(now - 12 * 60 * 1000).toISOString(),
      },
      {
        id: 'usr_agent_02',
        name: 'Moussa Kaboré',
        email: 'moussa@fasotransfert.bf',
        phone: '76 18 90 34',
        kioskName: 'Guichet N°2 • Patte d\'Oie',
        role: 'agent',
        isActive: true,
        lastSeen: new Date(now - 38 * 60 * 1000).toISOString(),
      },
      {
        id: 'usr_agent_03',
        name: 'Clarisse Zoungrana',
        email: 'clarisse@fasotransfert.bf',
        phone: '78 52 10 91',
        kioskName: 'Guichet N°3 • Karpala',
        role: 'agent',
        isActive: true,
        lastSeen: new Date(now - 2 * hour).toISOString(),
      },
    ],
    transactions: [
      {
        id: 'tx_1001',
        type: 'deposit',
        amount: 75000,
        commission: 488,
        date: new Date(now - 18 * 60 * 1000).toISOString(),
        networkId: 'orange',
        customerPhone: '76 45 12 89',
        customerName: 'Salif Kaboré',
        cnibNumber: 'B14829104',
        reference: 'OM-84920',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
        kioskName: 'Guichet N°1 • Centre-Ville',
        status: 'completed',
      },
      {
        id: 'tx_1002',
        type: 'withdrawal',
        amount: 35000,
        commission: 210,
        date: new Date(now - 52 * 60 * 1000).toISOString(),
        networkId: 'moov',
        customerPhone: '70 88 31 04',
        customerName: 'Fatimata Traoré',
        cnibNumber: 'B10293847',
        reference: 'MV-51903',
        agentId: 'usr_agent_02',
        agentName: 'Moussa Kaboré',
        kioskName: 'Guichet N°2 • Patte d\'Oie',
        status: 'completed',
      },
      {
        id: 'tx_1003',
        type: 'deposit',
        amount: 65000,
        commission: 455,
        date: new Date(now - 2.3 * hour).toISOString(),
        networkId: 'telecel',
        customerPhone: '78 19 42 77',
        customerName: 'Boureima Zongo',
        cnibNumber: '',
        reference: 'TL-20714',
        agentId: 'usr_agent_03',
        agentName: 'Clarisse Zoungrana',
        kioskName: 'Guichet N°3 • Karpala',
        status: 'completed',
      },
      {
        id: 'tx_1004',
        type: 'withdrawal',
        amount: 100000,
        commission: 650,
        date: new Date(now - 4.1 * hour).toISOString(),
        networkId: 'orange',
        customerPhone: '75 21 90 11',
        customerName: 'Mariam Compaoré',
        cnibNumber: 'B11204981',
        reference: 'OM-77412',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
        kioskName: 'Guichet N°1 • Centre-Ville',
        status: 'completed',
      },
      {
        id: 'tx_1005',
        type: 'deposit',
        amount: 45000,
        commission: 270,
        date: new Date(now - 1 * day - 2 * hour).toISOString(),
        networkId: 'moov',
        customerPhone: '71 60 33 20',
        customerName: 'Adama Diallo',
        cnibNumber: 'B08471625',
        reference: 'MV-66310',
        agentId: 'usr_agent_02',
        agentName: 'Moussa Kaboré',
        kioskName: 'Guichet N°2 • Patte d\'Oie',
        status: 'completed',
      },
      {
        id: 'tx_1006',
        type: 'deposit',
        amount: 90000,
        commission: 585,
        date: new Date(now - 1 * day - 5 * hour).toISOString(),
        networkId: 'orange',
        customerPhone: '76 45 12 89',
        customerName: 'Salif Kaboré',
        cnibNumber: 'B14829104',
        reference: 'OM-60129',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
        kioskName: 'Guichet N°1 • Centre-Ville',
        status: 'completed',
      },
      {
        id: 'tx_1007',
        type: 'withdrawal',
        amount: 50000,
        commission: 350,
        date: new Date(now - 2 * day - 3 * hour).toISOString(),
        networkId: 'telecel',
        customerPhone: '79 11 08 44',
        customerName: 'Oumar Sanfo',
        cnibNumber: 'B15992013',
        reference: 'TL-50988',
        agentId: 'usr_agent_03',
        agentName: 'Clarisse Zoungrana',
        kioskName: 'Guichet N°3 • Karpala',
        status: 'completed',
      },
      {
        id: 'tx_1008',
        type: 'deposit',
        amount: 120000,
        commission: 780,
        date: new Date(now - 3 * day - 2 * hour).toISOString(),
        networkId: 'orange',
        customerPhone: '74 90 12 00',
        customerName: 'Rasmata Ilboudo',
        cnibNumber: 'B09912341',
        reference: 'OM-41002',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
        kioskName: 'Guichet N°1 • Centre-Ville',
        status: 'completed',
      },
      {
        id: 'tx_1009',
        type: 'withdrawal',
        amount: 80000,
        commission: 480,
        date: new Date(now - 4 * day - 4 * hour).toISOString(),
        networkId: 'moov',
        customerPhone: '70 88 31 04',
        customerName: 'Fatimata Traoré',
        cnibNumber: 'B10293847',
        reference: 'MV-39201',
        agentId: 'usr_agent_02',
        agentName: 'Moussa Kaboré',
        kioskName: 'Guichet N°2 • Patte d\'Oie',
        status: 'completed',
      },
      {
        id: 'tx_1010',
        type: 'deposit',
        amount: 55000,
        commission: 385,
        date: new Date(now - 5 * day - 1 * hour).toISOString(),
        networkId: 'telecel',
        customerPhone: '78 33 49 12',
        customerName: 'Hamidou Tapsoba',
        cnibNumber: 'B13049822',
        reference: 'TL-28914',
        agentId: 'usr_agent_03',
        agentName: 'Clarisse Zoungrana',
        kioskName: 'Guichet N°3 • Karpala',
        status: 'completed',
      },
    ],
    treasuryMovements: [
      {
        id: 'mov_01',
        type: 'rebalanceCashToUv',
        amount: 200000,
        networkId: 'orange',
        note: 'Recharge flotte Orange auprès du grossiste Sankariaré',
        performedBy: 'Issouf Ouédraogo',
        date: new Date(now - 6 * hour).toISOString(),
      },
      {
        id: 'mov_02',
        type: 'cashInjection',
        amount: 500000,
        networkId: null,
        note: 'Dotation espèces d\'ouverture hebdomadaire',
        performedBy: 'Issouf Ouédraogo',
        date: new Date(now - 2 * day).toISOString(),
      },
    ],
    cashClosures: [
      {
        id: 'cls_01',
        date: new Date(now - 1 * day).toISOString(),
        expectedCash: 605000,
        countedCash: 605000,
        totalUvSnapshot: 883000,
        transactionsCount: 19,
        commissionsEarned: 4820,
        closedBy: 'Aminata Sawadogo',
        notes: 'RAS, billets vérifiés et coffre verrouillé.',
      },
    ],
  };
}

function readStore() {
  if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
  }
  if (!fs.existsSync(STORE_FILE)) {
    const initial = createInitialStore();
    fs.writeFileSync(STORE_FILE, JSON.stringify(initial, null, 2), 'utf8');
    return initial;
  }
  try {
    return JSON.parse(fs.readFileSync(STORE_FILE, 'utf8'));
  } catch (_) {
    return createInitialStore();
  }
}

function writeStore(data) {
  if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
  }
  fs.writeFileSync(STORE_FILE, JSON.stringify(data, null, 2), 'utf8');
}

function sendJson(res, status, payload) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  });
  res.end(JSON.stringify(payload));
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > 5 * 1024 * 1024) req.destroy();
    });
    req.on('end', () => {
      try {
        resolve(raw ? JSON.parse(raw) : {});
      } catch (e) {
        reject(e);
      }
    });
    req.on('error', reject);
  });
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    return sendJson(res, 200, { ok: true });
  }

  const parsedUrl = new URL(req.url, `http://${req.headers.host || 'localhost'}`);
  const pathname = parsedUrl.pathname;

  // API : Lecture de l'état consolidé
  if (pathname === '/api/state' && req.method === 'GET') {
    return sendJson(res, 200, readStore());
  }

  // API : Sauvegarde complète depuis le Web Admin
  if (pathname === '/api/state' && req.method === 'POST') {
    try {
      const updated = await readBody(req);
      writeStore(updated);
      return sendJson(res, 200, { ok: true });
    } catch (e) {
      return sendJson(res, 400, { error: 'JSON invalide' });
    }
  }

  // API : Synchronisation bidirectionnelle avec l'Application Mobile Flutter
  if (pathname === '/api/mobile-sync' && req.method === 'POST') {
    try {
      const mobile = await readBody(req);
      const store = readStore();

      const existingIds = new Set(store.transactions.map((t) => t.id));
      if (Array.isArray(mobile.transactions)) {
        for (const tx of mobile.transactions) {
          if (tx && tx.id && !existingIds.has(tx.id)) {
            store.transactions.unshift({
              ...tx,
              kioskName: mobile.kioskName || 'Guichet Mobile',
            });
            existingIds.add(tx.id);
          }
        }
      }

      if (mobile.agent && mobile.agent.id) {
        const idx = store.agents.findIndex((a) => a.id === mobile.agent.id);
        if (idx !== -1) {
          store.agents[idx].lastSeen = new Date().toISOString();
        } else {
          store.agents.push({
            id: mobile.agent.id,
            name: mobile.agent.name || 'Agent Mobile',
            email: mobile.agent.email || '',
            phone: mobile.agent.phone || '',
            kioskName: mobile.kioskName || 'Guichet Mobile',
            role: 'agent',
            isActive: true,
            lastSeen: new Date().toISOString(),
          });
        }
      }

      writeStore(store);
      return sendJson(res, 200, {
        ok: true,
        cashBalance: store.cashBalance,
        networks: store.networks,
      });
    } catch (e) {
      return sendJson(res, 400, { error: 'Erreur de synchronisation' });
    }
  }

  // Fichiers statiques du portail Web Admin
  let filePath = pathname === '/' ? '/index.html' : pathname;
  const resolved = path.normalize(path.join(ROOT_DIR, filePath));
  if (!resolved.startsWith(ROOT_DIR)) {
    res.writeHead(403);
    return res.end('Accès refusé');
  }

  fs.readFile(resolved, (err, content) => {
    if (err) {
      res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
      return res.end('Fichier introuvable');
    }
    const ext = path.extname(resolved).toLowerCase();
    res.writeHead(200, {
      'Content-Type': MIME_TYPES[ext] || 'application/octet-stream',
    });
    res.end(content);
  });
});

server.listen(PORT, () => {
  console.log(`\n======================================================`);
  console.log(`  Portail Web Administration — FasoTransfert`);
  console.log(`  Ouvrez dans votre navigateur : http://localhost:${PORT}`);
  console.log(`  API Sync Mobile active sur   : http://localhost:${PORT}/api/mobile-sync`);
  console.log(`======================================================\n`);
});

