#include <string>
#include <vector>

struct Item { std::string id, name; };

std::vector<Item> listAllItems();

// BUG: picks whichever item the repository's storage happens to hand
// back first, instead of explicitly finding the item with the lowest id.
bool getItemWithLowestId(Item& out) {
    auto all = listAllItems();
    if (all.empty()) return false;
    out = all[0];
    return true;
}
