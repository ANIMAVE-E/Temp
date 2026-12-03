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

void setJobStatus(const std::string& jobId, const std::string& status) {
    getJobs()[jobId] = status;
}

int getTotalCredited() {
    return getTotalCreditedRef();
}

void setTotalCredited(int amount) {
    getTotalCreditedRef() = amount;
}
