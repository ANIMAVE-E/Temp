#include <iostream>
#include <string>
#include <array>
#include <algorithm>

struct BookingAttempt {
    int countSeen;
};

void setAvailableSeatCount(int count);
int readAvailableSeatCount();
BookingAttempt startBooking();
std::string commitBooking(const BookingAttempt& attempt);

struct RunResult {
    std::string r1, r2;
    int finalCount;
};

RunResult runTwoConcurrent(int initialCount) {
    setAvailableSeatCount(initialCount);
    // Both requests start (check the count) before either one commits,
    // simulating two requests arriving at the same time.
    BookingAttempt attemptA = startBooking();
    BookingAttempt attemptB = startBooking();
    RunResult result;
    result.r1 = commitBooking(attemptA);
    result.r2 = commitBooking(attemptB);
    result.finalCount = readAvailableSeatCount();
    return result;
}

bool caseP1() {
    auto result = runTwoConcurrent(2);
    return result.r1 == "RESERVED" && result.r2 == "RESERVED" && result.finalCount == 0;
}

bool caseF1() {
    auto result = runTwoConcurrent(1);
    std::array<std::string, 2> sorted{result.r1, result.r2};
    std::sort(sorted.begin(), sorted.end());
    return sorted[0] == "RESERVED" && sorted[1] == "SOLD_OUT" && result.finalCount == 0;
}

bool caseF2() {
    auto result = runTwoConcurrent(1);
    std::array<std::string, 2> sorted{result.r1, result.r2};
    std::sort(sorted.begin(), sorted.end());
    return sorted[0] == "RESERVED" && sorted[1] == "SOLD_OUT" && result.finalCount == 0;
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
