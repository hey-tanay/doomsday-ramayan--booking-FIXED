const test = require('node:test');
const assert = require('node:assert/strict');
const app = require('../server');

async function withServer(run) {
  const server = app.listen(0);
  const { port } = server.address();
  try { await run(`http://127.0.0.1:${port}`); }
  finally { await new Promise((resolve) => server.close(resolve)); }
}

test('GET /health returns healthy status', async () => {
  await withServer(async (base) => {
    const response = await fetch(`${base}/health`);
    const body = await response.json();
    assert.equal(response.status, 200);
    assert.equal(body.status, 'healthy');
    assert.equal(body.application, 'employee-management');
  });
});

test('POST /employees validates required fields', async () => {
  await withServer(async (base) => {
    const response = await fetch(`${base}/employees`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ name: 'Ulhas' })
    });
    assert.equal(response.status, 400);
  });
});

test('POST and GET /employees work in demo mode', async () => {
  await withServer(async (base) => {
    const create = await fetch(`${base}/employees`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: 'Test Engineer', department: 'Platform' })
    });
    assert.equal(create.status, 201);
    const list = await fetch(`${base}/employees`);
    const employees = await list.json();
    assert.ok(employees.some((employee) => employee.name === 'Test Engineer'));
  });
});
