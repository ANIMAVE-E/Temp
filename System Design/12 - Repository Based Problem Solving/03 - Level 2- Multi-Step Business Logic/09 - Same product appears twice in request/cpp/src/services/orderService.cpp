#include <string>
#include <map>
#include <vector>

struct OrderItem { std::string productId; int quantity; };

// BUG: assigns the merged quantity instead of accumulating it, so only
// the last line item for a repeated product is counted.
std::map<std::string, int> getMergedQuantities(const std::vector<OrderItem>& items) {
    std::map<std::string, int> merged;
    for (auto& item : items) {
        merged[item.productId] = item.quantity;
    }
    return merged;
}
