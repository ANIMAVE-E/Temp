#include <iostream>
#include <string>
#include <array>
#include <algorithm>

struct ReservationAttempt {
    std::string seatId;
    bool available;
};

void resetSeats();
ReservationAttempt startReservation(const std::string& seatId);
std::string commitReservation(const ReservationAttempt& attempt);

std::array<std::string, 2> runTwoConcurrent(const std::string& seatIdA, const std::string& seatIdB) {
    resetSeats();
    // Both users' requests start (check availability) before either one
    // commits, simulating two requests arriving at the same time.
    ReservationAttempt attemptA = startReservation(seatIdA);
    ReservationAttempt attemptB = startReservation(seatIdB);
    std::array<std::string, 2> results;
    results[0] = commitReservation(attemptA);
    results[1] = commitReservation(attemptB);
    return results;
}

bool caseP1() {
    auto results = runTwoConcurrent("s0a", "s0b");
    return results[0] == "RESERVED" && results[1] == "RESERVED";
}

bool caseF1() {
    auto results = runTwoConcurrent("s3", "s3");
    std::array<std::string, 2> sorted = results;
    std::sort(sorted.begin(), sorted.end());
    return sorted[0] == "RESERVED" && sorted[1] == "UNAVAILABLE";
}

bool caseF2() {
    auto results = runTwoConcurrent("s4", "s4");
    std::array<std::string, 2> sorted = results;
    std::sort(sorted.begin(), sorted.end());
    return sorted[0] == "RESERVED" && sorted[1] == "UNAVAILABLE";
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
