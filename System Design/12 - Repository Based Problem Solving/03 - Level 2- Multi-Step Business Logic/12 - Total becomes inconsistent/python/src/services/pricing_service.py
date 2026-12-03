class PricingService:
    def calculate_total(self, items):
        total = 0
        for item in items:
            subtotal = item['quantity'] * item['unitPrice']
            if item['quantity'] >= 5:
                subtotal *= 0.8
            total += subtotal
        return total
