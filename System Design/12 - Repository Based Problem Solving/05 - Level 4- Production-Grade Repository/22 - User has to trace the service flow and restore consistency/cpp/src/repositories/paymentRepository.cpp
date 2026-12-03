#include <string>
#include <map>

std::map<std::string, std::string>& getPaymentStatuses() {
    static std::map<std::string, std::string> statuses;
    return statuses;
}

void resetPayments() {
    getPaymentStatuses().clear();
}

bool chargeCard(const std::string& orderId, int amount, bool cardIsValid) {
    return cardIsValid && amount > 0;
}

void recordPaymentStatus(const std::string& orderId, const std::string& status) {
    getPaymentStatuses()[orderId] = status;
}

bool getPaymentStatus(const std::string& orderId, std::string& out) {
    auto it = getPaymentStatuses().find(orderId);
    if (it == getPaymentStatuses().end()) return false;
    out = it->second;
    return true;
}
