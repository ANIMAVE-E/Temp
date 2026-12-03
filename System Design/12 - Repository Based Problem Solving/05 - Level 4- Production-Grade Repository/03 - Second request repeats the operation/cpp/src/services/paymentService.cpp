#include <string>
#include <vector>

bool hasKey(const std::string& key);
void setRecord(const std::string& key, double totalAfter);
double round2(double n);

double totalCharged = 0;

struct Call { int orderId; double amount; std::string key; };

// BUG: checks whether the key was already processed for every call first
// (simulating N concurrent async reads all completing before any write),
// then charges every call that saw no existing record, so concurrent
// retries with the same key double-charge.
void processPayments(const std::vector<Call>& calls) {
    std::vector<bool> exists;
    for (size_t i = 0; i < calls.size(); i++) {
        exists.push_back(hasKey(calls[i].key));
    }

    for (size_t i = 0; i < calls.size(); i++) {
        if (exists[i]) continue;
        totalCharged = round2(totalCharged + calls[i].amount);
        setRecord(calls[i].key, totalCharged);
    }
}
