#include <iostream>
#include <string>
#include <vector>
#include <cmath>

struct OrderItem { std::string productId; int quantity; double unitPrice; };

double calculateTotal(const std::vector<OrderItem>& items);

bool runCase(std::vector<OrderItem> items, double expectedTotal) {
    double result = calculateTotal(items);
    return std::fabs(result - expectedTotal) < 1e-9;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"w",5,10}}, 40);
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"w",3,10},{"w",2,10}}, 40);
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{"w",1,10},{"w",1,10},{"w",1,10},{"w",1,10},{"w",1,10}}, 40);
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
