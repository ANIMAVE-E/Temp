class TicketService:
    def __init__(self, ticket_repository):
        self.ticket_repository = ticket_repository

    async def buy_ticket(self):
        count = await self.ticket_repository.get_available_ticket_count()
        if count <= 0:
            return 'SOLD_OUT'
        await self.ticket_repository.decrement_available_ticket_count()
        return 'RESERVED'
