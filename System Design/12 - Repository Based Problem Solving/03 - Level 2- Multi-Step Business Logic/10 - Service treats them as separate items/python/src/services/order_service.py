class OrderService:
    def get_order_summary(self, items):
        return [{'productId': item['productId'], 'totalQuantity': item['quantity']} for item in items]
