#include <string>
#include <map>
#include <vector>
#include <stdexcept>

struct Order {
    std::string id;
    std::string status;
    int shipmentCount;
};

Order* findById(std::map<std::string, Order>& orders, const std::string& id);

std::vector<std::string> markShipped(std::map<std::string, Order>& orders, const std::vector<std::string>& orderIds) {
    std::vector<std::string> shipped;
    for (const auto& id : orderIds) {
        Order* order = findById(orders, id);
        if (!order) throw std::runtime_error("Order " + id + " not found");
        order->shipmentCount += 1;
        order->status = "SHIPPED";
        shipped.push_back(id);
    }
    return shipped;
}
