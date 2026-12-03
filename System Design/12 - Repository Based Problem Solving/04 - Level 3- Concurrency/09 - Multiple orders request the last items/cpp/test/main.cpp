#include <iostream>
#include <string>

struct OrderAttempt {
    int stockSeen;
    int quantity;
};

void setInitialStock(int stock);
int getStock();
OrderAttempt startOrder(int quantity);
std::string commitOrder(const OrderAttempt& attempt);

struct RunResult {
    std::string r1, r2;
    int finalStock;
};

RunResult runTwoConcurrent(int initialStock, int qty1, int qty2) {
    setInitialStock(initialStock);
    // Both orders start (check the stock) before either one commits,
    // simulating two requests arriving at the same time.
    OrderAttempt a1 = startOrder(qty1);
    OrderAttempt a2 = startOrder(qty2);
    RunResult result;
    result.r1 = commitOrder(a1);
    result.r2 = commitOrder(a2);
    result.finalStock = getStock();
    return result;
}

bool caseP1() {
    auto result = runTwoConcurrent(10, 2, 2);
    return result.r1 == "RESERVED" && result.r2 == "RESERVED" && result.finalStock == 6;
}

bool caseF1() {
    auto result = runTwoConcurrent(2, 2, 2);
    int reserved = (result.r1 == "RESERVED") + (result.r2 == "RESERVED");
    int insufficient = (result.r1 == "INSUFFICIENT_STOCK") + (result.r2 == "INSUFFICIENT_STOCK");
    return reserved == 1 && insufficient == 1 && result.finalStock == 0;
}

bool caseF2() {
    auto result = runTwoConcurrent(3, 3, 2);
    int reserved = (result.r1 == "RESERVED") + (result.r2 == "RESERVED");
    int insufficient = (result.r1 == "INSUFFICIENT_STOCK") + (result.r2 == "INSUFFICIENT_STOCK");
    return reserved == 1 && insufficient == 1 && result.finalStock >= 0;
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
