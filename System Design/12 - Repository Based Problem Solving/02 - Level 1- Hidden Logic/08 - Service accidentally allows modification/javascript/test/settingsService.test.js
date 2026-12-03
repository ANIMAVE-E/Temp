const { SettingsRepository } = require('./repositories/SettingsRepository');
const { SettingsService } = require('./services/SettingsService');
const { createSetting } = require('./models/Setting');

function runCase(id, settings, key, newValue, role, expected) {
  const repo = new SettingsRepository();
  for (const s of settings) repo.save(createSetting(s.key, s.value));
  const svc = new SettingsService(repo);
  const result = svc.updateSetting(key, newValue, role);
  return result === expected;
}

const cases = [
  { id: 'P1', settings: [{key:'maxUsers', value:'10'}], key:'maxUsers', newValue:'20', role:'ADMIN', expected: 'UPDATED' },
  { id: 'F1', settings: [{key:'maxUsers', value:'10'}], key:'maxUsers', newValue:'999', role:'VIEWER', expected: 'FORBIDDEN' },
  { id: 'F2', settings: [], key:'maxUsers', newValue:'20', role:'ADMIN', expected: 'NOT_FOUND' },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.settings, c.key, c.newValue, c.role, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
