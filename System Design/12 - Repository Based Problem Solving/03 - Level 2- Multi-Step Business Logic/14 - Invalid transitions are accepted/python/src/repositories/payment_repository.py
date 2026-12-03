class PaymentRepository:
    def __init__(self):
        self.payments = {}

    def create_payment(self, payment_id, state):
        self.payments[payment_id] = {'state': state}

    def get_state(self, payment_id):
        p = self.payments.get(payment_id)
        return p['state'] if p else None

    def set_state(self, payment_id, state):
        p = self.payments.get(payment_id)
        if p:
            p['state'] = state
