#include <string>
#include <set>
#include <map>
#include <vector>

std::set<std::string>& getReservedResources() {
    static std::set<std::string> reservedResources;
    return reservedResources;
}
std::map<std::string, std::vector<std::string>>& getReservations() {
    static std::map<std::string, std::vector<std::string>> reservations;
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
    getReservations()[reservationId] = resourceIds;
}
std::vector<std::string> getResourceIds(const std::string& reservationId) {
    auto it = getReservations().find(reservationId);
    if (it == getReservations().end()) return {};
    return it->second;
}
