#include <iostream>
#include <string>
#include <map>
#include <functional>

void resetUsers();
std::string getEmail(const std::string& userId);
void subscribe(std::function<void(const std::string&)> listener);
std::string registerUser(const std::string& userId, const std::string& email);

std::map<std::string, std::string> consumerResults;

void handleEvent(const std::string& userId) {
    consumerResults[userId] = getEmail(userId);
}

bool caseP1() {
    resetUsers();
    consumerResults.clear();
    subscribe(handleEvent);
    registerUser("user1", "alice@example.com");
    return getEmail("user1") == "alice@example.com";
}

bool caseF1() {
    resetUsers();
    consumerResults.clear();
    subscribe(handleEvent);
    registerUser("user1", "alice@example.com");
    return consumerResults["user1"] == "alice@example.com";
}

bool caseF2() {
    resetUsers();
    consumerResults.clear();
    subscribe(handleEvent);
    registerUser("user2", "bob@example.com");
    return consumerResults["user2"] == "bob@example.com";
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
