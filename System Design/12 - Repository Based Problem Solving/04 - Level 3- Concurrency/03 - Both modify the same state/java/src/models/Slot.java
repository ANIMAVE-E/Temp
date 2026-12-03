class Slot {
  String id;
  String status;

  Slot(String id) {
    this.id = id;
    this.status = SlotStatus.AVAILABLE;
  }
}
