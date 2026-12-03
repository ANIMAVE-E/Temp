#include <string>

int getTotalCredited();
void setTotalCredited(int amount);
void setJobStatus(const std::string& jobId, const std::string& status);

struct JobService {
    int cachedTotal;
};

JobService createJobService() {
    JobService svc;
    svc.cachedTotal = getTotalCredited();
    return svc;
}

// BUG: keeps computing every job's credit against the total cached
// when the service was created, instead of re-reading the current
// total each time. Processing a single job looks fine, but processing
// a SECOND, different job right after computes its result from the
// ORIGINAL total again, silently undoing the first job's credit.
std::string processJob(JobService& svc, const std::string& jobId, int creditAmount) {
    setTotalCredited(svc.cachedTotal + creditAmount);
    setJobStatus(jobId, "COMPLETED");
    return "PROCESSED";
}
