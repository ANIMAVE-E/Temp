#include <string>

bool chargeCard(const std::string& orderId, int amount, bool cardIsValid);
void recordPaymentStatus(const std::string& orderId, const std::string& status);

// BUG: processPayment() calls the gateway but ignores whether the charge
// actually succeeded, and unconditionally records the payment as
// SUCCESS.
std::string processPayment(const std::string& orderId, int amount, bool cardIsValid) {
    chargeCard(orderId, amount, cardIsValid);
    recordPaymentStatus(orderId, "SUCCESS");
    return "SUCCESS";
}
