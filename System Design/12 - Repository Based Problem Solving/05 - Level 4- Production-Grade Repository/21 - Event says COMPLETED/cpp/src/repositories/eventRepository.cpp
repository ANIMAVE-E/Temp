#include <string>
#include <map>

std::map<std::string, std::string>& getEvents() {
    static std::map<std::string, std::string> events;
    return events;
}

void resetEvents() {
    getEvents().clear();
}

void publishEvent(const std::string& orderId, const std::string& eventType) {
    getEvents()[orderId] = eventType;
}

bool getLastEvent(const std::string& orderId, std::string& out) {
    auto it = getEvents().find(orderId);
    if (it == getEvents().end()) return false;
    out = it->second;
    return true;
}
