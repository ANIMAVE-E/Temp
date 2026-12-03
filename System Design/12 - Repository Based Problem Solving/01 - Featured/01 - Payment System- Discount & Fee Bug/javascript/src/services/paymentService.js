const { calculateTax } = require('./taxService');
const { applyDiscount } = require('./discountService');
const { addProcessingFee } = require('./feeService');
const { round2 } = require('../utils/round');

function processPayment(amount, region, discountPercent) {
  const amountWithFee = addProcessingFee(amount);
  const tax = calculateTax(amountWithFee, region);
  const totalWithTax = round2(amountWithFee + tax);
  const finalAmount = applyDiscount(totalWithTax, discountPercent);
  return finalAmount;
}

module.exports = { processPayment };
