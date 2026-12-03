#include <string>

void creditAccount(int amount);
void setJobStatus(const std::string& jobId, const std::string& status);

// BUG: never checks whether the job has already been picked up and
// completed before applying the credit.
std::string processJob(const std::string& jobId, int creditAmount) {
    creditAccount(creditAmount);
    setJobStatus(jobId, "COMPLETED");
    return "PROCESSED";
}
