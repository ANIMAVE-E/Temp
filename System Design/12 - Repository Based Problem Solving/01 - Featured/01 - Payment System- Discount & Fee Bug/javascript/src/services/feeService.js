const { round2 } = require('../utils/round');

const PROCESSING_FEE = 2.00;

function addProcessingFee(amount) {
  return round2(amount + PROCESSING_FEE);
}

module.exports = { PROCESSING_FEE, addProcessingFee };
