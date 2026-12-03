#include <string>

bool hasKey(const std::string& key);
void setKey(const std::string& key);

int sentCount = 0;

int sendNotification(const std::string& userId, const std::string& message, const std::string& idempotencyKey) {
    sentCount++;
    setKey(idempotencyKey);
    return sentCount;
}
