#include <string>
#include <map>
#include <vector>

struct Slot { std::string id; std::string status; };

std::map<std::string, Slot>& getSlots() {
    static std::map<std::string, Slot> slots;
    return slots;
}

void resetSlots() {
    getSlots().clear();
}

void addSlot(const std::string& id) {
    getSlots()[id] = Slot{id, "AVAILABLE"};
}

// Two-phase simulation of the async findById: since Piston's C++ build
// cannot link std::thread (-pthread is not available), all N concurrent
// reads are simulated as happening before any write, matching the
// deterministic event-loop ordering the JS/Python/Java ports rely on.
bool slotExists(const std::string& id) {
    return getSlots().count(id) > 0;
}

std::string slotStatus(const std::string& id) {
    return getSlots()[id].status;
}

void markBooked(const std::string& id) {
    if (slotExists(id)) getSlots()[id].status = "BOOKED";
}

bool tryReserve(const std::string& id) {
    auto& slots = getSlots();
    auto it = slots.find(id);
    if (it == slots.end() || it->second.status == "BOOKED") return false;
    it->second.status = "BOOKED";
    return true;
}
