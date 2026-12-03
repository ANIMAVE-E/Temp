const { SlotStatus } = require('./SlotStatus');

function createSlot(id) {
  return { id, status: SlotStatus.AVAILABLE };
}
module.exports = { createSlot };
