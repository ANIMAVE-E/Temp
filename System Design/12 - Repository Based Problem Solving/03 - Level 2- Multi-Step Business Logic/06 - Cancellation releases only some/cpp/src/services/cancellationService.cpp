#include <string>
#include <vector>

struct Resource { std::string id, type; };

std::vector<Resource> getResources(const std::string& reservationId);
void releaseResource(const std::string& resourceId);

// BUG: only releases resources of type "room", as if add-on resources
// somehow free themselves.
std::string cancelReservation(const std::string& reservationId) {
    auto resources = getResources(reservationId);
    if (resources.empty()) return "NOT_FOUND";
    for (auto& resource : resources) {
        if (resource.type == "room") {
            releaseResource(resource.id);
        }
    }
    return "CANCELLED";
}
