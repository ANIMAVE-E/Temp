const { processPayment } = require('./services/paymentService');

const cases = [
  { id: 'P1', amount: 50, region: 'NONE', discount: 0, expected: '52.00' },
  { id: 'P2', amount: 150, region: 'NONE', discount: 0, expected: '152.00' },
  { id: 'F1', amount: 50, region: 'US', discount: 10, expected: '50.60' },
  { id: 'F2', amount: 50, region: 'EU', discount: 10, expected: '56.00' },
  { id: 'F6', amount: 100, region: 'US', discount: 10, expected: '99.20' },
  { id: 'F10', amount: 100, region: 'CA', discount: 10, expected: '103.70' },
  { id: 'F13', amount: 150, region: 'IN', discount: 10, expected: '161.30' },
  { id: 'F17', amount: 200, region: 'EU', discount: 10, expected: '218.00' },
  { id: 'F21', amount: 250, region: 'US', discount: 10, expected: '245.00' },
  { id: 'F25', amount: 250, region: 'CA', discount: 10, expected: '256.25' },
  { id: 'F28', amount: 300, region: 'IN', discount: 10, expected: '320.60' },
  { id: 'F30', amount: 300, region: 'CA', discount: 10, expected: '307.10' },
];

let passed = 0;
for (const c of cases) {
  const actual = processPayment(c.amount, c.region, c.discount).toFixed(2);
  const ok = actual === c.expected;
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
