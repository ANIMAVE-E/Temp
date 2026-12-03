#include <string>

std::string getPaymentState(const std::string& paymentId);
void setPaymentState(const std::string& paymentId, const std::string& state);

std::string authorizePayment(const std::string& paymentId) {
    if (getPaymentState(paymentId) != "PENDING") return "INVALID_TRANSITION";
    setPaymentState(paymentId, "AUTHORIZED");
    return "AUTHORIZED";
}

// BUG: records the resulting state using the wrong constant
// ("COMPLETE" instead of "CAPTURED").
std::string capturePayment(const std::string& paymentId) {
    if (getPaymentState(paymentId) != "AUTHORIZED") return "INVALID_TRANSITION";
    setPaymentState(paymentId, "COMPLETE");
    return "CAPTURED";
}

std::string refundPayment(const std::string& paymentId) {
    if (getPaymentState(paymentId) != "CAPTURED") return "INVALID_TRANSITION";
    setPaymentState(paymentId, "REFUNDED");
    return "REFUNDED";
}
