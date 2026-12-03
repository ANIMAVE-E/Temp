class WalletService:
    def __init__(self, wallet_repository):
        self.wallet_repository = wallet_repository

    def withdraw(self, amount):
        balance = self.wallet_repository.get_balance()
        if balance <= amount:
            return 'INSUFFICIENT_FUNDS'
        self.wallet_repository.set_balance(balance - amount)
        return 'WITHDRAWN'
