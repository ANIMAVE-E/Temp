class Booking {
  int id;
  String slotId;
  String userId;
  String status;

  Booking(int id, String slotId, String userId) {
    this.id = id;
    this.slotId = slotId;
    this.userId = userId;
    this.status = BookingStatus.ACTIVE;
  }
}
