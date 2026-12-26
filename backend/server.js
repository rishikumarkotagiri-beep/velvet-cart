const express = require('express');
const cors = require('cors');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

const app = express();
app.use(cors());
app.use(express.json());

const DATA_FILE = path.join(__dirname, 'data.json');

function loadStore() {
  try {
    if (fs.existsSync(DATA_FILE)) {
      return JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
    }
  } catch (_) {}
  return { users: [], alerts: [] };
}

function saveStore(store) {
  try {
    fs.writeFileSync(DATA_FILE, JSON.stringify(store, null, 2));
  } catch (_) {}
}

function hashPassword(password, salt) {
  return crypto.pbkdf2Sync(password, salt, 10000, 32, 'sha256').toString('hex');
}

const SAMPLE_PRODUCTS = [
  {
    id: 'dyson-airwrap',
    title: 'Dyson Airwrap i.d. Multi-Styler & Dryer',
    brand: 'Dyson',
    currentBestPrice: 41900,
    lowestEverPrice: 39900,
    mrp: 49900,
    verdict: 'BUY_NOW',
  },
  {
    id: 'charlotte-pillow-talk',
    title: 'Charlotte Tilbury Matte Revolution — Pillow Talk',
    brand: 'Charlotte Tilbury',
    currentBestPrice: 2890,
    lowestEverPrice: 2650,
    mrp: 3450,
    verdict: 'BUY_NOW',
  },
  {
    id: 'stanley-tumbler',
    title: 'Stanley Quencher H2.0 Tumbler 40oz (Rose Quartz)',
    brand: 'Stanley',
    currentBestPrice: 4199,
    lowestEverPrice: 3299,
    mrp: 4899,
    verdict: 'FAKE_SALE_ALERT',
  },
];

const SAMPLE_COUPONS = [
  { store: 'Nykaa', code: 'PINKGLOW400', discount: 400, minSpend: 2299 },
  { store: 'Myntra', code: 'MYNTRA25', discountPercent: 25, maxDiscount: 750, minSpend: 1799 },
  { store: 'Ajio', code: 'TRENDZ30', discountPercent: 30, maxDiscount: 1000, minSpend: 2499 },
];

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', service: 'velvetcart-api', version: '1.0.0' });
});

app.post('/api/auth/register', (req, res) => {
  const { name, email, password, styleVibe } = req.body || {};
  if (!name || !email || !password || password.length < 6) {
    return res.status(400).json({ error: 'Name, email, and 6+ char password required.' });
  }
  const store = loadStore();
  const cleanEmail = String(email).trim().toLowerCase();
  if (store.users.some((u) => u.email === cleanEmail)) {
    return res.status(409).json({ error: 'Email already registered.' });
  }
  const salt = crypto.randomBytes(16).toString('hex');
  const user = {
    id: `usr_${Date.now()}`,
    name: String(name).trim(),
    email: cleanEmail,
    styleVibe: styleVibe || 'Soft Glam & Chic',
    salt,
    passwordHash: hashPassword(password, salt),
    createdAt: new Date().toISOString(),
  };
  store.users.push(user);
  saveStore(store);
  res.status(201).json({
    token: crypto.randomBytes(24).toString('hex'),
    user: { id: user.id, name: user.name, email: user.email, styleVibe: user.styleVibe },
  });
});

app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body || {};
  const cleanEmail = String(email || '').trim().toLowerCase();
  const store = loadStore();
  const user = store.users.find((u) => u.email === cleanEmail);
  if (!user || hashPassword(String(password || ''), user.salt) !== user.passwordHash) {
    return res.status(401).json({ error: 'Invalid credentials.' });
  }
  res.json({
    token: crypto.randomBytes(24).toString('hex'),
    user: { id: user.id, name: user.name, email: user.email, styleVibe: user.styleVibe },
  });
});

app.get('/api/products', (_req, res) => {
  res.json({ products: SAMPLE_PRODUCTS });
});

app.get('/api/coupons', (req, res) => {
  const store = String(req.query.store || '').toLowerCase();
  const list = store
    ? SAMPLE_COUPONS.filter((c) => c.store.toLowerCase().includes(store))
    : SAMPLE_COUPONS;
  res.json({ coupons: list });
});

app.post('/api/alerts', (req, res) => {
  const { userId, productId, targetPrice } = req.body || {};
  if (!productId || !targetPrice) {
    return res.status(400).json({ error: 'productId and targetPrice required.' });
  }
  const store = loadStore();
  const alert = {
    id: `al_${Date.now()}`,
    userId: userId || 'guest',
    productId,
    targetPrice: Number(targetPrice),
    createdAt: new Date().toISOString(),
  };
  store.alerts.push(alert);
  saveStore(store);
  res.status(201).json({ alert });
});

if (require.main === module) {
  const port = process.env.PORT || 3000;
  app.listen(port, () => {
    console.log(`VelvetCart API listening on http://localhost:${port}`);
  });
}

module.exports = { app };
