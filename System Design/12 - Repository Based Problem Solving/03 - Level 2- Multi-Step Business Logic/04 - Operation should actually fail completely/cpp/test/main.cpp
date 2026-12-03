#include <iostream>
#include <string>
#include <vector>

void resetState(int startingBalance);
bool isSeatAvailable(const std::string& seatId);
std::string checkout(const std::vector<std::string>& seatIds, int cost);

bool runCase(int balance, int cost, std::vector<std::string> seatIds, std::string expectedResult, std::vector<std::pair<std::string,bool>> expectedAvailability) {
    resetState(balance);
    std::string result = checkout(seatIds, cost);
    if (result != expectedResult) return false;
    for (auto& kv : expectedAvailability) {
        if (isSeatAvailable(kv.first) != kv.second) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase(100, 100, {"s1","s2"}, "SUCCESS", {{"s1",false},{"s2",false}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase(50, 100, {"s1","s2"}, "PAYMENT_FAILED", {{"s1",true},{"s2",true}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase(30, 100, {"s3","s4"}, "PAYMENT_FAILED", {{"s3",true},{"s4",true}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
