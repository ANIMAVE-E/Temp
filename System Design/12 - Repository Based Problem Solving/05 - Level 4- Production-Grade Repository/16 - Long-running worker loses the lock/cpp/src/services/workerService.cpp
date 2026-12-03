#include <string>

bool getLockExpiry(const std::string& jobId, int& out);
void setLock(const std::string& jobId, int expiresAt);

bool claimJob(const std::string& jobId, int currentTime, int lockDurationTicks) {
    int expiry;
    if (getLockExpiry(jobId, expiry) && expiry > currentTime) {
        return false;
    }
    setLock(jobId, currentTime + lockDurationTicks);
    return true;
}

// BUG: extendLock() computes the renewed expiry but never writes it back
// to the repository. A worker that's still processing a long-running job
// calls this to push its lock further into the future, believes it
// succeeded, but the stored expiry never actually changes. Once the
// original, shorter expiry passes, another worker sees the job as free
// and starts processing it too, even though the first worker is still
// legitimately working on it.
bool extendLock(const std::string& jobId, int currentTime, int additionalTicks) {
    int expiry;
    if (!getLockExpiry(jobId, expiry)) return false;
    int newExpiry = currentTime + additionalTicks;
    return true;
}
