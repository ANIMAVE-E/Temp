#include <string>

int getBalance();
void setBalance(int balance);

// BUG: rejects a withdrawal whenever the balance is less than OR EQUAL
// to the amount, instead of strictly less than.
std::string withdraw(int amount) {
    int balance = getBalance();
    if (balance <= amount) return "INSUFFICIENT_FUNDS";
    setBalance(balance - amount);
    return "WITHDRAWN";
}
