#include <string>
#include <map>

std::map<std::string, bool>& getLocks() {
    static std::map<std::string, bool> locks;
    return locks;
}

void resetJobs() {
    getLocks().clear();
}

bool isLocked(const std::string& jobId) {
    auto it = getLocks().find(jobId);
    if (it == getLocks().end()) return false;
    return it->second;
}

void setLocked(const std::string& jobId, bool locked) {
    getLocks()[jobId] = locked;
}
