class WalletRepository:
    def __init__(self, balance):
        self.balance = balance

    def get_balance(self):
        return self.balance

    def charge(self, amount):
        if self.balance < amount:
            return False
        self.balance -= amount
        return True
