#include <string>
#include <map>

struct PaymentRecord { std::string state; bool holdActive; };

std::map<std::string, PaymentRecord>& getPayments() {
    static std::map<std::string, PaymentRecord> payments;
    return payments;
}

void resetPayments() {
    getPayments().clear();
}

void createPayment(const std::string& paymentId) {
    getPayments()[paymentId] = PaymentRecord{"PENDING", false};
}

std::string getPaymentState(const std::string& paymentId) {
    auto it = getPayments().find(paymentId);
    return it == getPayments().end() ? "" : it->second.state;
}

void setPaymentState(const std::string& paymentId, const std::string& state) {
    auto it = getPayments().find(paymentId);
    if (it != getPayments().end()) it->second.state = state;
}

bool getHoldActive(const std::string& paymentId) {
    auto it = getPayments().find(paymentId);
    return it == getPayments().end() ? false : it->second.holdActive;
}

void setHoldActive(const std::string& paymentId, bool holdActive) {
    auto it = getPayments().find(paymentId);
    if (it != getPayments().end()) it->second.holdActive = holdActive;
}
