#include <string>

int getBalance();
void setBalance(int balance);

struct WithdrawalAttempt {
    int balanceSeen;
    int amount;
};

// Withdrawal is split into two phases: start (reads the balance) and
// commit (actually writes balance-minus-amount), matching how a real
// queued/distributed ledger separates checking a balance from
// confirming a debit against it.
// BUG: start() just reads the current balance, and commit() writes
// back balanceSeen-minus-amount, blindly trusting whatever start() saw
// earlier. Both individual withdrawals are perfectly affordable on
// their own, but if two withdrawals happen together, the second one's
// write is computed from the SAME stale balance the first one read, so
// it overwrites the first withdrawal's deduction instead of building
// on top of it.
WithdrawalAttempt startWithdrawal(int amount) {
    WithdrawalAttempt attempt;
    attempt.balanceSeen = getBalance();
    attempt.amount = amount;
    return attempt;
}

std::string commitWithdrawal(const WithdrawalAttempt& attempt) {
    if (attempt.balanceSeen < attempt.amount) return "INSUFFICIENT_FUNDS";
    setBalance(attempt.balanceSeen - attempt.amount);
    return "WITHDRAWN";
}
