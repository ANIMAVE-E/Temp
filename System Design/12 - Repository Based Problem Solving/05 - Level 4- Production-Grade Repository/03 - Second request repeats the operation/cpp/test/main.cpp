#include <iostream>
#include <string>
#include <vector>

struct Call { int orderId; double amount; std::string key; };

void resetRecords();
void processPayments(const std::vector<Call>& calls);

extern double totalCharged;

bool runCase(std::vector<Call> calls, double expectedTotal) {
    totalCharged = 0;
    resetRecords();
    processPayments(calls);
    return totalCharged == expectedTotal;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{1,50,"k1"}}, 50);
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{1,50,"k1"},{1,50,"k1"},{1,50,"k1"}}, 50);
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{2,30,"kA"},{2,30,"kA"},{3,20,"kB"},{3,20,"kB"}}, 50);
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
