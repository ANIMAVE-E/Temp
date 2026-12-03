#include <string>
#include <map>

struct Order {
    std::string status;
    std::string customerName;
    int amountPaid;
    bool hasCustomerName;
};

std::map<std::string, Order>& getOrders() {
    static std::map<std::string, Order> orders;
    return orders;
}

void resetOrders() {
    getOrders().clear();
}

void createOrder(const std::string& orderId, const std::string& customerName) {
    getOrders()[orderId] = Order{"PENDING", customerName, 0, true};
}

Order getOrder(const std::string& orderId) {
    return getOrders()[orderId];
}

void saveOrder(const std::string& orderId, const Order& order) {
    getOrders()[orderId] = order;
}
