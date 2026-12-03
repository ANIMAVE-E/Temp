#include <string>
#include <map>

std::map<std::string, double>& getRecords() {
    static std::map<std::string, double> records;
    return records;
}

void resetRecords() {
    getRecords().clear();
}

bool hasKey(const std::string& key) {
    return getRecords().count(key) > 0;
}

double getTotalAfter(const std::string& key) {
    return getRecords()[key];
}

void setRecord(const std::string& key, double totalAfter) {
    getRecords()[key] = totalAfter;
}

bool tryReserve(const std::string& key) {
    auto& records = getRecords();
    if (records.count(key) > 0) return false;
    records[key] = 0;
    return true;
}
