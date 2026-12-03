// BUG: picks whichever item the repository's storage happens to hand
// back first, instead of explicitly finding the item with the lowest id.
class ItemService {
  constructor(itemRepository) {
    this.itemRepository = itemRepository;
  }

  getItemWithLowestId() {
    const all = this.itemRepository.listAll();
    if (all.length === 0) return null;
    return all[0];
  }
}
module.exports = { ItemService };
