#include <iostream>
#include <string>

struct Order {
    std::string status;
    std::string customerName;
    int amountPaid;
    bool hasCustomerName;
};

void resetOrders();
void createOrder(const std::string& orderId, const std::string& customerName);
Order getOrder(const std::string& orderId);
std::string handleWebhook(const std::string& orderId, int amount);

bool caseP1() {
    resetOrders();
    createOrder("order1", "Alice");
    handleWebhook("order1", 100);
    Order order = getOrder("order1");
    return order.status == "PAID" && order.amountPaid == 100;
}

bool caseF1() {
    resetOrders();
    createOrder("order1", "Alice");
    handleWebhook("order1", 100);
    Order order = getOrder("order1");
    return order.status == "PAID" && order.amountPaid == 100 && order.hasCustomerName && order.customerName == "Alice";
}

bool caseF2() {
    resetOrders();
    createOrder("order2", "Bob");
    handleWebhook("order2", 250);
    Order order = getOrder("order2");
    return order.status == "PAID" && order.amountPaid == 250 && order.hasCustomerName && order.customerName == "Bob";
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
