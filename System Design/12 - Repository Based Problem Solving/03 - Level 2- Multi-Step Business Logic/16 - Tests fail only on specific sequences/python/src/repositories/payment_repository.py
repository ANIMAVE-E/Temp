class PaymentRepository:
    def __init__(self):
        self.payments = {}

    def create_payment(self, payment_id):
        self.payments[payment_id] = {'state': 'PENDING', 'holdActive': False}

    def get_state(self, payment_id):
        p = self.payments.get(payment_id)
        return p['state'] if p else None

    def set_state(self, payment_id, state):
        p = self.payments.get(payment_id)
        if p:
            p['state'] = state

    def get_hold_active(self, payment_id):
        p = self.payments.get(payment_id)
        return p['holdActive'] if p else False

    def set_hold_active(self, payment_id, hold_active):
        p = self.payments.get(payment_id)
        if p:
            p['holdActive'] = hold_active
