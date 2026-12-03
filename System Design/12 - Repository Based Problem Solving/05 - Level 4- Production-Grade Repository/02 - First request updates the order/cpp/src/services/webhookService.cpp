#include <string>

struct Order {
    std::string status;
    std::string customerName;
    int amountPaid;
    bool hasCustomerName;
};

void saveOrder(const std::string& orderId, const Order& order);

// BUG: replaces the entire order record with a brand new object
// containing only the fields the webhook cares about, wiping out
// customerName and any other data already on the order.
std::string handleWebhook(const std::string& orderId, int amount) {
    saveOrder(orderId, Order{"PAID", "", amount, false});
    return "UPDATED";
}
