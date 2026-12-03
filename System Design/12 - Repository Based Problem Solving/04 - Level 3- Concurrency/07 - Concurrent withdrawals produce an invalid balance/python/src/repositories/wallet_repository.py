import asyncio


class WalletRepository:
    def __init__(self, balance):
        self.balance = balance

    async def get_balance(self):
        await asyncio.sleep(0)
        return self.balance

    async def set_balance(self, balance):
        await asyncio.sleep(0)
        self.balance = balance
