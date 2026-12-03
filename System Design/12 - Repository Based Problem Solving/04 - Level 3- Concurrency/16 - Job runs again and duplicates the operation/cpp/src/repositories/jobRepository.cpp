#include <string>
#include <map>
#include <set>

std::map<std::string, std::string>& getJobs() {
    static std::map<std::string, std::string> jobs;
    return jobs;
}
int& getTotalCreditedRef() {
    static int totalCredited = 0;
    return totalCredited;
}
std::set<std::string>& getCreditedJobIds() {
    static std::set<std::string> creditedJobIds;
    return creditedJobIds;
}

void resetJobs() {
    getJobs().clear();
    getTotalCreditedRef() = 0;
    getCreditedJobIds().clear();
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

void creditAccount(const std::string& jobId, int amount) {
    getTotalCreditedRef() += amount;
    getCreditedJobIds().insert(jobId);
}

bool hasBeenCredited(const std::string& jobId) {
    return getCreditedJobIds().find(jobId) != getCreditedJobIds().end();
}

int getTotalCredited() {
    return getTotalCreditedRef();
}
