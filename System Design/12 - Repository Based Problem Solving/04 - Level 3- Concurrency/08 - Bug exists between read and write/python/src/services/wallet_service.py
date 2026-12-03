class WalletService:
    def __init__(self, wallet_repository):
        self.wallet_repository = wallet_repository

    async def deposit(self, amount):
        balance = await self.wallet_repository.get_balance()
        await self.wallet_repository.set_balance(balance + amount)
        return 'DEPOSITED'

    async def withdraw(self, amount):
        balance = await self.wallet_repository.get_balance()
        if balance < amount:
            return 'INSUFFICIENT_FUNDS'
        await self.wallet_repository.set_balance(balance - amount)
        return 'WITHDRAWN'
