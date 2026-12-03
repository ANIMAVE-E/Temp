#include <string>

struct Order { std::string id, status; };

bool findOrder(const std::string& id, Order& out);
void saveOrder(const std::string& id, const std::string& status);

// BUG: applies regardless of the order's current status, so a completed
// order can be cancelled as if it never happened.
std::string cancelOrder(const std::string& orderId) {
    Order order;
    if (!findOrder(orderId, order)) return "NOT_FOUND";
    saveOrder(order.id, "CANCELLED");
    return "CANCELLED";
}
