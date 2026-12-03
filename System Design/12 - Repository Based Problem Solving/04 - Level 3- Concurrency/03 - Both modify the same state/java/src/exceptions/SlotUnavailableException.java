class SlotUnavailableException extends DomainException {
  String slotId;

  SlotUnavailableException(String slotId) {
    super("Slot " + slotId + " is already booked");
    this.slotId = slotId;
  }
}
