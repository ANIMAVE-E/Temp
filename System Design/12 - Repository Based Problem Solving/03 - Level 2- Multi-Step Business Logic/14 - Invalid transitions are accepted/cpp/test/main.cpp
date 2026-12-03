#include <iostream>
#include <string>

void resetPayments();
void createPayment(const std::string& paymentId, const std::string& state);
std::string getPaymentState(const std::string& paymentId);
std::string authorizePayment(const std::string& paymentId);
std::string capturePayment(const std::string& paymentId);
std::string refundPayment(const std::string& paymentId);

bool caseP1() {
    resetPayments();
    createPayment("p1", "PENDING");
    authorizePayment("p1");
    std::string result = capturePayment("p1");
    return result == "CAPTURED" && getPaymentState("p1") == "CAPTURED";
}

bool caseF1() {
    resetPayments();
    createPayment("p1", "PENDING");
    std::string result = capturePayment("p1");
    return result == "INVALID_TRANSITION" && getPaymentState("p1") == "PENDING";
}

bool caseF2() {
    resetPayments();
    createPayment("p1", "REFUNDED");
    std::string result = capturePayment("p1");
    return result == "INVALID_TRANSITION" && getPaymentState("p1") == "REFUNDED";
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
