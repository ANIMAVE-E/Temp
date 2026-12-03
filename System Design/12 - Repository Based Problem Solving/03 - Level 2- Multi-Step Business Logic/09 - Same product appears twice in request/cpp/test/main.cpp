#include <iostream>
#include <string>
#include <map>
#include <vector>

struct OrderItem { std::string productId; int quantity; };

std::map<std::string, int> getMergedQuantities(const std::vector<OrderItem>& items);

bool runCase(std::vector<OrderItem> items, std::map<std::string, int> expectedMerged) {
    auto result = getMergedQuantities(items);
    return result == expectedMerged;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"w",2}}, {{"w",2}});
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
