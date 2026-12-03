#include <string>
#include <vector>

struct User {
    int id;
    std::string email;
    std::string name;
};

std::vector<User>& getUsers() {
    static std::vector<User> users;
    return users;
}

void saveUser(const User& user) {
    getUsers().push_back(user);
}

bool findByEmail(const std::string& email) {
    for (auto& u : getUsers()) {
        if (u.email == email) return true;
    }
    return false;
}
