#include <string>
#include <map>

struct PaymentRecord { std::string state; int amount; };

std::map<std::string, PaymentRecord>& getPayments() {
    static std::map<std::string, PaymentRecord> payments;
    return payments;
}
int& walletBalanceRef() {
    static int walletBalance = 0;
    return walletBalance;
}

int getWalletBalance() {
    return walletBalanceRef();
}

void resetPayments() {
    getPayments().clear();
    walletBalanceRef() = 0;
}

void createPayment(const std::string& paymentId, const std::string& state, int amount) {
    getPayments()[paymentId] = PaymentRecord{state, amount};
}

std::string getPaymentState(const std::string& paymentId) {
    auto it = getPayments().find(paymentId);
    return it == getPayments().end() ? "" : it->second.state;
}

int getPaymentAmount(const std::string& paymentId) {
    auto it = getPayments().find(paymentId);
    return it == getPayments().end() ? 0 : it->second.amount;
}

void setPaymentState(const std::string& paymentId, const std::string& state) {
    auto it = getPayments().find(paymentId);
    if (it != getPayments().end()) it->second.state = state;
}

void creditWallet(int amount) {
    walletBalanceRef() += amount;
}
