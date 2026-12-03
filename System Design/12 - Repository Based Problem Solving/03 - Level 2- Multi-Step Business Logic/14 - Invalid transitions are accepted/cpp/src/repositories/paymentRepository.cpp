#include <string>
#include <map>

std::map<std::string, std::string>& getPaymentStates() {
    static std::map<std::string, std::string> states;
    return states;
}

void resetPayments() {
    getPaymentStates().clear();
}

void createPayment(const std::string& paymentId, const std::string& state) {
    getPaymentStates()[paymentId] = state;
}

std::string getPaymentState(const std::string& paymentId) {
    auto it = getPaymentStates().find(paymentId);
    return it == getPaymentStates().end() ? "" : it->second;
}

void setPaymentState(const std::string& paymentId, const std::string& state) {
    auto it = getPaymentStates().find(paymentId);
    if (it != getPaymentStates().end()) it->second = state;
}
