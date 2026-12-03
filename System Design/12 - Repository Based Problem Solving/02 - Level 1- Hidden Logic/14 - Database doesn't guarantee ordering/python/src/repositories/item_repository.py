class ItemRepository:
    def __init__(self):
        self.items = {}

    def save(self, item):
        self.items[item['id']] = item

    def list_all(self):
        return list(self.items.values())
