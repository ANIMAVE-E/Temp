#include <string>
#include <map>

struct OrderRecord {
    std::string sku;
    int remainingMisses;
};

std::map<std::string, OrderRecord>& getRecords() {
    static std::map<std::string, OrderRecord> records;
    return records;
}

void resetOrders() {
    getRecords().clear();
}

void createOrder(const std::string& orderId, const std::string& sku, int missesBeforeVisible) {
    getRecords()[orderId] = OrderRecord{sku, missesBeforeVisible};
}

bool getSku(const std::string& orderId, std::string& out) {
    auto it = getRecords().find(orderId);
    if (it == getRecords().end()) return false;
    if (it->second.remainingMisses > 0) {
        it->second.remainingMisses -= 1;
        return false;
    }
    out = it->second.sku;
    return true;
}
