#include <string>

struct Seat { std::string id, status, reservedBy; };

bool findSeat(const std::string& id, Seat& out);
void saveSeat(const std::string& id, const std::string& status, const std::string& reservedBy);

// BUG: applies regardless of the seat's current status, so an
// already-reserved seat can be silently reserved again.
std::string reserveSeat(const std::string& seatId, const std::string& userId) {
    Seat seat;
    if (!findSeat(seatId, seat)) return "NOT_FOUND";
    saveSeat(seat.id, "RESERVED", userId);
    return "RESERVED";
}
