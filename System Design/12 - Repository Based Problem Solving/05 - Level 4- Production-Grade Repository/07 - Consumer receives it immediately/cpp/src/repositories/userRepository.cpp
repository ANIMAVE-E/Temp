#include <string>
#include <map>
#include <functional>

std::map<std::string, std::string>& getUsers() {
    static std::map<std::string, std::string> users;
    return users;
}

void resetUsers() {
    getUsers().clear();
}

void startWrite(const std::string& userId) {
    // Represents the transaction beginning; nothing is visible yet.
}

void commitWrite(const std::string& userId, const std::string& email) {
    getUsers()[userId] = email;
}

std::string getEmail(const std::string& userId) {
    auto it = getUsers().find(userId);
    return it == getUsers().end() ? "" : it->second;
}

std::function<void(const std::string&)>& getListener() {
    static std::function<void(const std::string&)> listener;
    return listener;
}

void subscribe(std::function<void(const std::string&)> listener) {
    getListener() = listener;
}

void publish(const std::string& userId) {
    if (getListener()) getListener()(userId);
}
