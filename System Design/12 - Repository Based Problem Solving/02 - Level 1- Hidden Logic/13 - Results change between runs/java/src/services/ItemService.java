import java.util.*;

class ItemService {
  ItemRepository itemRepository;
  ItemService(ItemRepository itemRepository) { this.itemRepository = itemRepository; }

  List<ItemModel> listItemsSortedById() {
    return itemRepository.listAll();
  }
}
