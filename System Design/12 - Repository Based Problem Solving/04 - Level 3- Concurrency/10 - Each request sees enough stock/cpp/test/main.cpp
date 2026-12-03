#include <iostream>
#include <string>
#include <array>

struct OrderAttempt {
    int stockSeen;
    int quantity;
};

void setInitialStock(int stock);
int getStock();
OrderAttempt startOrder(int quantity);
std::string commitOrder(const OrderAttempt& attempt);

struct RunResult {
    std::array<std::string, 3> r;
    int finalStock;
};

RunResult runThreeConcurrent(int initialStock, int qty) {
    setInitialStock(initialStock);
    // All three orders start (check the stock) before any of them
    // commits, simulating three requests arriving at the same time.
    OrderAttempt a1 = startOrder(qty);
    OrderAttempt a2 = startOrder(qty);
    OrderAttempt a3 = startOrder(qty);
    RunResult result;
    result.r[0] = commitOrder(a1);
    result.r[1] = commitOrder(a2);
    result.r[2] = commitOrder(a3);
    result.finalStock = getStock();
    return result;
}

bool caseP1() {
    auto result = runThreeConcurrent(10, 2);
    for (auto& r : result.r) if (r != "RESERVED") return false;
    return result.finalStock == 4;
}

bool caseF1() {
    auto result = runThreeConcurrent(4, 2);
    int reserved = 0, insufficient = 0;
    for (auto& r : result.r) {
        if (r == "RESERVED") reserved++;
        if (r == "INSUFFICIENT_STOCK") insufficient++;
    }
    return reserved == 2 && insufficient == 1 && result.finalStock == 0;
}

bool caseF2() {
    auto result = runThreeConcurrent(5, 2);
    int reserved = 0, insufficient = 0;
    for (auto& r : result.r) {
        if (r == "RESERVED") reserved++;
        if (r == "INSUFFICIENT_STOCK") insufficient++;
    }
    return reserved == 2 && insufficient == 1 && result.finalStock >= 0;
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
