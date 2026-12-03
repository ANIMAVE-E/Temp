#include <iostream>
#include <string>

void resetOrders();
void createOrder(const std::string& orderId, const std::string& sku, int missesBeforeVisible);
bool handleEvent(const std::string& orderId, std::string& out);

bool caseP1() {
    resetOrders();
    createOrder("order1", "SKU-1", 0);
    std::string result;
    bool found = handleEvent("order1", result);
    return found && result == "SKU-1";
}

bool caseF1() {
    resetOrders();
    createOrder("order1", "SKU-1", 2);
    std::string result;
    bool found = handleEvent("order1", result);
    return found && result == "SKU-1";
}

bool caseF2() {
    resetOrders();
    createOrder("order2", "SKU-2", 3);
    std::string result;
    bool found = handleEvent("order2", result);
    return found && result == "SKU-2";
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
