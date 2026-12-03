#include <iostream>
#include <string>

void resetJobs();
void createJob(const std::string& jobId, const std::string& status);
void setJobStatus(const std::string& jobId, const std::string& status);
int getTotalCredited();
std::string processJob(const std::string& jobId, int creditAmount);

bool caseP1() {
    resetJobs();
    createJob("job1", "PENDING");
    std::string result = processJob("job1", 10);
    return result == "PROCESSED" && getTotalCredited() == 10;
}

bool caseF1() {
    resetJobs();
    createJob("job1", "PENDING");
    processJob("job1", 10);
    setJobStatus("job1", "PENDING");
    std::string retry1 = processJob("job1", 10);
    setJobStatus("job1", "PENDING");
    std::string retry2 = processJob("job1", 10);
    return retry1 == "ALREADY_PROCESSED" && retry2 == "ALREADY_PROCESSED" && getTotalCredited() == 10;
}

bool caseF2() {
    resetJobs();
    createJob("job2", "PENDING");
    processJob("job2", 40);
    setJobStatus("job2", "PENDING");
    std::string retry1 = processJob("job2", 40);
    setJobStatus("job2", "PENDING");
    std::string retry2 = processJob("job2", 40);
    return retry1 == "ALREADY_PROCESSED" && retry2 == "ALREADY_PROCESSED" && getTotalCredited() == 40;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = caseP1();
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = caseF1();
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = caseF2();
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
