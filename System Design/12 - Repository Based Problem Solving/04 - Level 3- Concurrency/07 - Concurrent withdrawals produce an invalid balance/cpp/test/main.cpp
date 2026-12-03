#include <iostream>
#include <string>

struct WithdrawalAttempt {
    int balanceSeen;
    int amount;
};

void setInitialBalance(int balance);
int getBalance();
WithdrawalAttempt startWithdrawal(int amount);
std::string commitWithdrawal(const WithdrawalAttempt& attempt);

struct RunResult {
    std::string r1, r2;
    int finalBalance;
};

RunResult runTwoConcurrent(int initialBalance, int amount1, int amount2) {
    setInitialBalance(initialBalance);
    // Both withdrawals start (read the balance) before either one
    // commits, simulating two requests arriving at the same time.
    WithdrawalAttempt a1 = startWithdrawal(amount1);
    WithdrawalAttempt a2 = startWithdrawal(amount2);
    RunResult result;
    result.r1 = commitWithdrawal(a1);
    result.r2 = commitWithdrawal(a2);
    result.finalBalance = getBalance();
    return result;
}

bool caseP1() {
    setInitialBalance(100);
    WithdrawalAttempt a = startWithdrawal(30);
    std::string result = commitWithdrawal(a);
    return result == "WITHDRAWN" && getBalance() == 70;
}

bool caseF1() {
    auto result = runTwoConcurrent(100, 30, 20);
    return result.r1 == "WITHDRAWN" && result.r2 == "WITHDRAWN" && result.finalBalance == 50;
}

bool caseF2() {
    auto result = runTwoConcurrent(200, 50, 70);
    return result.r1 == "WITHDRAWN" && result.r2 == "WITHDRAWN" && result.finalBalance == 80;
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
