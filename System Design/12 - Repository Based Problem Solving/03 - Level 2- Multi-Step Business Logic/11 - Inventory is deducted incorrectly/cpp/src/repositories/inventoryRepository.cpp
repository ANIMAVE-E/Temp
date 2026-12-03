#include <string>
#include <map>

std::map<std::string, int>& getStockMap() {
    static std::map<std::string, int> stock;
    return stock;
}

void setInitialStock(const std::map<std::string, int>& initial) {
    getStockMap() = initial;
}

int getStock(const std::string& productId) {
    auto it = getStockMap().find(productId);
    return it == getStockMap().end() ? 0 : it->second;
}

void deductStock(const std::string& productId, int quantity) {
    getStockMap()[productId] -= quantity;
}
