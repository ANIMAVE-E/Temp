#include <string>

int getStock(const std::string& sku);

// BUG: reserveStock() checks whether there's enough stock and reports
// RESERVED, but never actually decrements the stock count.
std::string reserveStock(const std::string& orderId, const std::string& sku, int qty) {
    bool available = getStock(sku) >= qty;
    return available ? "RESERVED" : "INSUFFICIENT_STOCK";
}
