#include <iostream>
#include <string>
#include <vector>
#include <algorithm>

struct Item { std::string id, name; };
struct Req { std::string id; int delayMs; };

void resetItems();
void saveItem(const std::string& id, const std::string& name);
std::vector<Item> listItemsSortedById();

bool runCase(std::vector<Req> requests, std::vector<std::string> expectedIds) {
    resetItems();
    std::vector<Req> byCompletion = requests;
    std::sort(byCompletion.begin(), byCompletion.end(), [](const Req& a, const Req& b) {
        return a.delayMs < b.delayMs;
    });
    for (auto& r : byCompletion) saveItem(r.id, "name-" + r.id);
    auto items = listItemsSortedById();
    if (items.size() != expectedIds.size()) return false;
    for (size_t i = 0; i < items.size(); i++) {
        if (items[i].id != expectedIds[i]) return false;
    }
    return true;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({{"a",10},{"b",20},{"c",30}}, {"a","b","c"});
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({{"c",5},{"a",15},{"b",25}}, {"a","b","c"});
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({{"z",5},{"x",10},{"y",15},{"a",20}}, {"a","x","y","z"});
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
