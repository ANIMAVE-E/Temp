#include <iostream>
#include <string>
#include <vector>

struct User {
    int id;
    std::string email;
    std::string name;
};

std::vector<User>& getUsers();
User registerUser(const std::string& email, const std::string& name);

bool attempt(const std::string& email, const std::string& name) {
    try {
        registerUser(email, name);
        return true;
    } catch (const std::exception&) {
        return false;
    }
}

bool runCase(std::vector<std::pair<std::string,std::string>> attempts, int expectedCount) {
    getUsers().clear();
    for (auto& a : attempts) attempt(a.first, a.second);
    return (int)getUsers().size() == expectedCount;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"a@x.com","A"},{"b@x.com","B"}}, 2);
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"a@x.com","A"},{"a@x.com","A2"}}, 1);
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{"a@x.com","A"},{"b@x.com","B"},{"a@x.com","A2"},{"a@x.com","A3"}}, 2);
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
