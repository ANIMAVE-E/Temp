class PaymentService:
    def __init__(self, payment_repository):
        self.payment_repository = payment_repository

    def refund(self, payment_id):
        state = self.payment_repository.get_state(payment_id)
        if state == 'PENDING' or state == 'AUTHORIZED':
            return 'INVALID_TRANSITION'
        amount = self.payment_repository.get_amount(payment_id)
        self.payment_repository.credit_wallet(amount)
        self.payment_repository.set_state(payment_id, 'REFUNDED')
        return 'REFUNDED'
