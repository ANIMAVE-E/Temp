#include <string>

struct Order { std::string id, status; int amount; };

bool findOrder(const std::string& id, Order& out);
void saveOrder(const std::string& id, const std::string& status, int amount);

// BUG: applies the change regardless of the order's current status, so a
// cancelled order can be silently updated as if it were still active.
std::string updateOrder(const std::string& orderId, int newAmount) {
    Order order;
    if (!findOrder(orderId, order)) return "NOT_FOUND";
    saveOrder(order.id, order.status, newAmount);
    return "UPDATED";
}
