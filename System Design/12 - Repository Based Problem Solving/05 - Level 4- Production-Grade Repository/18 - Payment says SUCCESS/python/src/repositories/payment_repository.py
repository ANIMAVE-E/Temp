class PaymentRepository:
    def __init__(self):
        self.statuses = {}

    # Simulates an actual call to a payment gateway: only a valid card
    # and a positive amount result in a real charge going through.
    def charge_card(self, order_id, amount, card_is_valid):
        return card_is_valid and amount > 0

    def record_payment_status(self, order_id, status):
        self.statuses[order_id] = status

    def get_payment_status(self, order_id):
        return self.statuses.get(order_id)
