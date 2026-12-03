#include <string>
#include <map>

struct Order {
    int id;
    std::string productId;
    int qty;
    std::string status;
};

void reduceStock(const std::string& productId, int qty);
void restoreStock(const std::string& productId, int qty);

std::map<int, Order>& getOrders() {
    static std::map<int, Order> orders;
    return orders;
}

int nextOrderId = 1;

int createOrderSvc(const std::string& productId, int qty) {
    reduceStock(productId, qty);
    int id = nextOrderId++;
    getOrders()[id] = Order{id, productId, qty, "CREATED"};
    return id;
}

bool cancelOrder(int orderId) {
    auto it = getOrders().find(orderId);
    if (it == getOrders().end() || it->second.status == "CANCELLED") return false;
    it->second.status = "CANCELLED";
    return true;
}
