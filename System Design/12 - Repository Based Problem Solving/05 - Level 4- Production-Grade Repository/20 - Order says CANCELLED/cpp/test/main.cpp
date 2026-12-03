#include <iostream>
#include <string>

void resetOrders();
std::string finalizeOrder(const std::string& orderId, bool paymentSuccess, bool inventoryReserved);
bool getOrderStatus(const std::string& orderId, std::string& out);

bool caseP1() {
    resetOrders();
    std::string status = finalizeOrder("order1", false, false);
    std::string stored;
    getOrderStatus("order1", stored);
    return status == "CANCELLED" && stored == "CANCELLED";
}

bool caseF1() {
    resetOrders();
    std::string status = finalizeOrder("order2", true, true);
    std::string stored;
    getOrderStatus("order2", stored);
    return status == "CONFIRMED" && stored == "CONFIRMED";
}

bool caseF2() {
    resetOrders();
    std::string status = finalizeOrder("order3", true, true);
    std::string stored;
    getOrderStatus("order3", stored);
    return status == "CONFIRMED" && stored == "CONFIRMED";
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
