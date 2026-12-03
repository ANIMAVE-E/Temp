class ItemService:
    def __init__(self, item_repository):
        self.item_repository = item_repository

    def list_items_sorted_by_id(self):
        return self.item_repository.list_all()
