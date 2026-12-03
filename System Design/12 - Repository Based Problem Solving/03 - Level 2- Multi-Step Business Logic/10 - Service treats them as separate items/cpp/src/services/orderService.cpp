#include <string>
#include <vector>

struct OrderItem { std::string productId; int quantity; };
struct OrderSummary { std::string productId; int totalQuantity; };

// BUG: doesn't merge line items for the same product at all, it just
// hands back the raw line items as if every line item were a wholly
// separate product.
std::vector<OrderSummary> getOrderSummary(const std::vector<OrderItem>& items) {
    std::vector<OrderSummary> result;
    for (auto& item : items) {
        result.push_back(OrderSummary{item.productId, item.quantity});
    }
    return result;
}
