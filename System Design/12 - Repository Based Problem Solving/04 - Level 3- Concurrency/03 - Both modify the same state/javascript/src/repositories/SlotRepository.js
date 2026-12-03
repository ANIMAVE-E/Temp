const { createSlot } = require('../models/Slot');
const { SlotStatus } = require('../models/SlotStatus');

class SlotRepository {
  constructor() { this.slots = {}; }
  addSlot(id) { this.slots[id] = createSlot(id); }

  // Simulates an async lookup (e.g. a DB read).
  async findById(id) {
    return new Promise((resolve) => setTimeout(() => resolve(this.slots[id] || null), 10));
  }

  markBooked(id) {
    if (this.slots[id]) this.slots[id].status = SlotStatus.BOOKED;
  }
}
module.exports = { SlotRepository };
