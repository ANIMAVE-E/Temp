const { round2 } = require('../utils/round');

function applyDiscount(amount, discountPercent) {
  return round2(amount * (1 - discountPercent / 100));
}

module.exports = { applyDiscount };
