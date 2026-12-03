#include <iostream>
#include <string>

struct DepositAttempt {
    int balanceSeen;
    int amount;
};
struct WithdrawalAttempt {
    int balanceSeen;
    int amount;
};

void setInitialBalance(int balance);
int getBalance();
DepositAttempt startDeposit(int amount);
std::string commitDeposit(const DepositAttempt& attempt);
WithdrawalAttempt startWithdrawal(int amount);
std::string commitWithdrawal(const WithdrawalAttempt& attempt);

struct RunResult {
    std::string rDep, rWd;
    int finalBalance;
};

RunResult runDepositAndWithdrawConcurrently(int initialBalance, int depositAmount, int withdrawAmount) {
    setInitialBalance(initialBalance);
    // Both operations start (read the balance) before either one
    // commits, simulating two requests arriving at the same time.
    DepositAttempt depAttempt = startDeposit(depositAmount);
    WithdrawalAttempt wdAttempt = startWithdrawal(withdrawAmount);
    RunResult result;
    result.rDep = commitDeposit(depAttempt);
    result.rWd = commitWithdrawal(wdAttempt);
    result.finalBalance = getBalance();
    return result;
}

bool caseP1() {
    setInitialBalance(100);
    DepositAttempt attempt = startDeposit(50);
    std::string result = commitDeposit(attempt);
    return result == "DEPOSITED" && getBalance() == 150;
}

bool caseF1() {
    auto result = runDepositAndWithdrawConcurrently(100, 50, 30);
    return result.rDep == "DEPOSITED" && result.rWd == "WITHDRAWN" && result.finalBalance == 120;
}

bool caseF2() {
    auto result = runDepositAndWithdrawConcurrently(200, 80, 60);
    return result.rDep == "DEPOSITED" && result.rWd == "WITHDRAWN" && result.finalBalance == 220;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = caseP1();
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = caseF1();
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = caseF2();
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
