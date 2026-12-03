#include <string>

int readAvailableTicketCount();
void decrementAvailableTicketCount();

struct PurchaseAttempt {
    int countSeen;
};

// Purchasing is split into two phases: start (checks the available
// ticket count) and commit (actually decrements it), matching how a
// real queued/distributed booking system separates checking
// availability from confirming it.
// BUG: start() just reads the current count with no lock held, and
// commit() blindly trusts whatever start() saw earlier. A test with
// only two simultaneous attempts can pass by coincidence, but with
// three or more simultaneous attempts for the last couple of tickets,
// every one of them can see the same not-yet-decremented count.
PurchaseAttempt startPurchase() {
    PurchaseAttempt attempt;
    attempt.countSeen = readAvailableTicketCount();
    return attempt;
}

std::string commitPurchase(const PurchaseAttempt& attempt) {
    if (attempt.countSeen <= 0) return "SOLD_OUT";
    decrementAvailableTicketCount();
    return "RESERVED";
}
