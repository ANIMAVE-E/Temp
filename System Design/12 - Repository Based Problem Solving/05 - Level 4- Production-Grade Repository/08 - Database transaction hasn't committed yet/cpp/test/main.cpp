#include <iostream>
#include <string>
#include <map>
#include <functional>

void resetReservations();
std::string getSku(const std::string& reservationId);
void subscribe(std::function<void(const std::string&)> listener);
std::string reserveStock(const std::string& reservationId, const std::string& sku);

std::map<std::string, std::string> consumerResults;

void handleEvent(const std::string& reservationId) {
    consumerResults[reservationId] = getSku(reservationId);
}

bool caseP1() {
    resetReservations();
    consumerResults.clear();
    subscribe(handleEvent);
    reserveStock("res1", "SKU-1");
    return getSku("res1") == "SKU-1";
}

bool caseF1() {
    resetReservations();
    consumerResults.clear();
    subscribe(handleEvent);
    reserveStock("res1", "SKU-1");
    return consumerResults["res1"] == "SKU-1";
}

bool caseF2() {
    resetReservations();
    consumerResults.clear();
    subscribe(handleEvent);
    reserveStock("res2", "SKU-2");
    return consumerResults["res2"] == "SKU-2";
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
