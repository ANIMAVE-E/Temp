#include <string>

int getBalance();
void setBalance(int balance);

struct WalletService {
    int cachedBalance;
};

WalletService createWalletService() {
    WalletService svc;
    svc.cachedBalance = getBalance();
    return svc;
}

// BUG: keeps computing every withdrawal against the balance cached when
// the service was created, instead of re-reading the current balance
// each time. A single withdrawal looks fine, but a second withdrawal
// right after computes its result from the ORIGINAL balance again,
// silently undoing the first withdrawal's deduction.
std::string withdraw(WalletService& svc, int amount) {
    if (svc.cachedBalance < amount) return "INSUFFICIENT_FUNDS";
    setBalance(svc.cachedBalance - amount);
    return "WITHDRAWN";
}
