#include <string>
#include <map>

std::map<std::string, std::string>& getStatuses() {
    static std::map<std::string, std::string> statuses;
    return statuses;
}

void resetOrders() {
    getStatuses().clear();
}

void setOrderStatus(const std::string& orderId, const std::string& status) {
    getStatuses()[orderId] = status;
}

bool getOrderStatus(const std::string& orderId, std::string& out) {
    auto it = getStatuses().find(orderId);
    if (it == getStatuses().end()) return false;
    out = it->second;
    return true;
}
