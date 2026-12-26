const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const { app } = require('./server');

function requestJson(server, method, urlPath, body) {
  return new Promise((resolve, reject) => {
    const addr = server.address();
    const payload = body ? JSON.stringify(body) : null;
    const req = http.request(
      {
        hostname: '127.0.0.1',
        port: addr.port,
        path: urlPath,
        method,
        headers: {
          'Content-Type': 'application/json',
          ...(payload ? { 'Content-Length': Buffer.byteLength(payload) } : {}),
        },
      },
      (res) => {
        let raw = '';
        res.on('data', (chunk) => (raw += chunk));
        res.on('end', () => {
          resolve({ status: res.statusCode, data: JSON.parse(raw) });
        });
      }
    );
    req.on('error', reject);
    if (payload) req.write(payload);
    req.end();
  });
}

test('VelvetCart Backend API health, auth, products & coupons', async () => {
  const dataFile = path.join(__dirname, 'data.json');
  if (fs.existsSync(dataFile)) fs.unlinkSync(dataFile);

  const server = app.listen(0);
  try {
    const health = await requestJson(server, 'GET', '/api/health');
    assert.equal(health.status, 200);
    assert.equal(health.data.status, 'ok');

    const reg = await requestJson(server, 'POST', '/api/auth/register', {
      name: 'Riya Kapoor',
      email: 'riya@velvetcart.in',
      password: 'Password123',
      styleVibe: 'Clean Girl Aesthetic',
    });
    assert.equal(reg.status, 201);
    assert.equal(reg.data.user.email, 'riya@velvetcart.in');

    const login = await requestJson(server, 'POST', '/api/auth/login', {
      email: 'riya@velvetcart.in',
      password: 'Password123',
    });
    assert.equal(login.status, 200);
    assert.ok(login.data.token);

    const prods = await requestJson(server, 'GET', '/api/products');
    assert.equal(prods.status, 200);
    assert.ok(prods.data.products.length >= 3);

    const coupons = await requestJson(server, 'GET', '/api/coupons?store=nykaa');
    assert.equal(coupons.status, 200);
    assert.equal(coupons.data.coupons[0].code, 'PINKGLOW400');
  } finally {
    server.close();
    if (fs.existsSync(dataFile)) fs.unlinkSync(dataFile);
  }
});
