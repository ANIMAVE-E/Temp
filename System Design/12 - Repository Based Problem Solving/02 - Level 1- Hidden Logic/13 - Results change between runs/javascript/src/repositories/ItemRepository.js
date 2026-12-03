class ItemRepository {
  constructor() { this.items = new Map(); }
  save(item) { this.items.set(item.id, item); }
  // Simulates a real database's storage, which makes NO guarantee about
  // what order rows come back in without an explicit ORDER BY, items
  // could physically be stored in whatever order writes happened to land.
  listAll() {
    return Array.from(this.items.values());
  }
}
module.exports = { ItemRepository };
