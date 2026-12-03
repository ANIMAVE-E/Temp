#include <string>

void deleteFromDatabase(const std::string& productId);
bool readFromDatabase(const std::string& productId, int& out);
void writeToCache(const std::string& productId, int price);
bool readFromCache(const std::string& productId, int& out);
bool isCached(const std::string& productId);

// BUG: deleteProduct() removes the row from the database but never
// clears the cache entry. Anyone reading through the cache keeps
// seeing the deleted product's old price as if it still existed.
std::string deleteProduct(const std::string& productId) {
    deleteFromDatabase(productId);
    return "DELETED";
}

bool getPrice(const std::string& productId, int& out) {
    if (isCached(productId)) {
        return readFromCache(productId, out);
    }
    if (!readFromDatabase(productId, out)) return false;
    writeToCache(productId, out);
    return true;
}
