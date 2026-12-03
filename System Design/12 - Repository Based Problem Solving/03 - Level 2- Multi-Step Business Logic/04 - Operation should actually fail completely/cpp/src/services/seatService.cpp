#include <string>
#include <vector>

bool isSeatAvailable(const std::string& seatId);
void reserveSeat(const std::string& seatId);
void releaseSeat(const std::string& seatId);

std::string reserveSeats(const std::vector<std::string>& seatIds) {
    for (auto& seatId : seatIds) {
        if (!isSeatAvailable(seatId)) return "FAILED";
    }
    for (auto& seatId : seatIds) {
        reserveSeat(seatId);
    }
    return "RESERVED";
}

void releaseSeats(const std::vector<std::string>& seatIds) {
    for (auto& seatId : seatIds) {
        releaseSeat(seatId);
    }
}
