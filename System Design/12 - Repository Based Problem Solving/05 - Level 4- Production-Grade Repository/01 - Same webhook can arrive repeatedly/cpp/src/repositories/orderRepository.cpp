#include <string>
#include <map>

std::map<std::string, std::string>& getOrders() {
    static std::map<std::string, std::string> orders;
    return orders;
}
int& getTotalRevenueRef() {
    static int totalRevenue = 0;
    return totalRevenue;
}

void resetOrders() {
    getOrders().clear();
    getTotalRevenueRef() = 0;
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

void addRevenue(int amount) {
    getTotalRevenueRef() += amount;
}

int getTotalRevenue() {
    return getTotalRevenueRef();
}
