#include <string>

double round2(double n);

double totalCharged = 0;

double processPayment(int orderId, double amount, const std::string& idempotencyKey) {
    totalCharged = round2(totalCharged + amount);
    return totalCharged;
}
