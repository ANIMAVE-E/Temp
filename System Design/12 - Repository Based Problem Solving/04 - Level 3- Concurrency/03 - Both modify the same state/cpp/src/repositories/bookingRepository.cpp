#include <string>
#include <map>

struct Booking { int id; std::string slotId; std::string userId; };

std::map<int, Booking>& getBookings() {
    static std::map<int, Booking> bookings;
    return bookings;
}

void resetBookings() {
    getBookings().clear();
}

void saveBooking(int id, const std::string& slotId, const std::string& userId) {
    getBookings()[id] = Booking{id, slotId, userId};
}
