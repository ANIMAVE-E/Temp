#include <string>
#include <map>

std::map<std::string, std::string>& getJobs() {
    static std::map<std::string, std::string> jobs;
    return jobs;
}
int& getTotalCreditedRef() {
    static int totalCredited = 0;
    return totalCredited;
}

void resetJobs() {
    getJobs().clear();
    getTotalCreditedRef() = 0;
}

void createJob(const std::string& jobId, const std::string& status) {
    getJobs()[jobId] = status;
}

std::string getJobStatus(const std::string& jobId) {
    auto it = getJobs().find(jobId);
    return it == getJobs().end() ? "" : it->second;
}

void setJobStatus(const std::string& jobId, const std::string& status) {
    getJobs()[jobId] = status;
}

void creditAccount(int amount) {
    getTotalCreditedRef() += amount;
}

int getTotalCredited() {
    return getTotalCreditedRef();
}
