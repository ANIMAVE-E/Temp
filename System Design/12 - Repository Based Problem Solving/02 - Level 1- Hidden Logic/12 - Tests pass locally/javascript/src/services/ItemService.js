// BUG: returns whatever order the repository's underlying storage
// happens to hand back, with no explicit sort.
class ItemService {
  constructor(itemRepository) {
    this.itemRepository = itemRepository;
  }

  listItemsSortedById() {
    return this.itemRepository.listAll();
  }
}
module.exports = { ItemService };
