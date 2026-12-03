#include <iostream>
#include <string>
#include <map>
#include <vector>

struct OrderItem { std::string productId; int quantity; };

void setInitialStock(const std::map<std::string, int>& initial);
int getStock(const std::string& productId);
std::string deductForOrder(const std::vector<OrderItem>& items);

bool runCase(std::map<std::string, int> initialStock, std::vector<OrderItem> items, std::string expectedResult, std::map<std::string, int> expectedStock) {
    setInitialStock(initialStock);
    std::string result = deductForOrder(items);
    if (result != expectedResult) return false;
    for (auto& kv : expectedStock) {
        if (getStock(kv.first) != kv.second) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"w",5}}, {{"w",3}}, "DEDUCTED", {{"w",2}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"w",5}}, {{"w",3},{"w",3}}, "INSUFFICIENT_STOCK", {{"w",5}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{"w",5}}, {{"w",2},{"w",2},{"w",2}}, "INSUFFICIENT_STOCK", {{"w",5}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
