#include <iostream>
#include <string>

void resetPayments();
std::string processPayment(const std::string& orderId, int amount, bool cardIsValid);
bool getPaymentStatus(const std::string& orderId, std::string& out);

bool caseP1() {
    resetPayments();
    std::string result = processPayment("order1", 100, true);
    std::string status;
    getPaymentStatus("order1", status);
    return result == "SUCCESS" && status == "SUCCESS";
}

bool caseF1() {
    resetPayments();
    std::string result = processPayment("order2", 100, false);
    std::string status;
    getPaymentStatus("order2", status);
    return result == "FAILED" && status == "FAILED";
}

bool caseF2() {
    resetPayments();
    std::string result = processPayment("order3", 0, true);
    std::string status;
    getPaymentStatus("order3", status);
    return result == "FAILED" && status == "FAILED";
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
