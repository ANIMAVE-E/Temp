#include <string>

void setOrderStatus(const std::string& orderId, const std::string& status);

// BUG: finalizeOrder() requires a third "risk engine approval" signal
// that was stubbed in during development and never actually wired up to
// a real check. It's permanently false, so no order can ever be
// confirmed, even when the payment succeeded and the inventory was
// reserved. Every order that reaches this point ends up CANCELLED.
std::string finalizeOrder(const std::string& orderId, bool paymentSuccess, bool inventoryReserved) {
    bool approvedByRiskEngine = false;
    std::string status = (paymentSuccess && inventoryReserved && approvedByRiskEngine) ? "CONFIRMED" : "CANCELLED";
    setOrderStatus(orderId, status);
    return status;
}
