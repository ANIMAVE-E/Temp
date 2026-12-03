#include <string>

void startWrite(const std::string& userId);
void commitWrite(const std::string& userId, const std::string& email);
void publish(const std::string& userId);

// BUG: publishes the "user registered" event immediately after issuing
// the write, without waiting for the database transaction to actually
// commit first.
std::string registerUser(const std::string& userId, const std::string& email) {
    startWrite(userId);
    publish(userId);
    commitWrite(userId, email);
    return "REGISTERED";
}
