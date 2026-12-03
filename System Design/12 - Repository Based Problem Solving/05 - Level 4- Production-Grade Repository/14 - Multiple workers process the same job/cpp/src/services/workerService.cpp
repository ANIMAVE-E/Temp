#include <string>

struct ClaimToken {
    std::string jobId;
    bool wasLockedAtCheck;
};

bool isLocked(const std::string& jobId);
void setLocked(const std::string& jobId, bool locked);

// A worker's claim attempt: check whether the job is already locked, then
// (separately) commit to locking it. Split into two steps to represent the
// gap between a worker's "is this free?" check and its "okay, I'm taking
// it" write actually landing.
ClaimToken startClaim(const std::string& jobId) {
    return ClaimToken{jobId, isLocked(jobId)};
}

// BUG: commitClaim() trusts the check that happened back in startClaim()
// and never re-checks the lock right before claiming. If another worker's
// claim landed in between, both workers still believe they got the job.
bool commitClaim(const ClaimToken& token) {
    setLocked(token.jobId, true);
    return !token.wasLockedAtCheck;
}
