#include <iostream>
#include <string>
#include <vector>

struct Seat { std::string id, status, reservedBy; };

void resetSeats();
void saveSeat(const std::string& id, const std::string& status, const std::string& reservedBy);
std::string reserveSeat(const std::string& seatId, const std::string& userId);

bool runCase(std::vector<Seat> seats, std::string seatId, std::string userId, std::string expected) {
    resetSeats();
    for (auto& s : seats) saveSeat(s.id, s.status, s.reservedBy);
    std::string result = reserveSeat(seatId, userId);
    return result == expected;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"s1","AVAILABLE",""}}, "s1", "u1", "RESERVED");
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"s1","RESERVED","u1"}}, "s1", "u2", "INVALID_STATE");
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({}, "s1", "u1", "NOT_FOUND");
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
