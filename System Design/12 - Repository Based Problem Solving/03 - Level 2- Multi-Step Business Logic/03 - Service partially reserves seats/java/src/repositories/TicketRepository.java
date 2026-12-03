import java.util.*;

class TicketRepository {
  Set<String> reservedTickets = new HashSet<>();
  boolean isAvailable(String ticketId) { return !reservedTickets.contains(ticketId); }
  void reserve(String ticketId) { reservedTickets.add(ticketId); }
  void release(String ticketId) { reservedTickets.remove(ticketId); }
}
