const { processPayment } = require('./services/paymentService');

const input = require('fs').readFileSync(0, 'utf8').trim().split('\n');
const [amountStr, region, discountStr] = input[0].split(' ');
console.log(processPayment(parseFloat(amountStr), region, parseFloat(discountStr)).toFixed(2));
