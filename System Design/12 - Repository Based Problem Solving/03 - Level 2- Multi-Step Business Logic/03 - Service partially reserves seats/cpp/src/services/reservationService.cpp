#include <string>
#include <vector>

bool isTicketAvailable(const std::string& ticketId);
void reserveTicket(const std::string& ticketId);
void releaseTicket(const std::string& ticketId);

// BUG: the rollback loop skips the FIRST ticket it reserved (starts
// undoing from index 1 instead of index 0), so that one ticket stays
// incorrectly reserved even though the whole request was reported as
// failed.
std::string reserveTickets(const std::vector<std::string>& ticketIds) {
    std::vector<std::string> reservedSoFar;
    for (auto& ticketId : ticketIds) {
        if (!isTicketAvailable(ticketId)) {
            for (size_t i = 1; i < reservedSoFar.size(); i++) {
                releaseTicket(reservedSoFar[i]);
            }
            return "FAILED";
        }
        reserveTicket(ticketId);
        reservedSoFar.push_back(ticketId);
    }
    return "RESERVED";
}
