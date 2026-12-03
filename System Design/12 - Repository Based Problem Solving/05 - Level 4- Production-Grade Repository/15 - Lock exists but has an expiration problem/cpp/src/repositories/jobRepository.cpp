#include <string>
#include <map>

std::map<std::string, int>& getLockExpiryMap() {
    static std::map<std::string, int> lockExpiry;
    return lockExpiry;
}

void resetJobs() {
    getLockExpiryMap().clear();
}

bool getLockExpiry(const std::string& jobId, int& out) {
    auto it = getLockExpiryMap().find(jobId);
    if (it == getLockExpiryMap().end()) return false;
    out = it->second;
    return true;
}

void setLock(const std::string& jobId, int expiresAt) {
    getLockExpiryMap()[jobId] = expiresAt;
}
