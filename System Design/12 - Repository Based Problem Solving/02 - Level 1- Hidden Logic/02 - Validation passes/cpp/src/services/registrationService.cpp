#include <string>
#include <regex>
#include <stdexcept>

struct User {
    int id;
    std::string email;
    std::string name;
};

std::vector<User>& getUsers();
void saveUser(const User& user);
bool findByEmail(const std::string& email);

bool isValidEmail(const std::string& email) {
    static const std::regex pattern("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    return std::regex_match(email, pattern);
}

int nextId = 1;

User registerUser(const std::string& email, const std::string& name) {
    if (!isValidEmail(email)) throw std::runtime_error("Invalid email format");
    User user{nextId++, email, name};
    saveUser(user);
    return user;
}
