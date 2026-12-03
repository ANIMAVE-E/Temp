#include <string>
#include <cmath>

bool readFromDatabase(const std::string& productId, int& out);
void writeToCache(const std::string& productId, int price);
bool readFromCache(const std::string& productId, int& out);

int getPrice(const std::string& productId) {
    int out;
    if (readFromCache(productId, out)) return out;
    readFromDatabase(productId, out);
    writeToCache(productId, out);
    return out;
}

// BUG: applyDiscount computes a discounted price and writes it straight
// to the cache so the next read sees it immediately, but never persists
// the discount to the database. The database silently keeps the old
// price, and anyone reading it directly (or after a cache eviction)
// gets a stale, undiscounted price.
int applyDiscount(const std::string& productId, int discountPercent) {
    int currentPrice = getPrice(productId);
    int discountedPrice = static_cast<int>(std::round(currentPrice * (1.0 - discountPercent / 100.0)));
    writeToCache(productId, discountedPrice);
    return discountedPrice;
}
