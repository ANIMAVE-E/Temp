// BUG: paginates over the repository's raw, unsorted storage order
// instead of sorting by id first, so which items land on which page
// depends on incidental storage order, not on id.
class ItemService {
  constructor(itemRepository) {
    this.itemRepository = itemRepository;
  }

  getPage(pageNumber, pageSize) {
    const all = this.itemRepository.listAll();
    const start = (pageNumber - 1) * pageSize;
    return all.slice(start, start + pageSize);
  }
}
module.exports = { ItemService };
