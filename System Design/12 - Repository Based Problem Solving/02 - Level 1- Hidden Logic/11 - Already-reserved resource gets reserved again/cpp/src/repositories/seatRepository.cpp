#include <string>
#include <map>

struct Seat { std::string id, status, reservedBy; };

std::map<std::string, Seat>& getSeats() {
    static std::map<std::string, Seat> seats;
    return seats;
}

void resetSeats() {
    getSeats().clear();
}

void saveSeat(const std::string& id, const std::string& status, const std::string& reservedBy) {
    getSeats()[id] = Seat{id, status, reservedBy};
}

bool findSeat(const std::string& id, Seat& out) {
    auto& s = getSeats();
    auto it = s.find(id);
    if (it == s.end()) return false;
    out = it->second;
    return true;
}
