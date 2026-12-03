#include <string>
#include <set>

std::set<std::string>& getReservedSeats() {
    static std::set<std::string> reservedSeats;
    return reservedSeats;
}

void resetSeats() {
    getReservedSeats().clear();
}

bool isSeatAvailable(const std::string& seatId) {
    return getReservedSeats().find(seatId) == getReservedSeats().end();
}

void reserveSeat(const std::string& seatId) {
    getReservedSeats().insert(seatId);
}
