#include <string>

std::string getPaymentState(const std::string& paymentId);
int getPaymentAmount(const std::string& paymentId);
void setPaymentState(const std::string& paymentId, const std::string& state);
void creditWallet(int amount);

// BUG: only rejects payments that are still PENDING or AUTHORIZED, it
// doesn't distinguish "currently CAPTURED" from "already REFUNDED".
std::string refundPayment(const std::string& paymentId) {
    std::string state = getPaymentState(paymentId);
    if (state == "PENDING" || state == "AUTHORIZED") return "INVALID_TRANSITION";
    int amount = getPaymentAmount(paymentId);
    creditWallet(amount);
    setPaymentState(paymentId, "REFUNDED");
    return "REFUNDED";
}
