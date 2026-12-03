#include <string>

bool chargeCard(const std::string& orderId, int amount, bool cardIsValid);
void recordPaymentStatus(const std::string& orderId, const std::string& status);

// BUG: processPayment() calls the gateway but ignores whether the charge
// actually succeeded, and unconditionally records the payment as
// SUCCESS. A declined card or an invalid charge amount still results in
// a payment record that says the customer was charged.
std::string processPayment(const std::string& orderId, int amount, bool cardIsValid) {
    chargeCard(orderId, amount, cardIsValid);
    recordPaymentStatus(orderId, "SUCCESS");
    return "SUCCESS";
}
