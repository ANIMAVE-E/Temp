#include <iostream>
#include <string>
#include <vector>

struct Order { std::string id, status; int amount; };

void resetOrders();
void saveOrder(const std::string& id, const std::string& status, int amount);
std::string updateOrder(const std::string& orderId, int newAmount);

bool runCase(std::vector<Order> orders, std::string orderId, int newAmount, std::string expected) {
    resetOrders();
    for (auto& o : orders) saveOrder(o.id, o.status, o.amount);
    std::string result = updateOrder(orderId, newAmount);
    return result == expected;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"o1","PENDING",100}}, "o1", 150, "UPDATED");
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"o1","CANCELLED",100}}, "o1", 150, "INVALID_STATE");
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({}, "o1", 150, "NOT_FOUND");
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
