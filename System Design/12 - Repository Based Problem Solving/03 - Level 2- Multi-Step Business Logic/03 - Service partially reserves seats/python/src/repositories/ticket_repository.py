class TicketRepository:
    def __init__(self):
        self.reserved_tickets = set()

    def is_available(self, ticket_id):
        return ticket_id not in self.reserved_tickets

    def reserve(self, ticket_id):
        self.reserved_tickets.add(ticket_id)

    def release(self, ticket_id):
        self.reserved_tickets.discard(ticket_id)
