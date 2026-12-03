class ReservationService:
    def __init__(self, ticket_repository):
        self.ticket_repository = ticket_repository

    def reserve_tickets(self, ticket_ids):
        reserved_so_far = []
        for ticket_id in ticket_ids:
            if not self.ticket_repository.is_available(ticket_id):
                for i in range(1, len(reserved_so_far)):
                    self.ticket_repository.release(reserved_so_far[i])
                return 'FAILED'
            self.ticket_repository.reserve(ticket_id)
            reserved_so_far.append(ticket_id)
        return 'RESERVED'
