#include <string>

std::string getJobStatus(const std::string& jobId);
void setJobStatus(const std::string& jobId, const std::string& status);
void creditAccount(const std::string& jobId, int amount);

// BUG: checks the job's STATUS field to decide whether it's already
// been processed. If a worker crashes after crediting the account but
// before the status update commits, the job is left looking PENDING
// again even though it was already credited, and a retry credits it a
// second time.
std::string processJob(const std::string& jobId, int creditAmount) {
    if (getJobStatus(jobId) == "COMPLETED") return "ALREADY_PROCESSED";
    creditAccount(jobId, creditAmount);
    setJobStatus(jobId, "COMPLETED");
    return "PROCESSED";
}
