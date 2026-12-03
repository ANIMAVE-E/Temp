#include <iostream>
#include <string>

void resetJobs();
bool claimJob(const std::string& jobId, const std::string& workerId, int currentTime, int lockDurationTicks);
bool releaseLock(const std::string& jobId, const std::string& workerId);

bool caseP1() {
    resetJobs();
    bool claimedA = claimJob("job1", "workerA", 0, 100);
    bool released = releaseLock("job1", "workerA");
    bool claimedB = claimJob("job1", "workerB", 1, 100);
    return claimedA && released && claimedB;
}

bool caseF1() {
    resetJobs();
    claimJob("job1", "workerA", 0, 100);
    claimJob("job1", "workerB", 1, 100);
    releaseLock("job1", "workerB");
    bool claimedC = claimJob("job1", "workerC", 2, 100);
    return !claimedC;
}

bool caseF2() {
    resetJobs();
    claimJob("job2", "workerX", 0, 50);
    claimJob("job2", "workerY", 1, 50);
    releaseLock("job2", "workerY");
    bool claimedZ = claimJob("job2", "workerZ", 2, 50);
    return !claimedZ;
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
