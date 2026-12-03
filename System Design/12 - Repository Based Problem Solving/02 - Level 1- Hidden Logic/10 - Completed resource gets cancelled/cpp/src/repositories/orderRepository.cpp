#include <string>
#include <map>

struct Order { std::string id, status; };

std::map<std::string, Order>& getOrders() {
    static std::map<std::string, Order> orders;
    return orders;
}

void resetOrders() {
    getOrders().clear();
}

void saveOrder(const std::string& id, const std::string& status) {
    getOrders()[id] = Order{id, status};
}

bool findOrder(const std::string& id, Order& out) {
    auto& o = getOrders();
    auto it = o.find(id);
    if (it == o.end()) return false;
    out = it->second;
    return true;
}
