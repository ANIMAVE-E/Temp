class PaymentService:
    def __init__(self, payment_repository):
        self.payment_repository = payment_repository

    def authorize(self, payment_id):
        if self.payment_repository.get_state(payment_id) != 'PENDING':
            return 'INVALID_TRANSITION'
        self.payment_repository.set_state(payment_id, 'AUTHORIZED')
        self.payment_repository.set_hold_active(payment_id, True)
        return 'AUTHORIZED'

    def cancel(self, payment_id):
        state = self.payment_repository.get_state(payment_id)
        if state != 'PENDING' and state != 'AUTHORIZED':
            return 'INVALID_TRANSITION'
        self.payment_repository.set_state(payment_id, 'CANCELLED')
        return 'CANCELLED'

    def capture(self, payment_id):
        if not self.payment_repository.get_hold_active(payment_id):
            return 'INVALID_TRANSITION'
        self.payment_repository.set_state(payment_id, 'CAPTURED')
        return 'CAPTURED'
