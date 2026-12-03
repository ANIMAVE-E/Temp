#include <string>
#include <map>

std::map<std::string, int>& getStockMap() {
    static std::map<std::string, int> stock;
    return stock;
}

void resetInventory() {
    getStockMap().clear();
}

void setStock(const std::string& sku, int qty) {
    getStockMap()[sku] = qty;
}

int getStock(const std::string& sku) {
    auto it = getStockMap().find(sku);
    if (it == getStockMap().end()) return 0;
    return it->second;
}

bool decrementStock(const std::string& sku, int qty) {
    int current = getStock(sku);
    if (current < qty) return false;
    getStockMap()[sku] = current - qty;
    return true;
}
