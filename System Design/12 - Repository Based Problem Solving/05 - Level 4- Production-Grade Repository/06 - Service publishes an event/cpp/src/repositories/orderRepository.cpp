#include <string>
#include <set>
#include <map>
#include <functional>

std::set<std::string>& getOrders() {
    static std::set<std::string> orders;
    return orders;
}

void resetOrders() {
    getOrders().clear();
}

void startWrite(const std::string& orderId) {
    // Represents the transaction beginning; nothing is visible yet.
}

void commitWrite(const std::string& orderId) {
    getOrders().insert(orderId);
}

bool recordExists(const std::string& orderId) {
    return getOrders().find(orderId) != getOrders().end();
}

std::function<void(const std::string&)>& getListener() {
    static std::function<void(const std::string&)> listener;
    return listener;
}

void subscribe(std::function<void(const std::string&)> listener) {
    getListener() = listener;
}

void publish(const std::string& orderId) {
    if (getListener()) getListener()(orderId);
}
