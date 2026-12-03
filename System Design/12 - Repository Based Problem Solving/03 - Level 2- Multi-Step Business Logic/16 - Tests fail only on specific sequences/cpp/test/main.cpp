#include <iostream>
#include <string>

void resetPayments();
void createPayment(const std::string& paymentId);
std::string getPaymentState(const std::string& paymentId);
std::string authorizePayment(const std::string& paymentId);
std::string cancelPayment(const std::string& paymentId);
std::string capturePayment(const std::string& paymentId);

bool caseP1() {
    resetPayments();
    createPayment("p1");
    authorizePayment("p1");
    std::string result = capturePayment("p1");
    return result == "CAPTURED" && getPaymentState("p1") == "CAPTURED";
}

bool caseF1() {
    resetPayments();
    createPayment("p1");
    authorizePayment("p1");
    cancelPayment("p1");
    std::string result = capturePayment("p1");
    return result == "INVALID_TRANSITION" && getPaymentState("p1") == "CANCELLED";
}

bool caseF2() {
    resetPayments();
    createPayment("p2");
    authorizePayment("p2");
    cancelPayment("p2");
    std::string result = capturePayment("p2");
    return result == "INVALID_TRANSITION" && getPaymentState("p2") == "CANCELLED";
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
