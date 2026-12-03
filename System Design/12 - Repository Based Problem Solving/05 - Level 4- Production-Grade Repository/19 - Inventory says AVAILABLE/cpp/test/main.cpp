#include <iostream>
#include <string>

void resetInventory();
void setStock(const std::string& sku, int qty);
int getStock(const std::string& sku);
std::string reserveStock(const std::string& orderId, const std::string& sku, int qty);

bool caseP1() {
    resetInventory();
    setStock("sku1", 10);
    std::string result = reserveStock("order1", "sku1", 10);
    return result == "RESERVED";
}

bool caseF1() {
    resetInventory();
    setStock("sku1", 10);
    reserveStock("order1", "sku1", 10);
    return getStock("sku1") == 0;
}

bool caseF2() {
    resetInventory();
    setStock("sku2", 5);
    std::string first = reserveStock("order1", "sku2", 5);
    std::string second = reserveStock("order2", "sku2", 5);
    return first == "RESERVED" && second == "INSUFFICIENT_STOCK";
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
