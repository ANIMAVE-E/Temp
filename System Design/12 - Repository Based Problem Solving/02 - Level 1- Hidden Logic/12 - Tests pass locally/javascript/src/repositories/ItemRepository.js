class ItemRepository {
  constructor() { this.items = new Map(); }
  save(item) { this.items.set(item.id, item); }
  // Simulates a real database's storage, which makes NO guarantee about
  // what order rows come back in without an explicit ORDER BY, items
  // could physically be stored in any order at all.
  listAll() {
    return Array.from(this.items.values());
  }
}
module.exports = { ItemRepository };
