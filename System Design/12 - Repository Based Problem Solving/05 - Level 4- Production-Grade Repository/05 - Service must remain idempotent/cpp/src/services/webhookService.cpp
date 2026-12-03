#include <string>

std::string getOrderStatus(const std::string& orderId);
void setOrderStatus(const std::string& orderId, const std::string& status);
void addRevenue(const std::string& orderId, int amount);

// BUG: checks the order's STATUS field to decide whether the webhook
// was already processed. If the status update is lost after the
// revenue was already recorded, the order looks PENDING again and a
// redelivered webhook adds the revenue a second time.
std::string handleWebhook(const std::string& orderId, int amount) {
    if (getOrderStatus(orderId) == "PAID") return "ALREADY_PROCESSED";
    addRevenue(orderId, amount);
    setOrderStatus(orderId, "PAID");
    return "UPDATED";
}
