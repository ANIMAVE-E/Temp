import java.util.*;

class ItemService {
  ItemRepository itemRepository;
  ItemService(ItemRepository itemRepository) { this.itemRepository = itemRepository; }

  ItemModel getItemWithLowestId() {
    List<ItemModel> all = itemRepository.listAll();
    if (all.isEmpty()) return null;
    return all.get(0);
  }
}
