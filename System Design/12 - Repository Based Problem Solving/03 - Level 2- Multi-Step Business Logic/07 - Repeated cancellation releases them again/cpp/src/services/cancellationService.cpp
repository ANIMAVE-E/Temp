#include <string>
#include <vector>

bool getStatus(const std::string& reservationId, std::string& out);
std::vector<std::string> getResourceIds(const std::string& reservationId);
void releaseResource(const std::string& resourceId);
void setStatus(const std::string& reservationId, const std::string& status);

// BUG: doesn't check whether the reservation was already cancelled
// before releasing its resources again.
std::string cancelReservation(const std::string& reservationId) {
    std::string status;
    if (!getStatus(reservationId, status)) return "NOT_FOUND";

    auto resourceIds = getResourceIds(reservationId);
    for (auto& resourceId : resourceIds) {
        releaseResource(resourceId);
    }
    setStatus(reservationId, "CANCELLED");
    return "CANCELLED";
}
