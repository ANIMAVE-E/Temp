#include <string>

void addRevenue(int amount);
void setOrderStatus(const std::string& orderId, const std::string& status);

// BUG: never checks whether the order has already been marked PAID
// before applying the revenue, so every redelivery adds it again.
std::string handleWebhook(const std::string& orderId, int amount) {
    addRevenue(amount);
    setOrderStatus(orderId, "PAID");
    return "UPDATED";
}
