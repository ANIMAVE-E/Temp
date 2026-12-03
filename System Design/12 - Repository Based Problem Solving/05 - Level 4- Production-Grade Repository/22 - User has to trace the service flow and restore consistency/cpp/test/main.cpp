#include <iostream>
#include <string>

struct OrderResult {
    std::string paymentStatus;
    std::string inventoryStatus;
    std::string orderStatus;
    std::string eventType;
};

void resetPayments();
void resetInventory();
void resetOrders();
void resetEvents();
void setStock(const std::string& sku, int qty);
OrderResult processOrder(const std::string& orderId, const std::string& sku, int qty, int amount, bool cardIsValid);

void resetAll() {
    resetPayments();
    resetInventory();
    resetOrders();
    resetEvents();
}

bool caseP1() {
    resetAll();
    setStock("sku1", 10);
    OrderResult result = processOrder("order1", "sku1", 5, 100, true);
    return result.paymentStatus == "SUCCESS" && result.inventoryStatus == "RESERVED";
}

bool caseF1() {
    resetAll();
    setStock("sku1", 10);
    OrderResult result = processOrder("order1", "sku1", 5, 100, true);
    return result.orderStatus == "CONFIRMED" && result.eventType == "COMPLETED";
}

bool caseF2() {
    resetAll();
    setStock("sku2", 5);
    OrderResult first = processOrder("order1", "sku2", 5, 100, true);
    OrderResult second = processOrder("order2", "sku2", 5, 100, true);
    return first.inventoryStatus == "RESERVED" && second.inventoryStatus == "INSUFFICIENT_STOCK";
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
