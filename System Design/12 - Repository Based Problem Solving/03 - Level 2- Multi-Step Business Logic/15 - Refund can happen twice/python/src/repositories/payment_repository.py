class PaymentRepository:
    def __init__(self):
        self.payments = {}
        self.wallet_balance = 0

    def create_payment(self, payment_id, state, amount):
        self.payments[payment_id] = {'state': state, 'amount': amount}

    def get_state(self, payment_id):
        p = self.payments.get(payment_id)
        return p['state'] if p else None

    def get_amount(self, payment_id):
        p = self.payments.get(payment_id)
        return p['amount'] if p else 0

    def set_state(self, payment_id, state):
        p = self.payments.get(payment_id)
        if p:
            p['state'] = state

    def credit_wallet(self, amount):
        self.wallet_balance += amount

    def get_wallet_balance(self):
        return self.wallet_balance
