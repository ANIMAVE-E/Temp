#include <string>

int getStock();
void decrementStock(int quantity);

struct OrderAttempt {
    int stockSeen;
    int quantity;
};

// Placing an order is split into two phases: start (checks the stock)
// and commit (actually decrements it), matching how a real
// queued/distributed order system separates checking availability
// from confirming it.
// BUG: start() just reads the current stock with no lock held, and
// commit() blindly trusts whatever start() saw earlier. If two orders
// both request the last remaining items at the same time, both can see
// the same not-yet-decremented stock and pass validation.
OrderAttempt startOrder(int quantity) {
    OrderAttempt attempt;
    attempt.stockSeen = getStock();
    attempt.quantity = quantity;
    return attempt;
}

std::string commitOrder(const OrderAttempt& attempt) {
    if (attempt.stockSeen < attempt.quantity) return "INSUFFICIENT_STOCK";
    decrementStock(attempt.quantity);
    return "RESERVED";
}
