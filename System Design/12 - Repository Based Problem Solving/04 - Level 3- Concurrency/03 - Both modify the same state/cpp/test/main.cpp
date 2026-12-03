#include <iostream>
#include <string>
#include <vector>

struct Req { std::string slotId; std::string userId; };
struct Result { bool success; int bookingId; };

void resetSlots();
void addSlot(const std::string& id);
void resetBookings();
void resetIdGenerator();
std::vector<Result> bookSlots(const std::vector<Req>& requests);

bool runCase(std::vector<std::string> slotIds, std::vector<Req> requests, int expectedSuccesses) {
    resetSlots();
    resetBookings();
    resetIdGenerator();
    for (auto& s : slotIds) addSlot(s);

    std::vector<Result> results = bookSlots(requests);
    int successes = 0;
    for (auto& r : results) if (r.success) successes++;
    return successes == expectedSuccesses;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({"S0"}, {{"S0", "u1"}}, 1);
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({"S1"}, {{"S1", "u1"}, {"S1", "u2"}, {"S1", "u3"}}, 1);
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({"S2", "S3"}, {{"S2", "u1"}, {"S2", "u2"}, {"S3", "u3"}, {"S3", "u4"}}, 2);
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
