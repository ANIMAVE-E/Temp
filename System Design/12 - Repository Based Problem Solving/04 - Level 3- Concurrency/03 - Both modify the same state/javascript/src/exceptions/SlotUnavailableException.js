const { DomainException } = require('./DomainException');

class SlotUnavailableException extends DomainException {
  constructor(slotId) {
    super(`Slot ${slotId} is already booked`);
    this.slotId = slotId;
  }
}
module.exports = { SlotUnavailableException };
