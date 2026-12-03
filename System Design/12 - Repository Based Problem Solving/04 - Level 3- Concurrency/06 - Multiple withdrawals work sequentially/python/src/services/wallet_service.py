class WalletService:
    def __init__(self, wallet_repository):
        self.wallet_repository = wallet_repository
        self.cached_balance = wallet_repository.get_balance()

    def withdraw(self, amount):
        if self.cached_balance < amount:
            return 'INSUFFICIENT_FUNDS'
        self.wallet_repository.set_balance(self.cached_balance - amount)
        return 'WITHDRAWN'
