#include <iostream>
#include <string>
#include <array>
#include <algorithm>

struct PurchaseAttempt {
    int countSeen;
};

void setAvailableTicketCount(int count);
int readAvailableTicketCount();
PurchaseAttempt startPurchase();
std::string commitPurchase(const PurchaseAttempt& attempt);

struct RunResult {
    std::array<std::string, 3> r;
    int finalCount;
};

RunResult runThreeConcurrent(int initialCount) {
    setAvailableTicketCount(initialCount);
    // All three requests start (check the count) before any of them
    // commits, simulating three requests arriving at the same time.
    PurchaseAttempt a1 = startPurchase();
    PurchaseAttempt a2 = startPurchase();
    PurchaseAttempt a3 = startPurchase();
    RunResult result;
    result.r[0] = commitPurchase(a1);
    result.r[1] = commitPurchase(a2);
    result.r[2] = commitPurchase(a3);
    result.finalCount = readAvailableTicketCount();
    return result;
}

bool caseP1() {
    auto result = runThreeConcurrent(5);
    for (auto& r : result.r) if (r != "RESERVED") return false;
    return result.finalCount == 2;
}

bool caseF1() {
    auto result = runThreeConcurrent(2);
    int reserved = 0, soldOut = 0;
    for (auto& r : result.r) {
        if (r == "RESERVED") reserved++;
        if (r == "SOLD_OUT") soldOut++;
    }
    return reserved == 2 && soldOut == 1 && result.finalCount == 0;
}

bool caseF2() {
    auto result = runThreeConcurrent(2);
    int reserved = 0, soldOut = 0;
    for (auto& r : result.r) {
        if (r == "RESERVED") reserved++;
        if (r == "SOLD_OUT") soldOut++;
    }
    return reserved == 2 && soldOut == 1 && result.finalCount == 0;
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
