#include <string>
#include <map>

std::map<std::string, int>& getStockMap() {
    static std::map<std::string, int> stock;
    return stock;
}

void setStock(const std::string& productId, int qty) {
    getStockMap()[productId] = qty;
}

int getStock(const std::string& productId) {
    auto it = getStockMap().find(productId);
    return it == getStockMap().end() ? 0 : it->second;
}

void reduceStock(const std::string& productId, int qty) {
    getStockMap()[productId] = getStock(productId) - qty;
}

void restoreStock(const std::string& productId, int qty) {
    getStockMap()[productId] = getStock(productId) + qty;
}
