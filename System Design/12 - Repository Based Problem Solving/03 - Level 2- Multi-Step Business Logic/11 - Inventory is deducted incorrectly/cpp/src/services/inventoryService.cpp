#include <string>
#include <vector>

struct OrderItem { std::string productId; int quantity; };

int getStock(const std::string& productId);
void deductStock(const std::string& productId, int quantity);

// BUG: checks and deducts stock per LINE ITEM independently, instead of
// merging quantities for the same product first and checking the
// combined total against stock.
std::string deductForOrder(const std::vector<OrderItem>& items) {
    for (auto& item : items) {
        if (getStock(item.productId) < item.quantity) {
            return "INSUFFICIENT_STOCK";
        }
        deductStock(item.productId, item.quantity);
    }
    return "DEDUCTED";
}
