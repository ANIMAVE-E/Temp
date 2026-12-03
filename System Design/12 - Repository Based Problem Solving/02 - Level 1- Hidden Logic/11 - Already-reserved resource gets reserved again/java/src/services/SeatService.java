class SeatService {
  SeatRepository seatRepository;
  SeatService(SeatRepository seatRepository) { this.seatRepository = seatRepository; }

  String reserveSeat(String seatId, String userId) {
    SeatModel seat = seatRepository.findById(seatId);
    if (seat == null) return "NOT_FOUND";
    seat.status = "RESERVED";
    seat.reservedBy = userId;
    seatRepository.save(seat);
    return "RESERVED";
  }
}
