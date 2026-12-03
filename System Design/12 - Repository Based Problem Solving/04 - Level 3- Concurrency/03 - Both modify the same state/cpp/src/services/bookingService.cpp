#include <string>
#include <vector>

bool slotExists(const std::string& id);
std::string slotStatus(const std::string& id);
void markBooked(const std::string& id);
int nextId();
void saveBooking(int id, const std::string& slotId, const std::string& userId);

struct Req { std::string slotId; std::string userId; };
struct Result { bool success; int bookingId; };

// BUG: reads the slot's status for every request first (simulating N
// concurrent async reads all completing before any write), then books
// every request that saw AVAILABLE, so two concurrent requests for the
// same slot can both succeed.
std::vector<Result> bookSlots(const std::vector<Req>& requests) {
    std::vector<std::string> reads;
    for (size_t i = 0; i < requests.size(); i++) {
        if (!slotExists(requests[i].slotId)) {
            reads.push_back("NOT_FOUND");
        } else {
            reads.push_back(slotStatus(requests[i].slotId));
        }
    }

    std::vector<Result> results;
    for (size_t i = 0; i < requests.size(); i++) {
        if (reads[i] == "NOT_FOUND" || reads[i] == "BOOKED") {
            results.push_back(Result{false, -1});
            continue;
        }
        int id = nextId();
        saveBooking(id, requests[i].slotId, requests[i].userId);
        markBooked(requests[i].slotId);
        results.push_back(Result{true, id});
    }
    return results;
}
