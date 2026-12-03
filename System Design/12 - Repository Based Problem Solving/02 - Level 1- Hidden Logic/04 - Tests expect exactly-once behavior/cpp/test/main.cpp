#include <iostream>
#include <string>
#include <vector>

int sendNotification(const std::string& userId, const std::string& message, const std::string& idempotencyKey);
void resetKeys();

extern int sentCount;

struct Call { std::string userId, message, key; };

bool runCase(std::vector<Call> calls, int expectedCount) {
    sentCount = 0;
    resetKeys();
    for (auto& c : calls) sendNotification(c.userId, c.message, c.key);
    return sentCount == expectedCount;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"u1","hi","k1"}}, 1);
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"u1","hi","k1"},{"u1","hi","k1"}}, 1);
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{"u2","hey","k2"},{"u2","hey","k2"},{"u3","yo","k3"}}, 2);
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
