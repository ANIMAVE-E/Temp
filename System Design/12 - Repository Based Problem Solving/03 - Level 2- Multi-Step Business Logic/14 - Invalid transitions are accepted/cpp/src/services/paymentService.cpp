#include <string>

std::string getPaymentState(const std::string& paymentId);
void setPaymentState(const std::string& paymentId, const std::string& state);

std::string authorizePayment(const std::string& paymentId) {
    if (getPaymentState(paymentId) != "PENDING") return "INVALID_TRANSITION";
    setPaymentState(paymentId, "AUTHORIZED");
    return "AUTHORIZED";
}

// BUG: never checks the payment's current state before transitioning
// it to CAPTURED.
std::string capturePayment(const std::string& paymentId) {
    setPaymentState(paymentId, "CAPTURED");
    return "CAPTURED";
}

std::string refundPayment(const std::string& paymentId) {
    if (getPaymentState(paymentId) != "CAPTURED") return "INVALID_TRANSITION";
    setPaymentState(paymentId, "REFUNDED");
    return "REFUNDED";
}
