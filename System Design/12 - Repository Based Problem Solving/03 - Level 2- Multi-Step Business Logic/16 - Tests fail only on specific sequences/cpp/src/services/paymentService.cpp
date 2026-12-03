#include <string>

std::string getPaymentState(const std::string& paymentId);
void setPaymentState(const std::string& paymentId, const std::string& state);
bool getHoldActive(const std::string& paymentId);
void setHoldActive(const std::string& paymentId, bool holdActive);

std::string authorizePayment(const std::string& paymentId) {
    if (getPaymentState(paymentId) != "PENDING") return "INVALID_TRANSITION";
    setPaymentState(paymentId, "AUTHORIZED");
    setHoldActive(paymentId, true);
    return "AUTHORIZED";
}

// BUG: sets the state to CANCELLED but forgets to clear holdActive.
std::string cancelPayment(const std::string& paymentId) {
    std::string state = getPaymentState(paymentId);
    if (state != "PENDING" && state != "AUTHORIZED") return "INVALID_TRANSITION";
    setPaymentState(paymentId, "CANCELLED");
    return "CANCELLED";
}

// BUG: checks the raw holdActive flag instead of the payment's actual
// state.
std::string capturePayment(const std::string& paymentId) {
    if (!getHoldActive(paymentId)) return "INVALID_TRANSITION";
    setPaymentState(paymentId, "CAPTURED");
    return "CAPTURED";
}
