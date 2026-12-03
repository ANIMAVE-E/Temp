#include <string>
#include <vector>
#include <algorithm>

struct Item { std::string id, name; };

std::vector<Item> listAllItems();

// BUG: paginates over the repository's raw, unsorted storage order
// instead of sorting by id first.
std::vector<Item> getPage(int pageNumber, int pageSize) {
    std::vector<Item> all = listAllItems();
    int start = (pageNumber - 1) * pageSize;
    if (start >= (int)all.size()) return {};
    int end = std::min(start + pageSize, (int)all.size());
    return std::vector<Item>(all.begin() + start, all.begin() + end);
}
