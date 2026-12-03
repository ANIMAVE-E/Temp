class ItemService:
    def __init__(self, item_repository):
        self.item_repository = item_repository

    def get_item_with_lowest_id(self):
        all_items = self.item_repository.list_all()
        if not all_items:
            return None
        return all_items[0]
