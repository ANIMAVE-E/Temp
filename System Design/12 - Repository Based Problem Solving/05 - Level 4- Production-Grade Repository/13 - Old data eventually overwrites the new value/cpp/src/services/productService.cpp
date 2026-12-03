#include <string>

struct ReadToken {
    std::string productId;
    bool hit;
    int value;
};

void writeToDatabase(const std::string& productId, int price);
bool readFromDatabase(const std::string& productId, int& out);
void writeToCache(const std::string& productId, int price);
bool readFromCache(const std::string& productId, int& out);
bool isCached(const std::string& productId);

std::string updatePrice(const std::string& productId, int newPrice) {
    writeToDatabase(productId, newPrice);
    writeToCache(productId, newPrice);
    return "UPDATED";
}

int getPrice(const std::string& productId) {
    int out;
    if (readFromCache(productId, out)) return out;
    readFromDatabase(productId, out);
    writeToCache(productId, out);
    return out;
}

// A slow reader: the database fetch happens now, but writing the fetched
// value into the cache is deferred until commitRead() is called, simulating
// a read whose cache-populate step lands after some delay (e.g. a slow
// network hop back from a replica).
ReadToken startRead(const std::string& productId) {
    int out;
    if (readFromCache(productId, out)) {
        return ReadToken{productId, true, out};
    }
    readFromDatabase(productId, out);
    return ReadToken{productId, false, out};
}

// BUG: commitRead() blindly writes the value it fetched earlier into the
// cache, even if a concurrent update has since written a fresher value
// there. A slow reader that finishes after a fast writer silently stomps
// the fresh value with the stale one it read earlier.
int commitRead(const ReadToken& token) {
    if (!token.hit) {
        writeToCache(token.productId, token.value);
    }
    return token.value;
}
