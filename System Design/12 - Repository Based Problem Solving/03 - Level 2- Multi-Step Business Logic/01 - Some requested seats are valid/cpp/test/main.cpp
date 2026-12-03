#include <iostream>
#include <string>
#include <vector>
#include <map>

void resetSeats();
bool isSeatAvailable(const std::string& seatId);
void reserveSeat(const std::string& seatId);
std::string reserveSeats(const std::vector<std::string>& seatIds);

bool runCase(std::vector<std::string> preReserved, std::vector<std::string> requestSeats, std::string expectedResult, std::vector<std::pair<std::string,bool>> expectedAvailability) {
    resetSeats();
    for (auto& s : preReserved) reserveSeat(s);
    std::string result = reserveSeats(requestSeats);
    if (result != expectedResult) return false;
    for (auto& kv : expectedAvailability) {
        if (isSeatAvailable(kv.first) != kv.second) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({}, {"s1","s2","s3"}, "RESERVED", {{"s1",false},{"s2",false},{"s3",false}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({"s2"}, {"s1","s2","s3"}, "FAILED", {{"s1",true},{"s2",false},{"s3",true}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({"s2","s4"}, {"s1","s2","s3","s4"}, "FAILED", {{"s1",true},{"s2",false},{"s3",true},{"s4",false}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
