class OrderService:
    def get_merged_quantities(self, items):
        merged = {}
        for item in items:
            merged[item['productId']] = item['quantity']
        return merged
