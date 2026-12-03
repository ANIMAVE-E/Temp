#include <string>

void startWrite(const std::string& orderId);
void commitWrite(const std::string& orderId);
void publish(const std::string& orderId);

// BUG: publishes the "order created" event immediately after issuing
// the write, without waiting for the database transaction to actually
// commit first. A fast consumer that reacts to the event right away
// can end up looking up the order before the write has landed.
std::string createOrder(const std::string& orderId) {
    startWrite(orderId);
    publish(orderId);
    commitWrite(orderId);
    return "CREATED";
}
