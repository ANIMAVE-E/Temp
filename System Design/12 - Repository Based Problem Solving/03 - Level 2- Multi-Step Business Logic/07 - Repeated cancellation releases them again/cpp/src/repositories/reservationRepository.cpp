#include <string>
#include <set>
#include <map>
#include <vector>

struct ReservationRecord {
    std::vector<std::string> resourceIds;
    std::string status;
};

std::set<std::string>& getReservedResources() {
    static std::set<std::string> reservedResources;
    return reservedResources;
}
std::map<std::string, ReservationRecord>& getReservations() {
    static std::map<std::string, ReservationRecord> reservations;
    return reservations;
}

void resetAll() {
    getReservedResources().clear();
    getReservations().clear();
}

bool isResourceAvailable(const std::string& resourceId) {
    return getReservedResources().find(resourceId) == getReservedResources().end();
}
void reserveResource(const std::string& resourceId) {
    getReservedResources().insert(resourceId);
}
void releaseResource(const std::string& resourceId) {
    getReservedResources().erase(resourceId);
}

void createReservation(const std::string& reservationId, const std::vector<std::string>& resourceIds) {
    getReservations()[reservationId] = ReservationRecord{resourceIds, "ACTIVE"};
}
std::vector<std::string> getResourceIds(const std::string& reservationId) {
    auto it = getReservations().find(reservationId);
    if (it == getReservations().end()) return {};
    return it->second.resourceIds;
}
bool getStatus(const std::string& reservationId, std::string& out) {
    auto it = getReservations().find(reservationId);
    if (it == getReservations().end()) return false;
    out = it->second.status;
    return true;
}
void setStatus(const std::string& reservationId, const std::string& status) {
    auto it = getReservations().find(reservationId);
    if (it != getReservations().end()) it->second.status = status;
}
