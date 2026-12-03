import asyncio


class InventoryRepository:
    def __init__(self, stock):
        self.stock = stock

    async def get_stock(self):
        await asyncio.sleep(0)
        return self.stock

    async def decrement_stock(self, quantity):
        await asyncio.sleep(0)
        self.stock -= quantity
