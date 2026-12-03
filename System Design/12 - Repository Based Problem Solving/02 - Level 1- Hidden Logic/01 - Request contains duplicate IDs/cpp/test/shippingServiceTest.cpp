#include <iostream>
#include <string>
#include <map>
#include <vector>

struct Order {
    std::string id;
    std::string status;
    int shipmentCount;
};

std::vector<std::string> markShipped(std::map<std::string, Order>& orders, const std::vector<std::string>& orderIds);

bool runCase(std::vector<std::string> orderIds, std::vector<std::string> existingIds, std::map<std::string, int> expectedCounts) {
    std::map<std::string, Order> orders;
    for (auto& oid : existingIds) orders[oid] = Order{oid, "PENDING", 0};
    markShipped(orders, orderIds);
    for (auto& oid : existingIds) {
        if (orders[oid].shipmentCount != expectedCounts[oid]) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;
    bool p1 = runCase({"A", "B"}, {"A", "B"}, {{"A", 1}, {"B", 1}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;
    bool f1 = runCase({"A", "A", "B"}, {"A", "B"}, {{"A", 1}, {"B", 1}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;
    bool f2 = runCase({"A", "A", "A"}, {"A"}, {{"A", 1}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;
    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
