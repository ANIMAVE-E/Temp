#include <iostream>
#include <string>
#include <vector>
#include <cstdio>
double processPayment(double amount, std::string region, double discountPercent);

struct Case { std::string id; double amount; std::string region; double discount; std::string expected; };

std::string fmt2(double n) {
    char buf[64];
    snprintf(buf, sizeof(buf), "%.2f", n);
    return std::string(buf);
}

int main() {
    std::vector<Case> cases = {
        {"P1", 50, "NONE", 0, "52.00"},
        {"P2", 150, "NONE", 0, "152.00"},
        {"F1", 50, "US", 10, "50.60"},
        {"F2", 50, "EU", 10, "56.00"},
        {"F6", 100, "US", 10, "99.20"},
        {"F10", 100, "CA", 10, "103.70"},
        {"F13", 150, "IN", 10, "161.30"},
        {"F17", 200, "EU", 10, "218.00"},
        {"F21", 250, "US", 10, "245.00"},
        {"F25", 250, "CA", 10, "256.25"},
        {"F28", 300, "IN", 10, "320.60"},
        {"F30", 300, "CA", 10, "307.10"},
    };
    int passed = 0;
    for (auto &c : cases) {
        std::string actual = fmt2(processPayment(c.amount, c.region, c.discount));
        bool ok = actual == c.expected;
        if (ok) passed++;
        std::cout << (ok ? "PASS" : "FAIL") << " " << c.id << std::endl;
    }
    std::cout << "RESULT " << passed << "/" << cases.size() << std::endl;
    return 0;
}
