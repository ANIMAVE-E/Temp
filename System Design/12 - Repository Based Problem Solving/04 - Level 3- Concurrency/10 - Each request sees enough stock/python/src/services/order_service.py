class OrderService:
    def __init__(self, inventory_repository):
        self.inventory_repository = inventory_repository

    async def place_order(self, quantity):
        stock = await self.inventory_repository.get_stock()
        if stock < quantity:
            return 'INSUFFICIENT_STOCK'
        await self.inventory_repository.decrement_stock(quantity)
        return 'RESERVED'
