#include <string>
#include <vector>

std::string reserveSeats(const std::vector<std::string>& seatIds);
bool chargeWallet(int amount);

// BUG: if payment fails after seats were successfully reserved, the
// seats are never released back.
std::string checkout(const std::vector<std::string>& seatIds, int cost) {
    std::string reserveResult = reserveSeats(seatIds);
    if (reserveResult != "RESERVED") return "SEATS_UNAVAILABLE";

    bool paymentOk = chargeWallet(cost);
    if (!paymentOk) return "PAYMENT_FAILED";

    return "SUCCESS";
}
