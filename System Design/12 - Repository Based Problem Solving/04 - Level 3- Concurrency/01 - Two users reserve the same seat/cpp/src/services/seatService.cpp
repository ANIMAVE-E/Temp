#include <string>

bool isSeatAvailable(const std::string& seatId);
void reserveSeat(const std::string& seatId);

struct ReservationAttempt {
    std::string seatId;
    bool available;
};

// Reservation is split into two phases: start (checks availability) and
// commit (actually reserves), matching how a real queued/distributed
// booking system separates "checking a seat" from "confirming it" so a
// user can be shown availability before committing.
// BUG: start() just reads current availability with no lock held, and
// commit() blindly trusts whatever start() saw earlier. If two attempts
// both start() (both see the seat as available) before either one
// commit()s, both go on to "reserve" the same seat.
ReservationAttempt startReservation(const std::string& seatId) {
    ReservationAttempt attempt;
    attempt.seatId = seatId;
    attempt.available = isSeatAvailable(seatId);
    return attempt;
}

std::string commitReservation(const ReservationAttempt& attempt) {
    if (!attempt.available) return "UNAVAILABLE";
    reserveSeat(attempt.seatId);
    return "RESERVED";
}
