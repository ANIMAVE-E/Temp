#include <string>
#include <map>

struct JobLock {
    std::string ownerId;
    int expiresAt;
};

std::map<std::string, JobLock>& getLocksMap() {
    static std::map<std::string, JobLock> locks;
    return locks;
}

void resetJobs() {
    getLocksMap().clear();
}

bool getLock(const std::string& jobId, JobLock& out) {
    auto it = getLocksMap().find(jobId);
    if (it == getLocksMap().end()) return false;
    out = it->second;
    return true;
}

void setLock(const std::string& jobId, const std::string& ownerId, int expiresAt) {
    getLocksMap()[jobId] = JobLock{ownerId, expiresAt};
}

void clearLock(const std::string& jobId) {
    getLocksMap().erase(jobId);
}
