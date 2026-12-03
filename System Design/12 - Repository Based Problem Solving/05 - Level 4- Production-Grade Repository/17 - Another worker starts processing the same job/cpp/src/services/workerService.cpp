#include <string>

struct JobLock {
    std::string ownerId;
    int expiresAt;
};

bool getLock(const std::string& jobId, JobLock& out);
void setLock(const std::string& jobId, const std::string& ownerId, int expiresAt);
void clearLock(const std::string& jobId);

bool claimJob(const std::string& jobId, const std::string& workerId, int currentTime, int lockDurationTicks) {
    JobLock lock;
    if (getLock(jobId, lock) && lock.expiresAt > currentTime) {
        return false;
    }
    setLock(jobId, workerId, currentTime + lockDurationTicks);
    return true;
}

// BUG: releaseLock() clears the job's lock unconditionally, without
// checking that the caller is actually the worker who currently holds
// it. A worker whose earlier claim attempt failed (because someone else
// already had the job) can still call releaseLock() and rip the lock
// out from under whoever actually owns it, letting a third worker start
// processing the same job while the real owner is still working.
bool releaseLock(const std::string& jobId, const std::string& workerId) {
    clearLock(jobId);
    return true;
}
