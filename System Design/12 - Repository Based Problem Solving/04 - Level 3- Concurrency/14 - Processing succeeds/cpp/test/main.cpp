#include <iostream>
#include <string>

struct JobService {
    int cachedTotal;
};

void resetJobs();
void createJob(const std::string& jobId, const std::string& status);
int getTotalCredited();
JobService createJobService();
std::string processJob(JobService& svc, const std::string& jobId, int creditAmount);

bool caseP1() {
    resetJobs();
    createJob("job1", "PENDING");
    JobService svc = createJobService();
    std::string result = processJob(svc, "job1", 10);
    return result == "PROCESSED" && getTotalCredited() == 10;
}

bool caseF1() {
    resetJobs();
    createJob("job1", "PENDING");
    createJob("job2", "PENDING");
    JobService svc = createJobService();
    processJob(svc, "job1", 10);
    processJob(svc, "job2", 15);
    return getTotalCredited() == 25;
}

bool caseF2() {
    resetJobs();
    createJob("job1", "PENDING");
    createJob("job2", "PENDING");
    createJob("job3", "PENDING");
    JobService svc = createJobService();
    processJob(svc, "job1", 5);
    processJob(svc, "job2", 10);
    processJob(svc, "job3", 15);
    return getTotalCredited() == 30;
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
