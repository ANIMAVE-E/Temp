#include <string>
#include <set>

std::set<std::string>& getReservedSeats() {
    static std::set<std::string> reservedSeats;
    return reservedSeats;
}
int& getBalance() {
    static int balance = 0;
    return balance;
}

void resetState(int startingBalance) {
    getReservedSeats().clear();
    getBalance() = startingBalance;
}

bool isSeatAvailable(const std::string& seatId) {
    return getReservedSeats().find(seatId) == getReservedSeats().end();
}
void reserveSeat(const std::string& seatId) {
    getReservedSeats().insert(seatId);
}
void releaseSeat(const std::string& seatId) {
    getReservedSeats().erase(seatId);
}
bool chargeWallet(int amount) {
    if (getBalance() < amount) return false;
    getBalance() -= amount;
    return true;
}
