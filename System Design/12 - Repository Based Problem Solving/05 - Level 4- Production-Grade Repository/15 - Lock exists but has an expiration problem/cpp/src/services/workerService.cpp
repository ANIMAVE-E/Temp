#include <string>

bool getLockExpiry(const std::string& jobId, int& out);
void setLock(const std::string& jobId, int expiresAt);

// BUG: claimJob() treats the mere presence of a lock record as proof the
// job is still locked, without checking whether that lock's expiry has
// already passed. Once a worker locks a job and never releases it
// (crashes, network partition, whatever), the lock record never goes
// away, so every future claim attempt is rejected forever, even though
// the lock itself expired long ago.
bool claimJob(const std::string& jobId, int currentTime, int lockDurationTicks) {
    int expiry;
    if (getLockExpiry(jobId, expiry)) {
        return false;
    }
    setLock(jobId, currentTime + lockDurationTicks);
    return true;
}
