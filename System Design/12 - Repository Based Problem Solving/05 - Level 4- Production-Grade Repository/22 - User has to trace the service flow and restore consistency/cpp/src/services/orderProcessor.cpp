#include <string>

struct OrderResult {
    std::string paymentStatus;
    std::string inventoryStatus;
    std::string orderStatus;
    std::string eventType;
};

std::string processPayment(const std::string& orderId, int amount, bool cardIsValid);
std::string reserveStock(const std::string& orderId, const std::string& sku, int qty);
std::string finalizeOrder(const std::string& orderId, bool paymentSuccess, bool inventoryReserved);
std::string notifyOrderCompletion(const std::string& orderId, const std::string& orderStatus);

// Runs the full flow for one order: charge the card, reserve the stock,
// finalize the order based on both results, then publish the completion
// event for whatever the order's real final status is.
OrderResult processOrder(const std::string& orderId, const std::string& sku, int qty, int amount, bool cardIsValid) {
    std::string paymentStatus = processPayment(orderId, amount, cardIsValid);
    std::string inventoryStatus = reserveStock(orderId, sku, qty);
    std::string orderStatus = finalizeOrder(orderId, paymentStatus == "SUCCESS", inventoryStatus == "RESERVED");
    std::string eventType = notifyOrderCompletion(orderId, orderStatus);
    return OrderResult{paymentStatus, inventoryStatus, orderStatus, eventType};
}
