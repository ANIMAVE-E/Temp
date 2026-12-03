class CheckoutService:
    def __init__(self, seat_service, wallet_repository):
        self.seat_service = seat_service
        self.wallet_repository = wallet_repository

    def checkout(self, seat_ids, cost):
        reserve_result = self.seat_service.reserve_seats(seat_ids)
        if reserve_result != 'RESERVED':
            return 'SEATS_UNAVAILABLE'

        payment_ok = self.wallet_repository.charge(cost)
        if not payment_ok:
            return 'PAYMENT_FAILED'

        return 'SUCCESS'
