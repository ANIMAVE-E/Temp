#include <string>

bool getSku(const std::string& orderId, std::string& out);

// BUG: looks up the record exactly once when the event arrives. If the
// record isn't visible yet, the consumer immediately gives up instead
// of trying again a few times before concluding it's really missing.
bool handleEvent(const std::string& orderId, std::string& out) {
    return getSku(orderId, out);
}
