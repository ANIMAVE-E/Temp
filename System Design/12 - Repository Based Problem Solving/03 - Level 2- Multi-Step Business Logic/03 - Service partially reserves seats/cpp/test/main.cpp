#include <iostream>
#include <string>
#include <vector>

void resetTickets();
bool isTicketAvailable(const std::string& ticketId);
void reserveTicket(const std::string& ticketId);
void releaseTicket(const std::string& ticketId);
std::string reserveTickets(const std::vector<std::string>& ticketIds);

bool runCase(std::vector<std::string> preReserved, std::vector<std::string> requestTickets, std::string expectedResult, std::vector<std::pair<std::string,bool>> expectedAvailability) {
    resetTickets();
    for (auto& t : preReserved) reserveTicket(t);
    std::string result = reserveTickets(requestTickets);
    if (result != expectedResult) return false;
    for (auto& kv : expectedAvailability) {
        if (isTicketAvailable(kv.first) != kv.second) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({}, {"t1","t2","t3"}, "RESERVED", {{"t1",false},{"t2",false},{"t3",false}});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({"t3"}, {"t1","t2","t3"}, "FAILED", {{"t1",true},{"t2",true},{"t3",false}});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({"t4"}, {"t1","t2","t3","t4"}, "FAILED", {{"t1",true},{"t2",true},{"t3",true},{"t4",false}});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
