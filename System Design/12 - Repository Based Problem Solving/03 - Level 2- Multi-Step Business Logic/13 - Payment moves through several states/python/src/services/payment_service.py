class PaymentService:
    def __init__(self, payment_repository):
        self.payment_repository = payment_repository

    def authorize(self, payment_id):
        if self.payment_repository.get_state(payment_id) != 'PENDING':
            return 'INVALID_TRANSITION'
        self.payment_repository.set_state(payment_id, 'AUTHORIZED')
        return 'AUTHORIZED'

    def capture(self, payment_id):
        if self.payment_repository.get_state(payment_id) != 'AUTHORIZED':
            return 'INVALID_TRANSITION'
        self.payment_repository.set_state(payment_id, 'COMPLETE')
        return 'CAPTURED'

    def refund(self, payment_id):
        if self.payment_repository.get_state(payment_id) != 'CAPTURED':
            return 'INVALID_TRANSITION'
        self.payment_repository.set_state(payment_id, 'REFUNDED')
        return 'REFUNDED'
