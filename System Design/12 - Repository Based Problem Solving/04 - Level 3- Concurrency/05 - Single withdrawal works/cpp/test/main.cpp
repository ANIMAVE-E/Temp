#include <iostream>
#include <string>

void setInitialBalance(int balance);
int getBalance();
std::string withdraw(int amount);

bool runCase(int startingBalance, int amount, std::string expectedResult, int expectedBalance) {
    setInitialBalance(startingBalance);
    std::string result = withdraw(amount);
    return result == expectedResult && getBalance() == expectedBalance;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase(100, 30, "WITHDRAWN", 70);
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase(100, 100, "WITHDRAWN", 0);
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase(50, 50, "WITHDRAWN", 0);
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
