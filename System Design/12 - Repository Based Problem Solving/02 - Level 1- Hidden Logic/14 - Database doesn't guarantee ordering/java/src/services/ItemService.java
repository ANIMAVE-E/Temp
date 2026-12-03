import java.util.*;

class ItemService {
  ItemRepository itemRepository;
  ItemService(ItemRepository itemRepository) { this.itemRepository = itemRepository; }

  List<ItemModel> getPage(int pageNumber, int pageSize) {
    List<ItemModel> all = itemRepository.listAll();
    int start = (pageNumber - 1) * pageSize;
    int end = Math.min(start + pageSize, all.size());
    if (start >= all.size()) return new ArrayList<>();
    return new ArrayList<>(all.subList(start, end));
  }
}
