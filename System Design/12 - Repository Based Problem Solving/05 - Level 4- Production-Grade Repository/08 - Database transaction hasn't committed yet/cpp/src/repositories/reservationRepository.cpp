#include <string>
#include <map>
#include <functional>

std::map<std::string, std::string>& getReservations() {
    static std::map<std::string, std::string> reservations;
    return reservations;
}

void resetReservations() {
    getReservations().clear();
}

void startWrite(const std::string& reservationId) {
    // Represents the transaction beginning; nothing is visible yet.
}

void commitWrite(const std::string& reservationId, const std::string& sku) {
    getReservations()[reservationId] = sku;
}

std::string getSku(const std::string& reservationId) {
    auto it = getReservations().find(reservationId);
    return it == getReservations().end() ? "" : it->second;
}

std::function<void(const std::string&)>& getListener() {
    static std::function<void(const std::string&)> listener;
    return listener;
}

void subscribe(std::function<void(const std::string&)> listener) {
    getListener() = listener;
}

void publish(const std::string& reservationId) {
    if (getListener()) getListener()(reservationId);
}
