#include <string>

void publishEvent(const std::string& orderId, const std::string& eventType);

// BUG: notifyOrderCompletion() publishes a COMPLETED event regardless of
// what the order's actual status is. It never checks orderStatus.
std::string notifyOrderCompletion(const std::string& orderId, const std::string& orderStatus) {
    publishEvent(orderId, "COMPLETED");
    return "COMPLETED";
}
