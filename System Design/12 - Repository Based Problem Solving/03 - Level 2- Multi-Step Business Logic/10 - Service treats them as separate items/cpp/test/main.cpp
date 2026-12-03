#include <iostream>
#include <string>
#include <vector>

struct OrderItem { std::string productId; int quantity; };
struct OrderSummary { std::string productId; int totalQuantity; };

std::vector<OrderSummary> getOrderSummary(const std::vector<OrderItem>& items);

bool summaryEquals(const std::vector<OrderSummary>& a, const std::vector<OrderSummary>& b) {
    if (a.size() != b.size()) return false;
    for (size_t i = 0; i < a.size(); i++) {
        if (a[i].productId != b[i].productId || a[i].totalQuantity != b[i].totalQuantity) return false;
    }
    return true;
}

bool runCase(std::vector<OrderItem> items, std::vector<OrderSummary> expectedSummary) {
    auto result = getOrderSummary(items);
    return summaryEquals(result, expectedSummary);
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"w",2},{"x",1}}, {{"w",2},{"x",1}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"w",2},{"w",3}}, {{"w",5}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{"w",1},{"x",2},{"w",4}}, {{"w",5},{"x",2}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
