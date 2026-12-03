#include <string>
#include <vector>

bool isSeatAvailable(const std::string& seatId);
void reserveSeat(const std::string& seatId);

// BUG: reserves each seat as it goes, instead of checking that every
// requested seat is available BEFORE reserving any of them.
std::string reserveSeats(const std::vector<std::string>& seatIds) {
    bool allOk = true;
    for (auto& seatId : seatIds) {
        if (isSeatAvailable(seatId)) {
            reserveSeat(seatId);
        } else {
            allOk = false;
        }
    }
    return allOk ? "RESERVED" : "FAILED";
}
