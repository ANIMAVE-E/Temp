#include <iostream>
#include <string>

void resetPayments();
void createPayment(const std::string& paymentId, const std::string& state, int amount);
int getWalletBalance();
std::string refundPayment(const std::string& paymentId);

bool caseP1() {
    resetPayments();
    createPayment("p1", "CAPTURED", 100);
    std::string result = refundPayment("p1");
    return result == "REFUNDED" && getWalletBalance() == 100;
}

bool caseF1() {
    resetPayments();
    createPayment("p1", "CAPTURED", 100);
    refundPayment("p1");
    std::string secondResult = refundPayment("p1");
    return secondResult == "ALREADY_REFUNDED" && getWalletBalance() == 100;
}

bool caseF2() {
    resetPayments();
    createPayment("p2", "CAPTURED", 250);
    refundPayment("p2");
    refundPayment("p2");
    std::string thirdResult = refundPayment("p2");
    return thirdResult == "ALREADY_REFUNDED" && getWalletBalance() == 250;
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
