#include <string>
#include <vector>

struct Item { std::string id, name; };

std::vector<Item> listAllItems();

// BUG: returns whatever order the repository's underlying storage
// happens to hand back, with no explicit sort.
std::vector<Item> listItemsSortedById() {
    return listAllItems();
}
