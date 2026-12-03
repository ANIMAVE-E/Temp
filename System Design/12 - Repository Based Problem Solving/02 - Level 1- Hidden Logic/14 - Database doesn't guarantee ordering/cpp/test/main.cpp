#include <iostream>
#include <string>
#include <vector>

struct Item { std::string id, name; };

void resetItems();
void saveItem(const std::string& id, const std::string& name);
std::vector<Item> getPage(int pageNumber, int pageSize);

bool runCase(std::vector<std::string> insertOrder, int pageNumber, int pageSize, std::vector<std::string> expectedIds) {
    resetItems();
    for (auto& id : insertOrder) saveItem(id, "name-" + id);
    auto items = getPage(pageNumber, pageSize);
    if (items.size() != expectedIds.size()) return false;
    for (size_t i = 0; i < items.size(); i++) {
        if (items[i].id != expectedIds[i]) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({"a","b","c","d"}, 1, 2, {"a","b"});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({"c","a","d","b"}, 1, 2, {"a","b"});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({"z","x","a","y"}, 2, 2, {"y","z"});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
