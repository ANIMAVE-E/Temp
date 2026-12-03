#include <string>
#include <vector>

std::vector<std::string> getResourceIds(const std::string& reservationId);
void releaseResource(const std::string& resourceId);

// BUG: a reservation can bundle several resources together, but this
// only releases the FIRST resource in the reservation's resource list.
std::string cancelReservation(const std::string& reservationId) {
    auto resourceIds = getResourceIds(reservationId);
    if (resourceIds.empty()) return "NOT_FOUND";
    releaseResource(resourceIds[0]);
    return "CANCELLED";
}
