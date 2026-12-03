class ItemService:
    def __init__(self, item_repository):
        self.item_repository = item_repository

    def get_page(self, page_number, page_size):
        all_items = self.item_repository.list_all()
        start = (page_number - 1) * page_size
        return all_items[start:start + page_size]
