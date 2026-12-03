#include <string>
#include <vector>

struct OrderItem { std::string productId; int quantity; double unitPrice; };

// BUG: checks the discount threshold against each line item's own
// quantity instead of the product's combined quantity across all line
// items.
double calculateTotal(const std::vector<OrderItem>& items) {
    double total = 0;
    for (auto& item : items) {
        double subtotal = item.quantity * item.unitPrice;
        if (item.quantity >= 5) {
            subtotal *= 0.8;
        }
        total += subtotal;
    }
    return total;
}
