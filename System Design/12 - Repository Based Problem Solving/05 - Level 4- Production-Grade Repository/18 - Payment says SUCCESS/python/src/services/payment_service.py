class PaymentService:
    def __init__(self, payment_repository):
        self.payment_repository = payment_repository

    # BUG: process_payment() calls the gateway but ignores whether the
    # charge actually succeeded, and unconditionally records the payment
    # as SUCCESS. A declined card or an invalid charge amount still
    # results in a payment record that says the customer was charged.
    def process_payment(self, order_id, amount, card_is_valid):
        self.payment_repository.charge_card(order_id, amount, card_is_valid)
        self.payment_repository.record_payment_status(order_id, 'SUCCESS')
        return 'SUCCESS'
