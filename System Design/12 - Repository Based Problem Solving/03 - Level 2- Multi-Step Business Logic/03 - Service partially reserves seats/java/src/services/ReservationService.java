import java.util.*;

class ReservationService {
  TicketRepository ticketRepository;
  ReservationService(TicketRepository ticketRepository) { this.ticketRepository = ticketRepository; }

  String reserveTickets(List<String> ticketIds) {
    List<String> reservedSoFar = new ArrayList<>();
    for (String ticketId : ticketIds) {
      if (!ticketRepository.isAvailable(ticketId)) {
        for (int i = 1; i < reservedSoFar.size(); i++) {
          ticketRepository.release(reservedSoFar.get(i));
        }
        return "FAILED";
      }
      ticketRepository.reserve(ticketId);
      reservedSoFar.add(ticketId);
    }
    return "RESERVED";
  }
}
