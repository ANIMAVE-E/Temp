#include <iostream>
#include <string>
#include <map>
#include <functional>

void resetOrders();
bool recordExists(const std::string& orderId);
void subscribe(std::function<void(const std::string&)> listener);
void publish(const std::string& orderId);
std::string createOrder(const std::string& orderId);

std::map<std::string, std::string> consumerResults;

void handleEvent(const std::string& orderId) {
    bool found = recordExists(orderId);
    consumerResults[orderId] = found ? "FOUND" : "NOT_FOUND";
}

bool caseP1() {
    resetOrders();
    consumerResults.clear();
    subscribe(handleEvent);
    createOrder("order1");
    return recordExists("order1");
}

bool caseF1() {
    resetOrders();
    consumerResults.clear();
    subscribe(handleEvent);
    createOrder("order1");
    return consumerResults["order1"] == "FOUND";
}

bool caseF2() {
    resetOrders();
    consumerResults.clear();
    subscribe(handleEvent);
    createOrder("order2");
    return consumerResults["order2"] == "FOUND";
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
