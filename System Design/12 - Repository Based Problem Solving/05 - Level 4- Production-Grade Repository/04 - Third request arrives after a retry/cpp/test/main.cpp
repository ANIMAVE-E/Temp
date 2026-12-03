#include <iostream>
#include <string>

void resetOrders();
void createOrder(const std::string& orderId, const std::string& status);
int getTotalRevenue();
std::string handleWebhook(const std::string& orderId, int amount);

bool caseP1() {
    resetOrders();
    createOrder("order1", "PENDING");
    std::string result = handleWebhook("order1", 100);
    return result == "UPDATED" && getTotalRevenue() == 100;
}

bool caseF1() {
    resetOrders();
    createOrder("order1", "PENDING");
    std::string first = handleWebhook("order1", 100);
    std::string secondRetry = handleWebhook("order1", 100);
    std::string thirdRetry = handleWebhook("order1", 100);
    return first == "UPDATED" && secondRetry == "ALREADY_PROCESSED" && thirdRetry == "ALREADY_PROCESSED" && getTotalRevenue() == 100;
}

bool caseF2() {
    resetOrders();
    createOrder("order2", "PENDING");
    std::string first = handleWebhook("order2", 300);
    std::string secondRetry = handleWebhook("order2", 300);
    std::string thirdRetry = handleWebhook("order2", 300);
    return first == "UPDATED" && secondRetry == "ALREADY_PROCESSED" && thirdRetry == "ALREADY_PROCESSED" && getTotalRevenue() == 300;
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
