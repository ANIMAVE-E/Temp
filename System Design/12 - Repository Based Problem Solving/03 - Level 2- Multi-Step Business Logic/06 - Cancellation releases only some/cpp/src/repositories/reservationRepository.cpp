#include <string>
#include <set>
#include <map>
#include <vector>

struct Resource { std::string id, type; };

std::set<std::string>& getReservedResources() {
    static std::set<std::string> reservedResources;
    return reservedResources;
}
std::map<std::string, std::vector<Resource>>& getReservations() {
    static std::map<std::string, std::vector<Resource>> reservations;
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

void createReservation(const std::string& reservationId, const std::vector<Resource>& resources) {
    getReservations()[reservationId] = resources;
}
std::vector<Resource> getResources(const std::string& reservationId) {
    auto it = getReservations().find(reservationId);
    if (it == getReservations().end()) return {};
    return it->second;
}
