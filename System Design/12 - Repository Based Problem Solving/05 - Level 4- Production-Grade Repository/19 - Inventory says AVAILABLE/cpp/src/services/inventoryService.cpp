#include <string>

int getStock(const std::string& sku);
bool decrementStock(const std::string& sku, int qty);

// BUG: reserveStock() checks whether there's enough stock and reports
// RESERVED, but never actually decrements the stock count. The
// repository still shows the full quantity as available afterward, so
// the same units can be "reserved" again and again for different orders
// even though they were never actually set aside.
std::string reserveStock(const std::string& orderId, const std::string& sku, int qty) {
    bool available = getStock(sku) >= qty;
    return available ? "RESERVED" : "INSUFFICIENT_STOCK";
}
