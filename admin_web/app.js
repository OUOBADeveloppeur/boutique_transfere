// ============================================================================
// FASOTRANSFERT — ESPACE DE DIRECTION WEB HUMANISÉ & BIEN AÉRÉ
// ============================================================================

const STORAGE_KEY = 'fasotransfert_admin_store_v2';
let store = null;
let serverConnected = false;
let amountsVisible = true;
let activeView = 'overview';

function buildDefaultStore() {
  const now = Date.now();
  const h = 3600 * 1000;
  const d = 24 * h;
  return {
    settings: {
      shopName: 'Espace FasoTransfert',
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
        kioskName: 'Guichet Centre-Ville',
        role: 'agent',
        isActive: true,
        lastSeen: new Date(now - 12 * 60000).toISOString(),
      },
      {
        id: 'usr_agent_02',
        name: 'Moussa Kaboré',
        email: 'moussa@fasotransfert.bf',
        phone: '76 18 90 34',
        kioskName: "Guichet Patte d'Oie",
        role: 'agent',
        isActive: true,
        lastSeen: new Date(now - 38 * 60000).toISOString(),
      },
      {
        id: 'usr_agent_03',
        name: 'Clarisse Zoungrana',
        email: 'clarisse@fasotransfert.bf',
        phone: '78 52 10 91',
        kioskName: 'Guichet Karpala',
        role: 'agent',
        isActive: true,
        lastSeen: new Date(now - 2 * h).toISOString(),
      },
    ],
    transactions: [
      {
        id: 'tx_1001',
        type: 'deposit',
        amount: 75000,
        commission: 488,
        date: new Date(now - 18 * 60000).toISOString(),
        networkId: 'orange',
        customerPhone: '76 45 12 89',
        customerName: 'Salif Kaboré',
        cnibNumber: 'B14829104',
        reference: 'OM-84920',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
        kioskName: 'Guichet Centre-Ville',
        status: 'completed',
      },
      {
        id: 'tx_1002',
        type: 'withdrawal',
        amount: 35000,
        commission: 210,
        date: new Date(now - 52 * 60000).toISOString(),
        networkId: 'moov',
        customerPhone: '70 88 31 04',
        customerName: 'Fatimata Traoré',
        cnibNumber: 'B10293847',
        reference: 'MV-51903',
        agentId: 'usr_agent_02',
        agentName: 'Moussa Kaboré',
        kioskName: "Guichet Patte d'Oie",
        status: 'completed',
      },
      {
        id: 'tx_1003',
        type: 'deposit',
        amount: 65000,
        commission: 455,
        date: new Date(now - 2.3 * h).toISOString(),
        networkId: 'telecel',
        customerPhone: '78 19 42 77',
        customerName: 'Boureima Zongo',
        cnibNumber: '',
        reference: 'TL-20714',
        agentId: 'usr_agent_03',
        agentName: 'Clarisse Zoungrana',
        kioskName: 'Guichet Karpala',
        status: 'completed',
      },
      {
        id: 'tx_1004',
        type: 'withdrawal',
        amount: 100000,
        commission: 650,
        date: new Date(now - 4.1 * h).toISOString(),
        networkId: 'orange',
        customerPhone: '75 21 90 11',
        customerName: 'Mariam Compaoré',
        cnibNumber: 'B11204981',
        reference: 'OM-77412',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
        kioskName: 'Guichet Centre-Ville',
        status: 'completed',
      },
    ],
    treasuryMovements: [
      {
        id: 'mov_01',
        type: 'rebalanceCashToUv',
        amount: 200000,
        networkId: 'orange',
        note: 'Recharge flotte Orange auprès du grossiste',
        performedBy: 'Issouf Ouédraogo',
        date: new Date(now - 6 * h).toISOString(),
      },
    ],
    cashClosures: [],
  };
}

// === FORMATAGE DOUX, LISIBLE ET HUMAIN DES ÉCRITS ===
function plainFcfa(val, allowMask = true) {
  if (allowMask && !amountsVisible) return '•••••• FCFA';
  const n = Math.round(Number(val) || 0);
  return n.toLocaleString('fr-FR') + ' FCFA';
}

function moneyHtml(val, prefix = '', allowMask = true) {
  if (allowMask && !amountsVisible) {
    return `<span class="money-num">••••••</span><span class="money-unit">FCFA</span>`;
  }
  const n = Math.round(Number(val) || 0);
  return `<span class="money-num">${prefix}${n.toLocaleString('fr-FR')}</span><span class="money-unit">FCFA</span>`;
}

function humanDate(iso) {
  if (!iso) return '—';
  const d = new Date(iso);
  const now = new Date();
  const isToday = d.toDateString() === now.toDateString();
  const yest = new Date(now);
  yest.setDate(now.getDate() - 1);
  const isYest = d.toDateString() === yest.toDateString();

  const hh = String(d.getHours()).padStart(2, '0');
  const mm = String(d.getMinutes()).padStart(2, '0');
  const timeHuman = `${hh}h${mm}`;

  if (isToday) return `Aujourd'hui à ${timeHuman}`;
  if (isYest) return `Hier à ${timeHuman}`;
  const dayStr = d.toLocaleDateString('fr-FR', { day: 'numeric', month: 'short' });
  return `${dayStr} à ${timeHuman}`;
}

function fullNiceToday() {
  const s = new Date().toLocaleDateString('fr-FR', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
  });
  return s.charAt(0).toUpperCase() + s.slice(1);
}

function escapeHtml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function getNet(id) {
  return store.networks.find((n) => n.id === id) || { name: id, shortName: id, initial: '?' };
}

function opBadgeClass(id) {
  if (id === 'orange') return 'op-orange';
  if (id === 'moov') return 'op-moov';
  if (id === 'telecel') return 'op-telecel';
  return '';
}

function opColor(id) {
  if (id === 'orange') return '#eb641c';
  if (id === 'moov') return '#1967d2';
  if (id === 'telecel') return '#d63355';
  return '#1d634d';
}

function opSoftColor(id) {
  if (id === 'orange') return 'var(--orange-soft)';
  if (id === 'moov') return 'var(--moov-soft)';
  if (id === 'telecel') return 'var(--telecel-soft)';
  return 'var(--primary-soft)';
}

function detectOperatorByPhone(raw) {
  let c = String(raw || '').replace(/[^0-9]/g, '');
  if (c.startsWith('226') && c.length > 3) c = c.slice(3);
  if (c.length < 2) return null;
  const p = c.slice(0, 2);
  if (['05','06','07','54','55','56','57','64','65','66','67','74','75','76','77'].includes(p)) return 'orange';
  if (['01','02','03','51','52','53','60','61','62','63','70','71','72','73'].includes(p)) return 'moov';
  if (['58','68','69','78','79'].includes(p)) return 'telecel';
  return null;
}

function showToast(message, isError = false) {
  const container = document.getElementById('toastContainer');
  const el = document.createElement('div');
  el.className = 'toast' + (isError ? ' error' : '');
  el.textContent = message;
  container.appendChild(el);
  setTimeout(() => el.remove(), 3800);
}

// === SYNCHRONISATION SERVEUR + MÉMOIRE NAVIGATEUR ===
async function loadState() {
  try {
    const res = await fetch('/api/state', { cache: 'no-store' });
    if (res.ok) {
      store = await res.json();
      serverConnected = true;
      localStorage.setItem(STORAGE_KEY, JSON.stringify(store));
      updateSyncUi();
      return;
    }
  } catch (_) {}

  serverConnected = false;
  const cached = localStorage.getItem(STORAGE_KEY);
  store = cached ? JSON.parse(cached) : buildDefaultStore();
  localStorage.setItem(STORAGE_KEY, JSON.stringify(store));
  updateSyncUi();
}

async function saveState() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(store));
  if (serverConnected) {
    try {
      await fetch('/api/state', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(store),
      });
    } catch (_) {
      serverConnected = false;
      updateSyncUi();
    }
  }
  renderAll();
}

function updateSyncUi() {
  const dot = document.getElementById('syncDot');
  const lbl = document.getElementById('syncModeLabel');
  const sub = document.getElementById('syncSubText');
  if (serverConnected) {
    dot.className = 'status-dot';
    lbl.textContent = 'Synchronisation active';
    sub.textContent = 'Relié aux téléphones des gérants';
  } else {
    dot.className = 'status-dot local';
    lbl.textContent = 'Mode local autonome';
    sub.textContent = 'Données enregistrées sur cet écran';
  }
}

// === INDICATEURS MÉTIERS ===
function activeTxs() {
  return store.transactions.filter((t) => t.status !== 'cancelled');
}

function todayTxs() {
  const todayStr = new Date().toDateString();
  return activeTxs().filter((t) => new Date(t.date).toDateString() === todayStr);
}

function totalUv() {
  return store.networks.reduce((s, n) => s + Number(n.currentBalance || 0), 0);
}

function totalCapital() {
  return Number(store.cashBalance || 0) + totalUv();
}

function lowNetworks() {
  return store.networks.filter((n) => n.isActive && n.currentBalance < n.minAlertThreshold);
}

function missingKycHighTxs() {
  const thr = Number(store.settings.cnibThreshold || 50000);
  return activeTxs().filter((t) => t.amount >= thr && !t.cnibNumber);
}

// === AFFICHAGE GLOBAL ===
function renderAll() {
  if (!store) return;

  document.getElementById('sidebarShopName').textContent = store.settings.shopName;
  const hr = new Date().getHours();
  const greet = hr < 12 ? 'Bonjour' : hr < 18 ? 'Bon après-midi' : 'Bonsoir';
  const firstName = (store.settings.ownerName || 'Responsable').split(' ')[0];
  document.getElementById('topGreeting').textContent = `${greet} ${firstName} ☀️`;

  const tToday = todayTxs();
  const activeAgents = store.agents.filter((a) => a.isActive).length;
  document.getElementById('topSubMood').textContent =
    `${fullNiceToday()}  •  ${activeAgents} boutiques ouvertes  •  ${tToday.length} client${tToday.length > 1 ? 's' : ''} accompagné${tToday.length > 1 ? 's' : ''} aujourd'hui`;

  const alertsCount =
    lowNetworks().length +
    (missingKycHighTxs().length > 0 ? 1 : 0) +
    (store.cashBalance < 80000 ? 1 : 0);
  const badge = document.getElementById('navAlertBadge');
  if (alertsCount > 0) {
    badge.style.display = 'inline-block';
    badge.textContent = alertsCount;
  } else {
    badge.style.display = 'none';
  }

  renderOverview();
  renderTransactionsView();
  renderTreasuryView();
  renderAgentsView();
  renderCustomersView();
  renderSettingsView();
}

// === VUE 1 : VUE D'ENSEMBLE BIEN AÉRÉE ===
function renderOverview() {
  const low = lowNetworks();
  const missingKyc = missingKycHighTxs();
  const banner = document.getElementById('overviewAlertBanner');

  if (low.length === 0 && missingKyc.length === 0 && store.cashBalance >= 80000) {
    banner.innerHTML = `
      <div class="human-banner healthy">
        <div>
          <strong style="color:var(--deposit); font-size:17px;">🌿 Tout est calme et équilibré dans vos boutiques</strong>
          <p style="font-size:15px; color:var(--ink-muted); margin-top:4px;">
            Vos espèces en caisse ainsi que vos trois puces Orange, Moov et Telecel ont suffisamment de disponibilité.
          </p>
        </div>
        <button class="btn btn-outline" onclick="openClosureModal()">Faire le pointage du soir</button>
      </div>`;
  } else {
    const msgs = [];
    if (low.length > 0) {
      msgs.push(`La flotte <strong>${low.map((n) => n.name).join(', ')}</strong> diminue et mérite une recharge`);
    }
    if (store.cashBalance < 80000) {
      msgs.push(`Les espèces en caisse sont basses (${plainFcfa(store.cashBalance)})`);
    }
    if (missingKyc.length > 0) {
      msgs.push(`<strong>${missingKyc.length}</strong> opération${missingKyc.length > 1 ? 's importantes' : ' importante'} sans numéro de CNIB`);
    }
    banner.innerHTML = `
      <div class="human-banner">
        <div>
          <strong style="color:var(--withdrawal); font-size:17px;">💡 Petit rappel utile pour la continuité du service</strong>
          <p style="font-size:15px; color:var(--ink); margin-top:6px;">${msgs.join('  •  ')}.</p>
        </div>
        <button class="btn btn-withdrawal" onclick="switchView('treasury')">Approvisionner →</button>
      </div>`;
  }

  const tToday = todayTxs();
  const depToday = tToday.filter((t) => t.type === 'deposit').reduce((s, t) => s + t.amount, 0);
  const witToday = tToday.filter((t) => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0);
  const commToday = tToday.reduce((s, t) => s + (t.commission || 0), 0);
  const now = new Date();
  const commMonth = activeTxs()
    .filter((t) => {
      const d = new Date(t.date);
      return d.getMonth() === now.getMonth() && d.getFullYear() === now.getFullYear();
    })
    .reduce((s, t) => s + (t.commission || 0), 0);

  document.getElementById('overviewKpis').innerHTML = `
    <div class="card kpi-card hero">
      <div class="kpi-top">
        <span class="kpi-label">Tout l'argent de la boutique</span>
        <span class="kpi-icon" style="background:rgba(255,255,255,0.16);">🏛️</span>
      </div>
      <div class="kpi-value">${moneyHtml(totalCapital())}</div>
      <div class="kpi-foot">Espèces en caisse + argent sur les 3 puces</div>
    </div>

    <div class="card kpi-card">
      <div class="kpi-top">
        <span class="kpi-label">Échanges du jour</span>
        <span class="kpi-icon" style="background:var(--orange-soft); color:var(--orange);">🤝</span>
      </div>
      <div class="kpi-value">${moneyHtml(depToday + witToday)}</div>
      <div class="kpi-foot">${tToday.length} client${tToday.length > 1 ? 's' : ''} servi${tToday.length > 1 ? 's' : ''} aujourd'hui</div>
    </div>

    <div class="card kpi-card">
      <div class="kpi-top">
        <span class="kpi-label">Vos gains ce mois-ci</span>
        <span class="kpi-icon" style="background:var(--cash-soft); color:var(--cash);">🌱</span>
      </div>
      <div class="kpi-value" style="color:var(--cash);">${moneyHtml(commMonth, '+')}</div>
      <div class="kpi-foot">Dont <strong>+${plainFcfa(commToday)}</strong> gagnés aujourd'hui</div>
    </div>

    <div class="card kpi-card">
      <div class="kpi-top">
        <span class="kpi-label">Total sur les puces</span>
        <span class="kpi-icon" style="background:var(--moov-soft); color:var(--moov);">📱</span>
      </div>
      <div class="kpi-value">${moneyHtml(totalUv())}</div>
      <div class="kpi-foot">Orange, Moov et Telecel réunis</div>
    </div>
  `;

  renderWalletsCards('overviewWalletsGrid');
  renderSevenDaysSvgChart();
  renderOperatorDonut();

  const recent = [...store.transactions]
    .sort((a, b) => new Date(b.date) - new Date(a.date))
    .slice(0, 6);

  document.getElementById('recentTxTableBody').innerHTML = recent
    .map((tx) => {
      const net = getNet(tx.networkId);
      const isDep = tx.type === 'deposit';
      const cancelled = tx.status === 'cancelled';
      return `
        <tr class="${cancelled ? 'cancelled-row' : ''}" onclick="openTxDrawer('${tx.id}')">
          <td style="color:var(--ink-muted);">${humanDate(tx.date)}</td>
          <td>
            <span class="badge ${cancelled ? 'badge-cancelled' : isDep ? 'badge-deposit' : 'badge-withdrawal'}">
              ${cancelled ? 'Annulée' : isDep ? 'Dépôt client' : 'Retrait client'}
            </span>
          </td>
          <td><span class="op-pill ${opBadgeClass(tx.networkId)}">${escapeHtml(net.name)}</span></td>
          <td>
            <div style="font-weight:700; font-size:16px;">${escapeHtml(tx.customerName || 'Client de passage')}</div>
            <div style="font-size:14px; color:var(--ink-muted); margin-top:2px;">${escapeHtml(tx.customerPhone)}</div>
          </td>
          <td style="color:var(--ink-muted);">${escapeHtml(tx.kioskName || tx.agentName || 'Guichet')}</td>
          <td>
            ${
              tx.cnibNumber
                ? `<span class="badge badge-kyc">✓ ${escapeHtml(tx.cnibNumber)}</span>`
                : `<span style="color:var(--ink-subtle); font-size:14px;">Non notée</span>`
            }
          </td>
          <td style="font-size:17px;">${moneyHtml(tx.amount)}</td>
          <td style="color:var(--cash); font-weight:700;">+${plainFcfa(tx.commission || 0)}</td>
        </tr>`;
    })
    .join('');
}

function renderWalletsCards(targetId) {
  const cashCard = `
    <div class="wallet-card wallet-cash">
      <div>
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <div class="wallet-badge-avatar" style="background:var(--cash-soft); color:var(--cash);">💵</div>
          <span class="badge badge-kyc">Tiroir-caisse</span>
        </div>
        <div style="font-size:15px; color:var(--ink-muted); font-weight:600; margin-top:18px;">Espèces disponibles</div>
        <div style="font-size:28px; margin-top:4px;">${moneyHtml(store.cashBalance)}</div>
      </div>
      <div style="margin-top:20px;">
        <button class="btn btn-outline" style="width:100%;" onclick="openTreasuryModal('cashInjection')">
          Ajuster les espèces
        </button>
      </div>
    </div>`;

  const netCards = store.networks
    .map((n) => {
      const ratio = Math.min(100, Math.round((n.currentBalance / Math.max(1, n.minAlertThreshold * 3.5)) * 100));
      const low = n.currentBalance < n.minAlertThreshold;
      const color = opColor(n.id);
      return `
        <div class="wallet-card wallet-${n.id}" style="${!n.isActive ? 'opacity:0.55;' : ''}">
          <div>
            <div style="display:flex; justify-content:space-between; align-items:center;">
              <div class="wallet-badge-avatar" style="background:${opSoftColor(n.id)}; color:${color};">${escapeHtml(n.initial)}</div>
              <span class="badge ${!n.isActive ? 'badge-cancelled' : low ? 'badge-warn' : 'badge-kyc'}">
                ${!n.isActive ? 'En pause' : low ? 'À recharger' : 'Disponible'}
              </span>
            </div>
            <div style="font-size:15px; color:var(--ink-muted); font-weight:600; margin-top:18px;">${escapeHtml(n.name)}</div>
            <div style="font-size:28px; margin-top:4px;">${moneyHtml(n.currentBalance)}</div>
            <div class="wallet-progress">
              <div class="wallet-progress-bar" style="width:${ratio}%; background:${color};"></div>
            </div>
          </div>
          <div style="margin-top:20px; display:flex; gap:10px;">
            <button class="btn btn-outline" style="flex:1; padding:11px 12px; font-size:14px;" onclick="openTreasuryModal('uvTopUp', '${n.id}')">
              + Recharger
            </button>
            <button class="btn btn-outline" style="flex:1; padding:11px 12px; font-size:14px;" onclick="openTreasuryModal('rebalanceCashToUv', '${n.id}')">
              ⇄ Grossiste
            </button>
          </div>
        </div>`;
    })
    .join('');

  document.getElementById(targetId).innerHTML = cashCard + netCards;
}

function renderSevenDaysSvgChart() {
  const days = [];
  const labels = ['Dimanche', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  const shortLabels = ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'];
  const today = new Date();

  for (let i = 6; i >= 0; i--) {
    const d = new Date(today.getFullYear(), today.getMonth(), today.getDate() - i);
    const dStr = d.toDateString();
    const dayTxs = activeTxs().filter((t) => new Date(t.date).toDateString() === dStr);
    const dep = dayTxs.filter((t) => t.type === 'deposit').reduce((s, t) => s + t.amount, 0);
    const wit = dayTxs.filter((t) => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0);
    days.push({
      label: i === 0 ? "Aujourd'hui" : shortLabels[d.getDay()],
      fullLabel: labels[d.getDay()],
      dep,
      wit,
    });
  }

  const maxVal = Math.max(50000, ...days.flatMap((x) => [x.dep, x.wit]));
  const width = 700;
  const height = 248;
  const chartBottom = 204;
  const maxBarH = 165;
  const colW = width / days.length;

  const barsSvg = days
    .map((pt, idx) => {
      const cx = idx * colW + colW / 2;
      const depH = Math.max(6, (pt.dep / maxVal) * maxBarH);
      const witH = Math.max(6, (pt.wit / maxVal) * maxBarH);
      return `
        <g>
          <rect x="${cx - 20}" y="${chartBottom - depH}" width="17" height="${depH}" rx="7" fill="#1b7a58">
            <title>${pt.fullLabel} — Dépôts : ${pt.dep.toLocaleString('fr-FR')} FCFA</title>
          </rect>
          <rect x="${cx + 3}" y="${chartBottom - witH}" width="17" height="${witH}" rx="7" fill="#c46824">
            <title>${pt.fullLabel} — Retraits : ${pt.wit.toLocaleString('fr-FR')} FCFA</title>
          </rect>
          <text x="${cx}" y="232" text-anchor="middle" font-size="13.5" font-weight="600" fill="currentColor" opacity="0.78">${pt.label}</text>
        </g>`;
    })
    .join('');

  document.getElementById('sevenDaysChartContainer').innerHTML = `
    <svg viewBox="0 0 ${width} ${height}" style="width:100%; height:auto; overflow:visible;">
      <line x1="16" y1="${chartBottom}" x2="${width - 16}" y2="${chartBottom}" stroke="currentColor" stroke-opacity="0.12" />
      <line x1="16" y1="${chartBottom - maxBarH / 2}" x2="${width - 16}" y2="${chartBottom - maxBarH / 2}" stroke="currentColor" stroke-dasharray="5 5" stroke-opacity="0.1" />
      ${barsSvg}
    </svg>`;
}

function renderOperatorDonut() {
  const totals = { orange: 0, moov: 0, telecel: 0 };
  const comms = { orange: 0, moov: 0, telecel: 0 };
  for (const t of activeTxs()) {
    totals[t.networkId] = (totals[t.networkId] || 0) + t.amount;
    comms[t.networkId] = (comms[t.networkId] || 0) + (t.commission || 0);
  }
  const grandTotal = (totals.orange + totals.moov + totals.telecel) || 1;

  const r = 60;
  const circ = 2 * Math.PI * r;
  let offset = 0;

  const segments = store.networks
    .map((n) => {
      const share = (totals[n.id] || 0) / grandTotal;
      const len = share * circ;
      const seg = `<circle cx="80" cy="80" r="${r}" fill="transparent" stroke="${opColor(n.id)}" stroke-width="20" stroke-dasharray="${len} ${circ - len}" stroke-dashoffset="${-offset}" />`;
      offset += len;
      return seg;
    })
    .join('');

  const legend = store.networks
    .map((n) => {
      const vol = totals[n.id] || 0;
      const pct = Math.round((vol / grandTotal) * 100);
      return `
        <div style="display:flex; align-items:center; justify-content:space-between; padding:13px 0; border-bottom:1px solid var(--border); font-size:15px;">
          <div style="display:flex; align-items:center; gap:10px;">
            <span style="width:12px; height:12px; border-radius:50%; background:${opColor(n.id)}; display:inline-block;"></span>
            <strong>${escapeHtml(n.name)}</strong>
          </div>
          <div style="text-align:right;">
            <strong>${pct} %</strong>
            <div style="font-size:13.5px; color:var(--cash); font-weight:600; margin-top:2px;">+${plainFcfa(comms[n.id] || 0)} gagnés</div>
          </div>
        </div>`;
    })
    .join('');

  document.getElementById('operatorDonutContainer').innerHTML = `
    <div style="display:flex; flex-direction:column; align-items:center; gap:20px;">
      <svg width="160" height="160" viewBox="0 0 160 160" style="transform:rotate(-90deg);">
        <circle cx="80" cy="80" r="${r}" fill="transparent" stroke="rgba(148,139,128,0.16)" stroke-width="20" />
        ${segments}
      </svg>
      <div style="width:100%;">${legend}</div>
    </div>`;
}

// === VUE 2 : CAHIER DES OPÉRATIONS ===
function getFilteredTransactions() {
  const q = (document.getElementById('txSearchInput')?.value || '').toLowerCase().trim();
  const netF = document.getElementById('txNetworkFilter')?.value || 'all';
  const typeF = document.getElementById('txTypeFilter')?.value || 'all';
  const auditF = document.getElementById('txAuditFilter')?.value || 'all';
  const agentF = document.getElementById('txAgentFilter')?.value || 'all';
  const thr = Number(store.settings.cnibThreshold || 50000);

  return [...store.transactions]
    .sort((a, b) => new Date(b.date) - new Date(a.date))
    .filter((t) => {
      if (netF !== 'all' && t.networkId !== netF) return false;
      if (typeF !== 'all' && t.type !== typeF) return false;
      if (agentF !== 'all' && t.agentName !== agentF) return false;
      if (auditF === 'missing_kyc' && !(t.status !== 'cancelled' && t.amount >= thr && !t.cnibNumber)) return false;
      if (auditF === 'cancelled' && t.status !== 'cancelled') return false;

      if (q) {
        const hay = `${t.customerName || ''} ${t.customerPhone || ''} ${t.reference || ''} ${t.cnibNumber || ''} ${t.agentName || ''} ${t.amount}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });
}

function renderTransactionsView() {
  const agentSel = document.getElementById('txAgentFilter');
  const currentVal = agentSel.value;
  const uniqueAgents = [...new Set(store.transactions.map((t) => t.agentName).filter(Boolean))];
  agentSel.innerHTML =
    `<option value="all">Toutes les boutiques</option>` +
    uniqueAgents.map((a) => `<option value="${escapeHtml(a)}">${escapeHtml(a)}</option>`).join('');
  if (uniqueAgents.includes(currentVal)) agentSel.value = currentVal;

  const list = getFilteredTransactions();
  const valid = list.filter((t) => t.status !== 'cancelled');
  const sumDep = valid.filter((t) => t.type === 'deposit').reduce((s, t) => s + t.amount, 0);
  const sumWit = valid.filter((t) => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0);
  const sumComm = valid.reduce((s, t) => s + (t.commission || 0), 0);

  document.getElementById('txSummaryStrip').innerHTML = `
    <span>📖 <strong>${list.length}</strong> ligne${list.length > 1 ? 's' : ''} affichée${list.length > 1 ? 's' : ''}</span>
    <span style="color:var(--deposit);">Entrées d'espèces (Dépôts) : <strong>${plainFcfa(sumDep)}</strong></span>
    <span style="color:var(--withdrawal);">Sorties d'espèces (Retraits) : <strong>${plainFcfa(sumWit)}</strong></span>
    <span style="color:var(--cash);">Gains boutique : <strong>+${plainFcfa(sumComm)}</strong></span>
  `;

  const thr = Number(store.settings.cnibThreshold || 50000);
  document.getElementById('fullTxTableBody').innerHTML =
    list.length === 0
      ? `<tr><td colspan="10" style="text-align:center; padding:48px; color:var(--ink-muted); font-size:16px;">Aucune opération ne correspond à votre recherche.</td></tr>`
      : list
          .map((tx) => {
            const net = getNet(tx.networkId);
            const isDep = tx.type === 'deposit';
            const cancelled = tx.status === 'cancelled';
            const needsKyc = !cancelled && tx.amount >= thr && !tx.cnibNumber;
            return `
              <tr class="${cancelled ? 'cancelled-row' : ''}" onclick="openTxDrawer('${tx.id}')">
                <td style="color:var(--ink-muted);">${humanDate(tx.date)}</td>
                <td><span class="ref-tag">${escapeHtml(tx.reference || tx.id)}</span></td>
                <td>
                  <span class="badge ${cancelled ? 'badge-cancelled' : isDep ? 'badge-deposit' : 'badge-withdrawal'}">
                    ${cancelled ? 'Annulée' : isDep ? 'Dépôt client' : 'Retrait client'}
                  </span>
                </td>
                <td><span class="op-pill ${opBadgeClass(tx.networkId)}">${escapeHtml(net.name)}</span></td>
                <td>
                  <div style="font-weight:700; font-size:16px;">${escapeHtml(tx.customerName || 'Client de passage')}</div>
                  <div style="font-size:14px; color:var(--ink-muted); margin-top:2px;">${escapeHtml(tx.customerPhone)}</div>
                </td>
                <td>
                  <div style="font-weight:600;">${escapeHtml(tx.agentName || 'Guichet')}</div>
                  <div style="font-size:13.5px; color:var(--ink-subtle);">${escapeHtml(tx.kioskName || '')}</div>
                </td>
                <td>
                  ${
                    tx.cnibNumber
                      ? `<span class="badge badge-kyc">✓ ${escapeHtml(tx.cnibNumber)}</span>`
                      : needsKyc
                      ? `<span class="badge badge-warn">À compléter</span>`
                      : `<span style="color:var(--ink-subtle); font-size:14px;">Facultative</span>`
                  }
                </td>
                <td style="font-size:17px;">${moneyHtml(tx.amount)}</td>
                <td style="color:${isDep ? 'var(--cash)' : 'var(--withdrawal)'}; font-weight:600;">
                  ${isDep ? 'Entrée +' : 'Sortie -'}${plainFcfa(tx.amount)}
                </td>
                <td>
                  <button class="btn btn-outline" style="padding:9px 15px; font-size:14px;" onclick="event.stopPropagation(); openTxDrawer('${tx.id}')">
                    Ouvrir
                  </button>
                </td>
              </tr>`;
          })
          .join('');
}

// === VUE 3 : TRÉSORERIE & POINTAGES ===
function renderTreasuryView() {
  renderWalletsCards('treasuryWalletsGrid');

  const labels = {
    cashInjection: "Entrée d'espèces en caisse",
    cashWithdrawal: "Sortie d'espèces / Dépense",
    uvTopUp: 'Recharge directe de puce',
    uvUnload: 'Retrait sur puce marchande',
    rebalanceCashToUv: 'Échange Espèces → Flotte chez grossiste',
    rebalanceUvToCash: 'Échange Flotte → Espèces chez grossiste',
  };

  document.getElementById('treasuryMovementsBody').innerHTML = store.treasuryMovements
    .map((m) => {
      const net = m.networkId ? getNet(m.networkId) : null;
      return `
        <tr>
          <td style="color:var(--ink-muted);">${humanDate(m.date)}</td>
          <td><strong>${labels[m.type] || m.type}</strong></td>
          <td>${net ? `<span class="op-pill ${opBadgeClass(m.networkId)}">${escapeHtml(net.name)}</span>` : 'Tiroir-caisse'}</td>
          <td>${escapeHtml(m.note)}</td>
          <td>${escapeHtml(m.performedBy)}</td>
          <td style="font-size:16.5px;">${moneyHtml(m.amount)}</td>
        </tr>`;
    })
    .join('');

  document.getElementById('closuresListContainer').innerHTML =
    store.cashClosures.length === 0
      ? `<p style="color:var(--ink-muted); font-size:15px; padding:12px 0;">Aucun pointage du soir enregistré pour le moment.</p>`
      : store.cashClosures
          .map((c) => {
            const diff = Number(c.countedCash) - Number(c.expectedCash);
            const ok = Math.abs(diff) < 1;
            return `
              <div style="padding:20px; border:1px solid var(--border); border-radius:20px; margin-bottom:16px; background:var(--surface-soft);">
                <div style="display:flex; justify-content:space-between; align-items:center; gap:12px;">
                  <strong style="font-size:16px;">${ok ? '✅ Caisse parfaitement juste' : `⚠️ Écart observé : ${diff > 0 ? '+' : ''}${plainFcfa(diff, false)}`}</strong>
                  <span style="font-size:13.5px; color:var(--ink-muted);">${humanDate(c.date)}</span>
                </div>
                <div style="font-size:14.5px; color:var(--ink-muted); margin-top:8px;">
                  Billets comptés : <strong>${plainFcfa(c.countedCash)}</strong> (Attendu : ${plainFcfa(c.expectedCash)}) • Par ${escapeHtml(c.closedBy)}
                </div>
                ${c.notes ? `<div style="font-size:14px; margin-top:6px; color:var(--ink);">« ${escapeHtml(c.notes)} »</div>` : ''}
              </div>`;
          })
          .join('');
}

// === VUE 4 : BOUTIQUES & GÉRANTS ===
function renderAgentsView() {
  document.getElementById('agentsGridContainer').innerHTML = store.agents
    .map((ag) => {
      const agTxs = activeTxs().filter((t) => t.agentId === ag.id || t.agentName === ag.name);
      const vol = agTxs.reduce((s, t) => s + t.amount, 0);
      const comm = agTxs.reduce((s, t) => s + (t.commission || 0), 0);
      const initials = ag.name
        .split(' ')
        .map((w) => w[0])
        .slice(0, 2)
        .join('')
        .toUpperCase();

      return `
        <div class="card agent-card" style="${!ag.isActive ? 'opacity:0.6;' : ''}">
          <div class="agent-header">
            <div class="avatar">${escapeHtml(initials)}</div>
            <div style="flex:1;">
              <div style="display:flex; align-items:center; justify-content:space-between; gap:8px;">
                <h3 style="font-size:19px; font-weight:700;">${escapeHtml(ag.name)}</h3>
                <span class="badge ${ag.isActive ? 'badge-kyc' : 'badge-cancelled'}">
                  ${ag.isActive ? 'En activité' : 'En pause'}
                </span>
              </div>
              <div style="font-size:15px; color:var(--primary); font-weight:600; margin-top:3px;">${escapeHtml(ag.kioskName)}</div>
              <div style="font-size:14px; color:var(--ink-muted); margin-top:3px;">📞 ${escapeHtml(ag.phone)}</div>
            </div>
          </div>

          <div class="agent-metrics">
            <div>
              <div style="font-size:13px; color:var(--ink-muted);">Clients servis</div>
              <div style="font-size:20px; font-weight:700; margin-top:3px;">${agTxs.length}</div>
            </div>
            <div>
              <div style="font-size:13px; color:var(--ink-muted);">Montant traité</div>
              <div style="font-size:15.5px; font-weight:700; margin-top:5px;">${plainFcfa(vol)}</div>
            </div>
            <div>
              <div style="font-size:13px; color:var(--ink-muted);">Gains générés</div>
              <div style="font-size:15.5px; font-weight:700; color:var(--cash); margin-top:5px;">+${plainFcfa(comm)}</div>
            </div>
          </div>

          <div style="display:flex; justify-content:space-between; align-items:center; font-size:14px; color:var(--ink-muted); flex-wrap:wrap; gap:10px;">
            <span>Vu : ${humanDate(ag.lastSeen)}</span>
            <div style="display:flex; gap:10px;">
              <button class="btn btn-outline" style="padding:9px 15px; font-size:14px;" onclick="openAgentModal('${ag.id}')">Modifier</button>
              <button class="btn ${ag.isActive ? 'btn-danger' : 'btn-deposit'}" style="padding:9px 15px; font-size:14px;" onclick="toggleAgentStatus('${ag.id}')">
                ${ag.isActive ? 'Mettre en pause' : 'Réactiver'}
              </button>
            </div>
          </div>
        </div>`;
    })
    .join('');
}

// === VUE 5 : CARNET DES CLIENTS ===
function renderCustomersView() {
  const q = (document.getElementById('customerSearchInput')?.value || '').toLowerCase().trim();
  const map = new Map();

  for (const tx of activeTxs()) {
    const key = String(tx.customerPhone || '').replace(/\s+/g, '');
    if (!key) continue;
    if (!map.has(key)) {
      map.set(key, {
        phone: tx.customerPhone,
        name: tx.customerName || 'Client de passage',
        cnib: tx.cnibNumber || '',
        networkId: tx.networkId,
        count: 0,
        volume: 0,
        lastVisit: tx.date,
      });
    }
    const c = map.get(key);
    c.count += 1;
    c.volume += tx.amount;
    if (tx.customerName && c.name === 'Client de passage') c.name = tx.customerName;
    if (tx.cnibNumber && !c.cnib) c.cnib = tx.cnibNumber;
    if (new Date(tx.date) > new Date(c.lastVisit)) c.lastVisit = tx.date;
  }

  const customers = [...map.values()]
    .filter((c) => {
      if (!q) return true;
      return `${c.name} ${c.phone} ${c.cnib}`.toLowerCase().includes(q);
    })
    .sort((a, b) => b.volume - a.volume);

  document.getElementById('customersTableBody').innerHTML = customers
    .map((c) => {
      const net = getNet(c.networkId);
      return `
        <tr>
          <td style="font-weight:700; font-size:16px;">${escapeHtml(c.name)}</td>
          <td>${escapeHtml(c.phone)}</td>
          <td><span class="op-pill ${opBadgeClass(c.networkId)}">${escapeHtml(net.name)}</span></td>
          <td>${c.cnib ? `<span class="ref-tag">${escapeHtml(c.cnib)}</span>` : '—'}</td>
          <td>
            ${
              c.cnib
                ? `<span class="badge badge-kyc">✓ Identité complète</span>`
                : `<span class="badge badge-warn">CNIB à demander</span>`
            }
          </td>
          <td><strong>${c.count}</strong> passage${c.count > 1 ? 's' : ''}</td>
          <td style="font-size:16.5px;">${moneyHtml(c.volume)}</td>
          <td style="color:var(--ink-muted);">${humanDate(c.lastVisit)}</td>
        </tr>`;
    })
    .join('');
}

// === VUE 6 : RÉGLAGES OPÉRATEURS ===
function renderSettingsView() {
  document.getElementById('setShopName').value = store.settings.shopName || '';
  document.getElementById('setOwnerName').value = store.settings.ownerName || '';
  document.getElementById('setCnibThreshold').value = store.settings.cnibThreshold || 50000;
  document.getElementById('setAdminPin').value = store.settings.adminPin || 'admin123';

  document.getElementById('operatorsConfigContainer').innerHTML = store.networks
    .map(
      (n) => `
      <div class="card">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:22px;">
          <span class="op-pill ${opBadgeClass(n.id)}" style="font-size:15.5px;">
            <span class="dot" style="background:${opColor(n.id)}"></span>
            ${escapeHtml(n.name)}
          </span>
          <label style="display:flex; align-items:center; gap:8px; font-size:14.5px; font-weight:600; cursor:pointer;">
            <input type="checkbox" ${n.isActive ? 'checked' : ''} onchange="toggleNetworkActive('${n.id}', this.checked)" />
            En service
          </label>
        </div>

        <form onsubmit="saveOperatorConfig(event, '${n.id}')">
          <div class="form-row">
            <div class="form-group">
              <label>M'alerter en dessous de (FCFA)</label>
              <input type="number" name="threshold" value="${n.minAlertThreshold}" required />
            </div>
            <div class="form-group">
              <label>Gain moyen (%)</label>
              <input type="number" step="0.05" name="rate" value="${n.commissionRate}" required />
            </div>
          </div>
          <div class="form-group">
            <label>Code USSD pour un dépôt</label>
            <input type="text" name="depUssd" value="${escapeHtml(n.depositUssdTemplate)}" required />
          </div>
          <div class="form-group">
            <label>Code USSD pour un retrait</label>
            <input type="text" name="witUssd" value="${escapeHtml(n.withdrawalUssdTemplate)}" required />
          </div>
          <button type="submit" class="btn btn-outline" style="width:100%;">Enregistrer pour ${escapeHtml(n.shortName)}</button>
        </form>
      </div>`
    )
    .join('');
}

// === FICHE LATÉRALE DÉTAILLÉE & ANNULATION ===
function openTxDrawer(txId) {
  const tx = store.transactions.find((t) => t.id === txId);
  if (!tx) return;
  const net = getNet(tx.networkId);
  const isDep = tx.type === 'deposit';
  const cancelled = tx.status === 'cancelled';

  const drawer = document.getElementById('txDrawer');
  drawer.innerHTML = `
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:26px;">
      <h2 style="font-size:22px; font-weight:700;">Fiche de l'opération</h2>
      <button class="btn-icon" onclick="closeOverlays()">✕</button>
    </div>

    <div style="padding:28px 24px; border-radius:24px; background:var(--surface-soft); border:1px solid var(--border); text-align:center; margin-bottom:26px;">
      <span class="op-pill ${opBadgeClass(tx.networkId)}">${escapeHtml(net.name)}</span>
      <div style="font-size:34px; margin:16px 0 10px; ${cancelled ? 'text-decoration:line-through; opacity:0.5;' : ''}">
        ${moneyHtml(tx.amount, '', false)}
      </div>
      <span class="badge ${cancelled ? 'badge-cancelled' : isDep ? 'badge-deposit' : 'badge-withdrawal'}">
        ${cancelled ? 'Opération annulée' : isDep ? 'Dépôt effectué par le client' : 'Retrait remis au client'}
      </span>
      ${
        cancelled && tx.cancelReason
          ? `<div style="margin-top:14px; font-size:14.5px; color:var(--danger); font-weight:600;">Raison : ${escapeHtml(tx.cancelReason)}</div>`
          : ''
      }
    </div>

    <div>
      <div class="detail-row">
        <span style="color:var(--ink-muted);">Nom du client</span>
        <strong>${escapeHtml(tx.customerName || 'Client de passage')}</strong>
      </div>
      <div class="detail-row">
        <span style="color:var(--ink-muted);">Numéro de téléphone</span>
        <strong>${escapeHtml(tx.customerPhone)}</strong>
      </div>
      <div class="detail-row">
        <span style="color:var(--ink-muted);">Pièce d'identité CNIB</span>
        <strong>${escapeHtml(tx.cnibNumber || 'Non renseignée')}</strong>
      </div>
      <div class="detail-row">
        <span style="color:var(--ink-muted);">Effet dans le tiroir-caisse</span>
        <strong style="color:${isDep ? 'var(--cash)' : 'var(--withdrawal)'};">${isDep ? '+' : '-'}${plainFcfa(tx.amount, false)}</strong>
      </div>
      <div class="detail-row">
        <span style="color:var(--ink-muted);">Effet sur la puce ${escapeHtml(net.shortName)}</span>
        <strong>${isDep ? '-' : '+'}${plainFcfa(tx.amount, false)}</strong>
      </div>
      <div class="detail-row">
        <span style="color:var(--ink-muted);">Gain pour la boutique</span>
        <strong style="color:var(--cash);">+${plainFcfa(tx.commission || 0, false)}</strong>
      </div>
      <div class="detail-row">
        <span style="color:var(--ink-muted);">Accueilli par</span>
        <strong>${escapeHtml(tx.agentName)}</strong>
      </div>
      <div class="detail-row" style="border-bottom:none;">
        <span style="color:var(--ink-muted);">Moment & Référence</span>
        <strong>${humanDate(tx.date)} (${escapeHtml(tx.reference || tx.id)})</strong>
      </div>
    </div>

    ${
      !cancelled
        ? `
      <div style="margin-top:32px; padding-top:24px; border-top:1px solid var(--border);">
        <label style="display:block; font-size:14.5px; font-weight:600; color:var(--ink); margin-bottom:10px;">
          Une erreur sur cette opération ?
        </label>
        <input type="text" id="cancelReasonInput" class="input-control" style="width:100%; margin-bottom:14px;" placeholder="Expliquez brièvement la raison de l'annulation..." />
        <button class="btn btn-danger" style="width:100%;" onclick="cancelTransactionAdmin('${tx.id}')">
          ↩️ Annuler l'opération et rétablir les soldes
        </button>
      </div>`
        : ''
    }
  `;

  document.getElementById('backdrop').classList.add('open');
  drawer.classList.add('open');
}

async function cancelTransactionAdmin(txId) {
  const tx = store.transactions.find((t) => t.id === txId);
  if (!tx || tx.status === 'cancelled') return;
  const reason = (document.getElementById('cancelReasonInput')?.value || '').trim();
  if (!reason) {
    showToast("Merci d'indiquer la raison de l'annulation.", true);
    return;
  }

  const net = store.networks.find((n) => n.id === tx.networkId);
  if (tx.type === 'deposit') {
    store.cashBalance = Math.max(0, store.cashBalance - tx.amount);
    if (net) net.currentBalance += tx.amount;
  } else {
    store.cashBalance += tx.amount;
    if (net) net.currentBalance = Math.max(0, net.currentBalance - tx.amount);
  }

  tx.status = 'cancelled';
  tx.cancelReason = reason;
  await saveState();
  closeOverlays();
  showToast('Opération annulée : la caisse et la puce ont été rétablies ✓');
}

// === FENÊTRES MODALES AÉRÉES ===
function openModalHtml(html) {
  const modal = document.getElementById('dynamicModal');
  modal.innerHTML = html;
  document.getElementById('backdrop').classList.add('open');
  modal.classList.add('open');
}

function closeOverlays() {
  document.getElementById('backdrop').classList.remove('open');
  document.getElementById('txDrawer').classList.remove('open');
  document.getElementById('dynamicModal').classList.remove('open');
}

function openNewTxModal() {
  openModalHtml(`
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:24px;">
      <div>
        <h2 style="font-size:23px; font-weight:700;">Nouvelle opération</h2>
        <p style="font-size:14.5px; color:var(--ink-muted); margin-top:3px;">Les soldes caisse et puce s'ajustent automatiquement</p>
      </div>
      <button class="btn-icon" onclick="closeOverlays()">✕</button>
    </div>
    <form onsubmit="submitAdminTx(event)">
      <div class="form-row">
        <div class="form-group">
          <label>Que souhaite faire le client ?</label>
          <select id="mTxType" required>
            <option value="deposit">Faire un dépôt (il remet des espèces)</option>
            <option value="withdrawal">Faire un retrait (vous lui remettez des espèces)</option>
          </select>
        </div>
        <div class="form-group">
          <label>Sur quel réseau ?</label>
          <select id="mTxNet" required>
            ${store.networks
              .filter((n) => n.isActive)
              .map((n) => `<option value="${n.id}">${escapeHtml(n.name)} (${plainFcfa(n.currentBalance, false)})</option>`)
              .join('')}
          </select>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>Numéro du client</label>
          <input type="text" id="mTxPhone" placeholder="Ex : 76 45 12 89" oninput="autoFillModalClient(this.value)" required />
        </div>
        <div class="form-group">
          <label>Nom & prénom du client</label>
          <input type="text" id="mTxName" placeholder="Ex : Salif Kaboré" />
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>Montant en FCFA</label>
          <input type="number" id="mTxAmount" min="100" step="50" placeholder="Ex : 25000" required />
        </div>
        <div class="form-group">
          <label>Numéro de sa CNIB</label>
          <input type="text" id="mTxCnib" placeholder="Ex : B14829104" />
        </div>
      </div>
      <div class="form-group">
        <label>Boutique concernée</label>
        <select id="mTxAgent">
          <option value="${escapeHtml(store.settings.ownerName)}">Direction (${escapeHtml(store.settings.ownerName)})</option>
          ${store.agents.map((a) => `<option value="${escapeHtml(a.name)}">${escapeHtml(a.name)} — ${escapeHtml(a.kioskName)}</option>`).join('')}
        </select>
      </div>
      <button type="submit" class="btn btn-primary" style="width:100%; padding:15px; font-size:16px; margin-top:6px;">
        Enregistrer l'opération
      </button>
    </form>
  `);
}

function autoFillModalClient(phone) {
  const det = detectOperatorByPhone(phone);
  if (det) {
    const sel = document.getElementById('mTxNet');
    if (sel && [...sel.options].some((o) => o.value === det)) sel.value = det;
  }
  const clean = phone.replace(/\s+/g, '');
  if (clean.length >= 6) {
    const prev = store.transactions.find((t) => String(t.customerPhone).replace(/\s+/g, '') === clean && t.customerName);
    if (prev) {
      const nameEl = document.getElementById('mTxName');
      const cnibEl = document.getElementById('mTxCnib');
      if (nameEl && !nameEl.value) nameEl.value = prev.customerName;
      if (cnibEl && !cnibEl.value && prev.cnibNumber) cnibEl.value = prev.cnibNumber;
    }
  }
}

async function submitAdminTx(e) {
  e.preventDefault();
  const type = document.getElementById('mTxType').value;
  const netId = document.getElementById('mTxNet').value;
  const phone = document.getElementById('mTxPhone').value.trim();
  const name = document.getElementById('mTxName').value.trim();
  const amount = Number(document.getElementById('mTxAmount').value);
  const cnib = document.getElementById('mTxCnib').value.trim();
  const agentName = document.getElementById('mTxAgent').value;

  const net = store.networks.find((n) => n.id === netId);
  if (!net) return;

  if (type === 'deposit') {
    if (net.currentBalance < amount) {
      showToast(`Solde ${net.name} insuffisant (${plainFcfa(net.currentBalance, false)}) !`, true);
      return;
    }
    net.currentBalance -= amount;
    store.cashBalance += amount;
  } else {
    if (store.cashBalance < amount) {
      showToast(`Espèces en caisse insuffisantes (${plainFcfa(store.cashBalance, false)}) !`, true);
      return;
    }
    net.currentBalance += amount;
    store.cashBalance -= amount;
  }

  const pref = netId === 'orange' ? 'OM' : netId === 'moov' ? 'MV' : 'TL';
  const comm = Math.round(amount * (net.commissionRate / 100));

  store.transactions.unshift({
    id: 'tx_' + Date.now(),
    type,
    amount,
    commission: comm,
    date: new Date().toISOString(),
    networkId: netId,
    customerPhone: phone,
    customerName: name,
    cnibNumber: cnib,
    reference: `${pref}-${String(Date.now()).slice(-5)}`,
    agentId: 'admin',
    agentName,
    kioskName: 'Direction Centrale',
    status: 'completed',
  });

  await saveState();
  closeOverlays();
  showToast('Opération bien enregistrée ✓');
}

function openTreasuryModal(defaultType = 'rebalanceCashToUv', preNet = 'orange') {
  openModalHtml(`
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:24px;">
      <div>
        <h2 style="font-size:23px; font-weight:700;">Approvisionnement & Échange</h2>
        <p style="font-size:14.5px; color:var(--ink-muted); margin-top:3px;">Mettez à jour vos espèces ou vos puces marchandes</p>
      </div>
      <button class="btn-icon" onclick="closeOverlays()">✕</button>
    </div>
    <form onsubmit="submitTreasuryMovement(event)">
      <div class="form-group">
        <label>Que souhaitez-vous faire ?</label>
        <select id="trType" onchange="toggleTreasuryNetField()" required>
          <option value="rebalanceCashToUv" ${defaultType === 'rebalanceCashToUv' ? 'selected' : ''}>Donner des espèces au grossiste pour recharger une puce</option>
          <option value="rebalanceUvToCash" ${defaultType === 'rebalanceUvToCash' ? 'selected' : ''}>Échanger du solde puce contre des espèces</option>
          <option value="uvTopUp" ${defaultType === 'uvTopUp' ? 'selected' : ''}>Ajouter directement du solde sur une puce</option>
          <option value="uvUnload" ${defaultType === 'uvUnload' ? 'selected' : ''}>Diminuer le solde d'une puce</option>
          <option value="cashInjection" ${defaultType === 'cashInjection' ? 'selected' : ''}>Ajouter des espèces dans le tiroir-caisse</option>
          <option value="cashWithdrawal" ${defaultType === 'cashWithdrawal' ? 'selected' : ''}>Retirer des espèces (banque ou dépense)</option>
        </select>
      </div>
      <div class="form-group" id="trNetWrap">
        <label>Puce marchande concernée</label>
        <select id="trNet">
          ${store.networks.map((n) => `<option value="${n.id}" ${n.id === preNet ? 'selected' : ''}>${escapeHtml(n.name)} (Disponible : ${plainFcfa(n.currentBalance, false)})</option>`).join('')}
        </select>
      </div>
      <div class="form-group">
        <label>Montant en FCFA</label>
        <input type="number" id="trAmount" min="100" required placeholder="Ex : 200000" />
      </div>
      <div class="form-group">
        <label>Petite note explicative</label>
        <input type="text" id="trNote" required placeholder="Ex : Recharge grossiste du matin" />
      </div>
      <button type="submit" class="btn btn-primary" style="width:100%; padding:15px; font-size:16px;">Valider ce mouvement</button>
    </form>
  `);
  toggleTreasuryNetField();
}

function toggleTreasuryNetField() {
  const t = document.getElementById('trType')?.value;
  const w = document.getElementById('trNetWrap');
  if (!w) return;
  w.style.display = t === 'cashInjection' || t === 'cashWithdrawal' ? 'none' : 'block';
}

async function submitTreasuryMovement(e) {
  e.preventDefault();
  const type = document.getElementById('trType').value;
  const netId = document.getElementById('trNet').value;
  const amount = Number(document.getElementById('trAmount').value);
  const note = document.getElementById('trNote').value.trim();
  const net = store.networks.find((n) => n.id === netId);

  if (type === 'cashInjection') {
    store.cashBalance += amount;
  } else if (type === 'cashWithdrawal') {
    if (store.cashBalance < amount) return showToast('Espèces insuffisantes en caisse !', true);
    store.cashBalance -= amount;
  } else if (type === 'uvTopUp') {
    net.currentBalance += amount;
  } else if (type === 'uvUnload') {
    if (net.currentBalance < amount) return showToast('Solde puce insuffisant !', true);
    net.currentBalance -= amount;
  } else if (type === 'rebalanceCashToUv') {
    if (store.cashBalance < amount) return showToast('Espèces insuffisantes pour cet échange !', true);
    store.cashBalance -= amount;
    net.currentBalance += amount;
  } else if (type === 'rebalanceUvToCash') {
    if (net.currentBalance < amount) return showToast('Solde puce insuffisant !', true);
    net.currentBalance -= amount;
    store.cashBalance += amount;
  }

  store.treasuryMovements.unshift({
    id: 'mov_' + Date.now(),
    type,
    amount,
    networkId: type.includes('cash') && !type.includes('rebalance') ? null : netId,
    note,
    performedBy: store.settings.ownerName || 'Direction',
    date: new Date().toISOString(),
  });

  await saveState();
  closeOverlays();
  showToast('Vos disponibilités ont été mises à jour ✓');
}

function openClosureModal() {
  openModalHtml(`
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
      <h2 style="font-size:23px; font-weight:700;">Pointage de la caisse du soir</h2>
      <button class="btn-icon" onclick="closeOverlays()">✕</button>
    </div>
    <p style="font-size:15.5px; color:var(--ink-muted); margin-bottom:22px;">
      D'après les opérations du jour, le tiroir doit contenir : <strong style="color:var(--ink);">${plainFcfa(store.cashBalance, false)}</strong>
    </p>
    <form onsubmit="submitClosure(event)">
      <div class="form-group">
        <label>Combien avez-vous compté en billets et pièces ? (FCFA)</label>
        <input type="number" id="clsCounted" value="${Math.round(store.cashBalance)}" required />
      </div>
      <div class="form-group">
        <label>Observation éventuelle</label>
        <input type="text" id="clsNotes" placeholder="Ex : Tout est en ordre, coffre fermé" />
      </div>
      <label style="display:flex; align-items:center; gap:10px; font-size:14.5px; margin-bottom:22px; cursor:pointer;">
        <input type="checkbox" id="clsAlign" checked />
        Ajuster automatiquement la caisse sur le montant compté
      </label>
      <button type="submit" class="btn btn-primary" style="width:100%; padding:15px; font-size:16px;">Enregistrer le pointage</button>
    </form>
  `);
}

async function submitClosure(e) {
  e.preventDefault();
  const counted = Number(document.getElementById('clsCounted').value);
  const notes = document.getElementById('clsNotes').value.trim();
  const align = document.getElementById('clsAlign').checked;
  const tToday = todayTxs();

  store.cashClosures.unshift({
    id: 'cls_' + Date.now(),
    date: new Date().toISOString(),
    expectedCash: store.cashBalance,
    countedCash: counted,
    totalUvSnapshot: totalUv(),
    transactionsCount: tToday.length,
    commissionsEarned: tToday.reduce((s, t) => s + (t.commission || 0), 0),
    closedBy: store.settings.ownerName || 'Direction',
    notes,
  });

  if (align) store.cashBalance = counted;
  await saveState();
  closeOverlays();
  showToast('Pointage du soir bien enregistré ✓');
}

// === GESTION ÉQUIPE ===
function openAgentModal(agentId = null) {
  const ex = agentId ? store.agents.find((a) => a.id === agentId) : null;
  openModalHtml(`
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:22px;">
      <h2 style="font-size:23px; font-weight:700;">${ex ? 'Modifier la fiche du gérant' : 'Accueillir un nouveau gérant'}</h2>
      <button class="btn-icon" onclick="closeOverlays()">✕</button>
    </div>
    <form onsubmit="submitAgent(event, '${ex ? ex.id : ''}')">
      <div class="form-group">
        <label>Nom & prénom</label>
        <input type="text" id="agName" value="${escapeHtml(ex?.name || '')}" required />
      </div>
      <div class="form-group">
        <label>Boutique ou guichet confié</label>
        <input type="text" id="agKiosk" value="${escapeHtml(ex?.kioskName || 'Nouveau Guichet')}" required />
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>Numéro de téléphone</label>
          <input type="text" id="agPhone" value="${escapeHtml(ex?.phone || '')}" required />
        </div>
        <div class="form-group">
          <label>E-mail de connexion mobile</label>
          <input type="email" id="agEmail" value="${escapeHtml(ex?.email || '')}" required />
        </div>
      </div>
      <button type="submit" class="btn btn-primary" style="width:100%; padding:15px; font-size:16px;">Enregistrer</button>
    </form>
  `);
}

async function submitAgent(e, existingId) {
  e.preventDefault();
  const payload = {
    name: document.getElementById('agName').value.trim(),
    kioskName: document.getElementById('agKiosk').value.trim(),
    phone: document.getElementById('agPhone').value.trim(),
    email: document.getElementById('agEmail').value.trim(),
  };

  if (existingId) {
    const ag = store.agents.find((a) => a.id === existingId);
    if (ag) Object.assign(ag, payload);
  } else {
    store.agents.push({
      id: 'usr_' + Date.now(),
      ...payload,
      role: 'agent',
      isActive: true,
      lastSeen: new Date().toISOString(),
    });
  }
  await saveState();
  closeOverlays();
  showToast('Fiche du gérant enregistrée ✓');
}

async function toggleAgentStatus(id) {
  const ag = store.agents.find((a) => a.id === id);
  if (!ag) return;
  ag.isActive = !ag.isActive;
  await saveState();
  showToast(ag.isActive ? `${ag.name} est de nouveau actif ✓` : `${ag.name} a été mis en pause`);
}

// === CONFIGURATION OPÉRATEURS & REMISE À ZÉRO ===
async function toggleNetworkActive(netId, active) {
  const net = store.networks.find((n) => n.id === netId);
  if (!net) return;
  net.isActive = active;
  await saveState();
  showToast(`${net.name} ${active ? 'est en service' : 'est mis en pause'}`);
}

async function saveOperatorConfig(e, netId) {
  e.preventDefault();
  const form = e.target;
  const net = store.networks.find((n) => n.id === netId);
  if (!net) return;
  net.minAlertThreshold = Number(form.threshold.value);
  net.commissionRate = Number(form.rate.value);
  net.depositUssdTemplate = form.depUssd.value.trim();
  net.withdrawalUssdTemplate = form.witUssd.value.trim();
  await saveState();
  showToast(`Réglages ${net.name} enregistrés ✓`);
}

function openFreshStartModal() {
  openModalHtml(`
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
      <h2 style="font-size:23px; font-weight:700;">Démarrer avec vos vrais soldes</h2>
      <button class="btn-icon" onclick="closeOverlays()">✕</button>
    </div>
    <p style="font-size:15px; color:var(--ink-muted); margin-bottom:22px;">
      Les exemples de démonstration seront effacés et votre cahier démarrera proprement avec ces montants :
    </p>
    <form onsubmit="confirmFreshStart(event)">
      <div class="form-row">
        <div class="form-group">
          <label>Espèces en caisse (FCFA)</label>
          <input type="number" id="fsCash" value="0" required />
        </div>
        <div class="form-group">
          <label>Solde Orange Money (FCFA)</label>
          <input type="number" id="fsOrange" value="0" required />
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>Solde Moov Money (FCFA)</label>
          <input type="number" id="fsMoov" value="0" required />
        </div>
        <div class="form-group">
          <label>Solde Telecel Money (FCFA)</label>
          <input type="number" id="fsTelecel" value="0" required />
        </div>
      </div>
      <button type="submit" class="btn btn-danger" style="width:100%; padding:15px; font-size:16px;">Lancer ma vraie comptabilité</button>
    </form>
  `);
}

async function confirmFreshStart(e) {
  e.preventDefault();
  store.cashBalance = Number(document.getElementById('fsCash').value) || 0;
  getNet('orange').currentBalance = Number(document.getElementById('fsOrange').value) || 0;
  getNet('moov').currentBalance = Number(document.getElementById('fsMoov').value) || 0;
  getNet('telecel').currentBalance = Number(document.getElementById('fsTelecel').value) || 0;
  store.transactions = [];
  store.treasuryMovements = [];
  store.cashClosures = [];
  await saveState();
  closeOverlays();
  showToast('Votre nouvelle comptabilité est prête ✓');
}

// === NAVIGATION & PARTAGE ===
function switchView(viewName) {
  activeView = viewName;
  document.querySelectorAll('.nav-btn').forEach((b) => {
    b.classList.toggle('active', b.dataset.view === viewName);
  });
  document.querySelectorAll('.view-section').forEach((sec) => {
    sec.classList.toggle('active', sec.id === `view-${viewName}`);
  });
}

function exportTransactionsCsv() {
  const rows = [
    ['Date', 'Reference', 'Operation', 'Reseau', 'Client', 'Telephone', 'CNIB', 'Montant_FCFA', 'Gain_FCFA', 'Statut', 'Gerant', 'Boutique'],
    ...getFilteredTransactions().map((t) => [
      new Date(t.date).toLocaleString('fr-FR'),
      t.reference || t.id,
      t.type === 'deposit' ? 'Depot client' : 'Retrait client',
      getNet(t.networkId).name,
      t.customerName || 'Client de passage',
      t.customerPhone,
      t.cnibNumber || '',
      t.amount,
      t.commission || 0,
      t.status === 'cancelled' ? 'Annulee' : 'Validee',
      t.agentName || '',
      t.kioskName || '',
    ]),
  ];
  const csv = '\uFEFF' + rows.map((r) => r.map((v) => `"${String(v).replace(/"/g, '""')}"`).join(';')).join('\n');
  const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = `cahier_operations_${new Date().toISOString().slice(0, 10)}.csv`;
  a.click();
  showToast('Fichier Excel téléchargé ✓');
}

function copyWhatsAppSummary() {
  const tToday = todayTxs();
  const dep = tToday.filter((t) => t.type === 'deposit').reduce((s, t) => s + t.amount, 0);
  const wit = tToday.filter((t) => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0);
  const comm = tToday.reduce((s, t) => s + (t.commission || 0), 0);

  const report = [
    `🌿 *Point de la journée — ${store.settings.shopName}*`,
    `📅 ${fullNiceToday()}`,
    ``,
    `💼 *Total général :* ${plainFcfa(totalCapital(), false)}`,
    `💵 *Espèces en caisse :* ${plainFcfa(store.cashBalance, false)}`,
    ...store.networks.map((n) => `📱 *${n.name} :* ${plainFcfa(n.currentBalance, false)}`),
    ``,
    `🤝 *Activité du jour (${tToday.length} clients servis)*`,
    `• Dépôts reçus : ${plainFcfa(dep, false)}`,
    `• Retraits remis : ${plainFcfa(wit, false)}`,
    `• Gains du jour : +${plainFcfa(comm, false)}`,
  ].join('\n');

  navigator.clipboard?.writeText(report);
  openModalHtml(`
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
      <h2 style="font-size:22px; font-weight:700;">Bilan prêt à envoyer</h2>
      <button class="btn-icon" onclick="closeOverlays()">✕</button>
    </div>
    <pre style="background:var(--surface-soft); padding:22px; border-radius:18px; border:1px solid var(--border); white-space:pre-wrap; font-family:inherit; font-size:15px; line-height:1.7;">${escapeHtml(report)}</pre>
    <p style="font-size:14px; color:var(--cash); font-weight:600; margin-top:16px;">✓ Ce texte a été copié : vous pouvez le coller directement dans WhatsApp.</p>
  `);
}

document.addEventListener('DOMContentLoaded', async () => {
  await loadState();

  if (sessionStorage.getItem('ft_admin_logged') === '1') {
    document.getElementById('authOverlay').classList.add('hidden');
  }

  document.getElementById('loginForm').addEventListener('submit', (e) => {
    e.preventDefault();
    const pass = document.getElementById('loginPassword').value;
    if (pass === (store.settings.adminPin || 'admin123') || pass === 'admin') {
      sessionStorage.setItem('ft_admin_logged', '1');
      document.getElementById('authOverlay').classList.add('hidden');
      showToast(`Ravi de vous revoir, ${store.settings.ownerName} ☀️`);
    } else {
      showToast('Ce code secret ne correspond pas.', true);
    }
  });

  document.getElementById('logoutBtn').addEventListener('click', () => {
    sessionStorage.removeItem('ft_admin_logged');
    document.getElementById('authOverlay').classList.remove('hidden');
  });

  document.querySelectorAll('.nav-btn').forEach((btn) => {
    btn.addEventListener('click', () => switchView(btn.dataset.view));
  });

  document.getElementById('togglePrivacyBtn').addEventListener('click', () => {
    amountsVisible = !amountsVisible;
    renderAll();
  });

  document.getElementById('toggleThemeBtn').addEventListener('click', () => {
    const html = document.documentElement;
    const next = html.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
    html.setAttribute('data-theme', next);
    document.getElementById('toggleThemeBtn').textContent = next === 'dark' ? '☀️' : '🌙';
  });

  document.getElementById('newTxTopBtn').addEventListener('click', openNewTxModal);
  document.getElementById('exportReportBtn').addEventListener('click', copyWhatsAppSummary);
  document.getElementById('exportCsvBtn').addEventListener('click', exportTransactionsCsv);
  document.getElementById('backdrop').addEventListener('click', closeOverlays);

  document.getElementById('globalSearchInput').addEventListener('input', (e) => {
    const val = e.target.value;
    document.getElementById('txSearchInput').value = val;
    if (val.trim().length > 0 && activeView !== 'transactions') {
      switchView('transactions');
    }
    renderTransactionsView();
  });

  ['txSearchInput', 'txNetworkFilter', 'txTypeFilter', 'txAuditFilter', 'txAgentFilter'].forEach((id) => {
    document.getElementById(id).addEventListener('input', renderTransactionsView);
    document.getElementById(id).addEventListener('change', renderTransactionsView);
  });
  document.getElementById('customerSearchInput').addEventListener('input', renderCustomersView);

  document.getElementById('generalSettingsForm').addEventListener('submit', async (e) => {
    e.preventDefault();
    store.settings.shopName = document.getElementById('setShopName').value.trim();
    store.settings.ownerName = document.getElementById('setOwnerName').value.trim();
    store.settings.cnibThreshold = Number(document.getElementById('setCnibThreshold').value) || 50000;
    store.settings.adminPin = document.getElementById('setAdminPin').value.trim() || 'admin123';
    await saveState();
    showToast('Vos préférences ont bien été enregistrées ✓');
  });

  document.getElementById('backupJsonBtn').addEventListener('click', () => {
    const blob = new Blob([JSON.stringify(store, null, 2)], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `sauvegarde_fasotransfert_${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    showToast('Copie de sauvegarde téléchargée ✓');
  });

  document.getElementById('restoreJsonInput').addEventListener('change', (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = async () => {
      try {
        const parsed = JSON.parse(reader.result);
        if (parsed && Array.isArray(parsed.networks) && Array.isArray(parsed.transactions)) {
          store = parsed;
          await saveState();
          showToast('Sauvegarde restaurée avec succès ✓');
        } else {
          showToast('Ce fichier de sauvegarde est invalide.', true);
        }
      } catch (_) {
        showToast('Impossible de lire ce fichier.', true);
      }
    };
    reader.readAsText(file);
  });

  renderAll();
});
