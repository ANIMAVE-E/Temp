#include <iostream>
#include <string>
#include <vector>

struct Resource { std::string id, type; };

void resetAll();
bool isResourceAvailable(const std::string& resourceId);
void reserveResource(const std::string& resourceId);
void createReservation(const std::string& reservationId, const std::vector<Resource>& resources);
std::string cancelReservation(const std::string& reservationId);

bool runCase(std::string reservationId, std::vector<Resource> resources, std::string expectedResult, std::vector<std::pair<std::string,bool>> expectedAvailability) {
    resetAll();
    for (auto& r : resources) reserveResource(r.id);
    createReservation(reservationId, resources);
    std::string result = cancelReservation(reservationId);
    if (result != expectedResult) return false;
    for (auto& kv : expectedAvailability) {
        if (isResourceAvailable(kv.first) != kv.second) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase("res1", {{"room1","room"}}, "CANCELLED", {{"room1",true}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase("res2", {{"room2","room"},{"parking2","addon"},{"breakfast2","addon"}}, "CANCELLED", {{"room2",true},{"parking2",true},{"breakfast2",true}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase("res3", {{"room3","room"},{"parking3","addon"}}, "CANCELLED", {{"room3",true},{"parking3",true}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
