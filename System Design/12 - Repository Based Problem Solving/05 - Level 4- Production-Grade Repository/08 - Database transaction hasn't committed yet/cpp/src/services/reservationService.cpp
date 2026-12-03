#include <string>

void startWrite(const std::string& reservationId);
void commitWrite(const std::string& reservationId, const std::string& sku);
void publish(const std::string& reservationId);

// BUG: publishes the "stock reserved" event immediately after issuing
// the write, without waiting for the database transaction to actually
// commit first.
std::string reserveStock(const std::string& reservationId, const std::string& sku) {
    startWrite(reservationId);
    publish(reservationId);
    commitWrite(reservationId, sku);
    return "RESERVED";
}
