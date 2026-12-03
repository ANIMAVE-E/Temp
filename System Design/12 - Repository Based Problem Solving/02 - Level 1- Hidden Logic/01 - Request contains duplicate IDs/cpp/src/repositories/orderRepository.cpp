#include <string>
#include <map>

struct Order {
    std::string id;
    std::string status;
    int shipmentCount;
};

Order* findById(std::map<std::string, Order>& orders, const std::string& id) {
    auto it = orders.find(id);
    if (it == orders.end()) return nullptr;
    return &it->second;
}
