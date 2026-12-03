// Orchestrates seat reservation followed by payment.
// BUG: if payment fails after seats were successfully reserved, the
// seats are never released back. The checkout as a whole is reported
// as failed, but the seats stay stuck as reserved forever.
class CheckoutService {
  constructor(seatService, walletRepository) {
    this.seatService = seatService;
    this.walletRepository = walletRepository;
  }

  checkout(seatIds, cost) {
    const reserveResult = this.seatService.reserveSeats(seatIds);
    if (reserveResult !== 'RESERVED') return 'SEATS_UNAVAILABLE';

    const paymentOk = this.walletRepository.charge(cost);
    if (!paymentOk) return 'PAYMENT_FAILED';

    return 'SUCCESS';
  }
}
module.exports = { CheckoutService };
