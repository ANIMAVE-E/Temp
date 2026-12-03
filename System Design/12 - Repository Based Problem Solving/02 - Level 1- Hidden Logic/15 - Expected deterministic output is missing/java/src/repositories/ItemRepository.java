import java.util.*;

class ItemRepository {
  Map<String, ItemModel> items = new LinkedHashMap<>();
  void save(ItemModel item) { items.put(item.id, item); }
  List<ItemModel> listAll() { return new ArrayList<>(items.values()); }
}
