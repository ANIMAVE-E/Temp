#include <string>

int getBalance();
void setBalance(int balance);

struct DepositAttempt {
    int balanceSeen;
    int amount;
};
struct WithdrawalAttempt {
    int balanceSeen;
    int amount;
};

// Both deposit and withdrawal are split into two phases: start (reads
// the balance) and commit (writes the new balance), matching how a
// real queued/distributed ledger separates checking a balance from
// confirming a change against it.
// BUG: the defect isn't specific to two withdrawals racing each other,
// it lives in the gap between ANY read and its matching write. A
// deposit and a withdrawal racing each other hit the exact same
// problem: whichever one's commit lands last overwrites the other's
// change instead of building on top of it.
DepositAttempt startDeposit(int amount) {
    DepositAttempt attempt;
    attempt.balanceSeen = getBalance();
    attempt.amount = amount;
    return attempt;
}

std::string commitDeposit(const DepositAttempt& attempt) {
    setBalance(attempt.balanceSeen + attempt.amount);
    return "DEPOSITED";
}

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
