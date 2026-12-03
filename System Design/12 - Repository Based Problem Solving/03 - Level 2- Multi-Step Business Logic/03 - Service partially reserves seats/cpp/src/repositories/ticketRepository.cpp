#include <string>
#include <set>

std::set<std::string>& getReservedTickets() {
    static std::set<std::string> reservedTickets;
    return reservedTickets;
}

void resetTickets() {
    getReservedTickets().clear();
}

bool isTicketAvailable(const std::string& ticketId) {
    return getReservedTickets().find(ticketId) == getReservedTickets().end();
}

void reserveTicket(const std::string& ticketId) {
    getReservedTickets().insert(ticketId);
}

void releaseTicket(const std::string& ticketId) {
    getReservedTickets().erase(ticketId);
}
