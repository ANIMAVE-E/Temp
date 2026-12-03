#include <iostream>
#include <string>
#include <vector>

struct Item { std::string id, name; };

void resetItems();
void saveItem(const std::string& id, const std::string& name);
bool getItemWithLowestId(Item& out);

bool runCase(std::vector<std::string> insertOrder, std::string expectedId) {
    resetItems();
    for (auto& id : insertOrder) saveItem(id, "name-" + id);
    Item out;
    bool found = getItemWithLowestId(out);
    return found && out.id == expectedId;
}

int main() {
    int passed = 0, total = 3;

    bool p1 = runCase({"a","b","c"}, "a");
    std::cout << (p1 ? "PASS" : "FAIL") << " P1" << std::endl;
    if (p1) passed++;

    bool f1 = runCase({"c","a","b"}, "a");
    std::cout << (f1 ? "PASS" : "FAIL") << " F1" << std::endl;
    if (f1) passed++;

    bool f2 = runCase({"z","x","y","a"}, "a");
    std::cout << (f2 ? "PASS" : "FAIL") << " F2" << std::endl;
    if (f2) passed++;

    std::cout << "RESULT " << passed << "/" << total << std::endl;
    return 0;
}
