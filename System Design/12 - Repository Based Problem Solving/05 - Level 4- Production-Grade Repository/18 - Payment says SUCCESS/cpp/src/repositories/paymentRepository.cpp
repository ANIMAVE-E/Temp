#include <string>
#include <map>

std::map<std::string, std::string>& getStatuses() {
    static std::map<std::string, std::string> statuses;
    return statuses;
}

void resetPayments() {
    getStatuses().clear();
}

// Simulates an actual call to a payment gateway: only a valid card and a
// positive amount result in a real charge going through.
bool chargeCard(const std::string& orderId, int amount, bool cardIsValid) {
    return cardIsValid && amount > 0;
}

void recordPaymentStatus(const std::string& orderId, const std::string& status) {
    getStatuses()[orderId] = status;
}

bool getPaymentStatus(const std::string& orderId, std::string& out) {
    auto it = getStatuses().find(orderId);
    if (it == getStatuses().end()) return false;
    out = it->second;
    return true;
}
