#include <iostream>
#include <string>

void resetJobs();
bool claimJob(const std::string& jobId, int currentTime, int lockDurationTicks);
bool extendLock(const std::string& jobId, int currentTime, int additionalTicks);

bool caseP1() {
    resetJobs();
    claimJob("job1", 0, 5);
    bool extended = extendLock("job1", 3, 10);
    return extended;
}

bool caseF1() {
    resetJobs();
    claimJob("job1", 0, 5);
    extendLock("job1", 3, 10);
    bool claimed = claimJob("job1", 6, 5);
    return !claimed;
}

bool caseF2() {
    resetJobs();
    claimJob("job2", 0, 3);
    extendLock("job2", 2, 20);
    bool claimed = claimJob("job2", 10, 3);
    return !claimed;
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
