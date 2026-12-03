#include <string>
#include <map>

std::map<std::string, std::string>& getOrderStatuses() {
    static std::map<std::string, std::string> statuses;
    return statuses;
}

void resetOrders() {
    getOrderStatuses().clear();
}

void setOrderStatus(const std::string& orderId, const std::string& status) {
    getOrderStatuses()[orderId] = status;
}

bool getOrderStatus(const std::string& orderId, std::string& out) {
    auto it = getOrderStatuses().find(orderId);
    if (it == getOrderStatuses().end()) return false;
    out = it->second;
    return true;
}
