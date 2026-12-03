#include <iostream>
#include <string>
#include <vector>

void resetRooms();
bool isRoomAvailable(const std::string& roomId);
void reserveRoom(const std::string& roomId);
std::string bookRooms(const std::vector<std::string>& roomIds);

bool runCase(std::vector<std::string> preReserved, std::vector<std::string> requestRooms, std::string expectedResult, std::vector<std::pair<std::string,bool>> expectedAvailability) {
    resetRooms();
    for (auto& r : preReserved) reserveRoom(r);
    std::string result = bookRooms(requestRooms);
    if (result != expectedResult) return false;
    for (auto& kv : expectedAvailability) {
        if (isRoomAvailable(kv.first) != kv.second) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({}, {"r1","r2","r3"}, "RESERVED", {{"r1",false},{"r2",false},{"r3",false}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({"r3"}, {"r1","r2","r3"}, "FAILED", {{"r1",true},{"r2",true},{"r3",false}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({"r4"}, {"r1","r2","r3","r4"}, "FAILED", {{"r1",true},{"r2",true},{"r3",true},{"r4",false}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
