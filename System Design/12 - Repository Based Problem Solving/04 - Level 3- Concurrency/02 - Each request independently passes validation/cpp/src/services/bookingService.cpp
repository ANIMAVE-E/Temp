#include <string>

int readAvailableSeatCount();
void decrementAvailableSeatCount();

struct BookingAttempt {
    int countSeen;
};

// Booking is split into two phases: start (checks the available seat
// count) and commit (actually decrements it), matching how a real
// queued/distributed booking system separates checking availability
// from confirming it.
// BUG: start() just reads the current count with no lock held, and
// commit() blindly trusts whatever start() saw earlier. If two
// attempts both start() (both see a count of 1, the last seat) before
// either one commit()s, both go on to book that same last seat.
BookingAttempt startBooking() {
    BookingAttempt attempt;
    attempt.countSeen = readAvailableSeatCount();
    return attempt;
}

std::string commitBooking(const BookingAttempt& attempt) {
    if (attempt.countSeen <= 0) return "SOLD_OUT";
    decrementAvailableSeatCount();
    return "RESERVED";
}
