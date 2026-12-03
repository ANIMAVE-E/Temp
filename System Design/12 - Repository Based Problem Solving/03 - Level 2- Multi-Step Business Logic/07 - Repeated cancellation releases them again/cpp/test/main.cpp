#include <iostream>
#include <string>
#include <vector>

void resetAll();
bool isResourceAvailable(const std::string& resourceId);
void reserveResource(const std::string& resourceId);
void createReservation(const std::string& reservationId, const std::vector<std::string>& resourceIds);
std::string cancelReservation(const std::string& reservationId);

bool caseP1() {
    resetAll();
    reserveResource("seat1");
    createReservation("res1", {"seat1"});
    std::string result = cancelReservation("res1");
    return result == "CANCELLED" && isResourceAvailable("seat1");
}

bool caseF1() {
    resetAll();
    reserveResource("seat1");
    createReservation("res1", {"seat1"});
    cancelReservation("res1");
    reserveResource("seat1");
    std::string secondResult = cancelReservation("res1");
    return secondResult == "ALREADY_CANCELLED" && !isResourceAvailable("seat1");
}

bool caseF2() {
    resetAll();
    reserveResource("seat2");
    reserveResource("seat3");
    createReservation("res2", {"seat2", "seat3"});
    cancelReservation("res2");
    reserveResource("seat2");
    std::string secondResult = cancelReservation("res2");
    return secondResult == "ALREADY_CANCELLED" && !isResourceAvailable("seat2");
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
