import asyncio


class TicketRepository:
    def __init__(self, available_ticket_count):
        self.available_ticket_count = available_ticket_count

    async def get_available_ticket_count(self):
        await asyncio.sleep(0)
        return self.available_ticket_count

    async def decrement_available_ticket_count(self):
        await asyncio.sleep(0)
        self.available_ticket_count -= 1
