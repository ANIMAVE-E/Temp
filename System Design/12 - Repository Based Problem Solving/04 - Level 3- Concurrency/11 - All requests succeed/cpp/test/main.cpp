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
    std::array<std::string, 5> r;
    int finalStock;
};

RunResult runFiveConcurrent(int initialStock, int qty) {
    setInitialStock(initialStock);
    // All five orders start (check the stock) before any of them
    // commits, simulating five requests arriving at the same time.
    std::array<OrderAttempt, 5> attempts;
    for (int i = 0; i < 5; i++) attempts[i] = startOrder(qty);
    RunResult result;
    for (int i = 0; i < 5; i++) result.r[i] = commitOrder(attempts[i]);
    result.finalStock = getStock();
    return result;
}

bool caseP1() {
    auto result = runFiveConcurrent(10, 1);
    for (auto& r : result.r) if (r != "RESERVED") return false;
    return result.finalStock == 5;
}

bool caseF1() {
    auto result = runFiveConcurrent(2, 1);
    int reserved = 0, insufficient = 0;
    for (auto& r : result.r) {
        if (r == "RESERVED") reserved++;
        if (r == "INSUFFICIENT_STOCK") insufficient++;
    }
    return reserved == 2 && insufficient == 3 && result.finalStock == 0;
}

bool caseF2() {
    auto result = runFiveConcurrent(3, 1);
    int reserved = 0, insufficient = 0;
    for (auto& r : result.r) {
        if (r == "RESERVED") reserved++;
        if (r == "INSUFFICIENT_STOCK") insufficient++;
    }
    return reserved == 3 && insufficient == 2 && result.finalStock == 0;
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
