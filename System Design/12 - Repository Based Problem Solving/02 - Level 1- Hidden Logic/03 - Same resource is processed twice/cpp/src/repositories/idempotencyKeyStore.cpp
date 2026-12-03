#include <string>
#include <set>

std::set<std::string>& getKeys() {
    static std::set<std::string> keys;
    return keys;
}

bool hasKey(const std::string& key) {
    return getKeys().count(key) > 0;
}

void setKey(const std::string& key) {
    getKeys().insert(key);
}

void resetKeys() {
    getKeys().clear();
}
