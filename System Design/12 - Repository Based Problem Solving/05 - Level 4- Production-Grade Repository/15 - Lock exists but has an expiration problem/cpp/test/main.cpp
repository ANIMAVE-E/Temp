#include <iostream>
#include <string>

void resetJobs();
bool claimJob(const std::string& jobId, int currentTime, int lockDurationTicks);

bool caseP1() {
    resetJobs();
    bool claimed = claimJob("job1", 0, 10);
    return claimed;
}

bool caseF1() {
    resetJobs();
    claimJob("job1", 0, 5);
    bool claimed = claimJob("job1", 10, 5);
    return claimed;
}

bool caseF2() {
    resetJobs();
    claimJob("job2", 0, 3);
    bool claimed = claimJob("job2", 100, 3);
    return claimed;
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
