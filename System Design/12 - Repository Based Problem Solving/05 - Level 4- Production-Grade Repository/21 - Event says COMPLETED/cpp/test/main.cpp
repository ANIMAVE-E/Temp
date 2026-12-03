#include <iostream>
#include <string>

void resetEvents();
std::string notifyOrderCompletion(const std::string& orderId, const std::string& orderStatus);
bool getLastEvent(const std::string& orderId, std::string& out);

bool caseP1() {
    resetEvents();
    std::string result = notifyOrderCompletion("order1", "CONFIRMED");
    std::string stored;
    getLastEvent("order1", stored);
    return result == "COMPLETED" && stored == "COMPLETED";
}

bool caseF1() {
    resetEvents();
    std::string result = notifyOrderCompletion("order2", "CANCELLED");
    std::string stored;
    getLastEvent("order2", stored);
    return result == "CANCELLED" && stored == "CANCELLED";
}

bool caseF2() {
    resetEvents();
    std::string result = notifyOrderCompletion("order3", "CANCELLED");
    std::string stored;
    getLastEvent("order3", stored);
    return result == "CANCELLED" && stored == "CANCELLED";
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
