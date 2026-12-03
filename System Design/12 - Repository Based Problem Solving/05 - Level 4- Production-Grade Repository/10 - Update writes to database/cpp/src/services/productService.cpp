#include <string>

void writeToDatabase(const std::string& productId, int price);
bool readFromDatabase(const std::string& productId, int& out);
void writeToCache(const std::string& productId, int price);
bool readFromCache(const std::string& productId, int& out);

// BUG: updatePrice() writes the new price to the database but never
// touches the cache. The database is correct, but any reader going
// through the cache keeps seeing the old price indefinitely.
std::string updatePrice(const std::string& productId, int newPrice) {
    writeToDatabase(productId, newPrice);
    return "UPDATED";
}

bool getPrice(const std::string& productId, int& out) {
    if (readFromCache(productId, out)) return true;
    if (!readFromDatabase(productId, out)) return false;
    writeToCache(productId, out);
    return true;
}
