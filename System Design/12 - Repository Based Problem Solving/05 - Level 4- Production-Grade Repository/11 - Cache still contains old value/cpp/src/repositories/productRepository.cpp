#include <string>
#include <map>

std::map<std::string, int>& getDatabase() {
    static std::map<std::string, int> database;
    return database;
}

std::map<std::string, int>& getCache() {
    static std::map<std::string, int> cache;
    return cache;
}

void resetProducts() {
    getDatabase().clear();
    getCache().clear();
}

void writeToDatabase(const std::string& productId, int price) {
    getDatabase()[productId] = price;
}

bool readFromDatabase(const std::string& productId, int& out) {
    auto it = getDatabase().find(productId);
    if (it == getDatabase().end()) return false;
    out = it->second;
    return true;
}

void deleteFromDatabase(const std::string& productId) {
    getDatabase().erase(productId);
}

void writeToCache(const std::string& productId, int price) {
    getCache()[productId] = price;
}

bool readFromCache(const std::string& productId, int& out) {
    auto it = getCache().find(productId);
    if (it == getCache().end()) return false;
    out = it->second;
    return true;
}

bool isCached(const std::string& productId) {
    return getCache().find(productId) != getCache().end();
}

void deleteFromCache(const std::string& productId) {
    getCache().erase(productId);
}
