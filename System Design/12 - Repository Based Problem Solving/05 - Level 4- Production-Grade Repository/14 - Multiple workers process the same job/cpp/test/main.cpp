#include <iostream>
#include <string>

struct ClaimToken {
    std::string jobId;
    bool wasLockedAtCheck;
};

void resetJobs();
ClaimToken startClaim(const std::string& jobId);
bool commitClaim(const ClaimToken& token);

bool caseP1() {
    resetJobs();
    ClaimToken token = startClaim("job1");
    bool claimed = commitClaim(token);
    return claimed;
}

bool caseF1() {
    resetJobs();
    ClaimToken tokenA = startClaim("job1");
    ClaimToken tokenB = startClaim("job1");
    bool claimedA = commitClaim(tokenA);
    bool claimedB = commitClaim(tokenB);
    int claimCount = (claimedA ? 1 : 0) + (claimedB ? 1 : 0);
    return claimCount == 1;
}

bool caseF2() {
    resetJobs();
    ClaimToken tokenA = startClaim("job2");
    ClaimToken tokenB = startClaim("job2");
    ClaimToken tokenC = startClaim("job2");
    bool claimedA = commitClaim(tokenA);
    bool claimedB = commitClaim(tokenB);
    bool claimedC = commitClaim(tokenC);
    int claimCount = (claimedA ? 1 : 0) + (claimedB ? 1 : 0) + (claimedC ? 1 : 0);
    return claimCount == 1;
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
