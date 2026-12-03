#include <string>
#include <map>
#include <set>

std::map<std::string, std::string>& getOrders() {
    static std::map<std::string, std::string> orders;
    return orders;
}
int& getTotalRevenueRef() {
    static int totalRevenue = 0;
    return totalRevenue;
}
std::set<std::string>& getCreditedOrderIds() {
    static std::set<std::string> creditedOrderIds;
    return creditedOrderIds;
}

void resetOrders() {
    getOrders().clear();
    getTotalRevenueRef() = 0;
    getCreditedOrderIds().clear();
}

void createOrder(const std::string& orderId, const std::string& status) {
    getOrders()[orderId] = status;
}

std::string getOrderStatus(const std::string& orderId) {
    auto it = getOrders().find(orderId);
    return it == getOrders().end() ? "" : it->second;
}

void setOrderStatus(const std::string& orderId, const std::string& status) {
    getOrders()[orderId] = status;
}

void addRevenue(const std::string& orderId, int amount) {
    getTotalRevenueRef() += amount;
    getCreditedOrderIds().insert(orderId);
}

bool hasBeenCredited(const std::string& orderId) {
    return getCreditedOrderIds().find(orderId) != getCreditedOrderIds().end();
}

int getTotalRevenue() {
    return getTotalRevenueRef();
}
