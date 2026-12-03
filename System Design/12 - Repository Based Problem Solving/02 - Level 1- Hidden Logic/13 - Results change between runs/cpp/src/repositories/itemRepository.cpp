#include <string>
#include <vector>
#include <map>

struct Item { std::string id, name; };

std::vector<std::string>& getInsertOrder() {
    static std::vector<std::string> order;
    return order;
}
std::map<std::string, Item>& getItems() {
    static std::map<std::string, Item> items;
    return items;
}

void resetItems() {
    getInsertOrder().clear();
    getItems().clear();
}

void saveItem(const std::string& id, const std::string& name) {
    if (getItems().find(id) == getItems().end()) getInsertOrder().push_back(id);
    getItems()[id] = Item{id, name};
}

// Simulates a real database's storage, which makes NO guarantee about
// what order rows come back in without an explicit ORDER BY, returns
// items in raw insertion order (not sorted), matching an arbitrary
// storage order.
std::vector<Item> listAllItems() {
    std::vector<Item> result;
    for (auto& id : getInsertOrder()) result.push_back(getItems()[id]);
    return result;
}
