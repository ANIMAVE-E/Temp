import java.util.*;

class CheckoutService {
  SeatService seatService;
  WalletRepository walletRepository;
  CheckoutService(SeatService seatService, WalletRepository walletRepository) {
    this.seatService = seatService;
    this.walletRepository = walletRepository;
  }

  String checkout(List<String> seatIds, int cost) {
    String reserveResult = seatService.reserveSeats(seatIds);
    if (!reserveResult.equals("RESERVED")) return "SEATS_UNAVAILABLE";

    boolean paymentOk = walletRepository.charge(cost);
    if (!paymentOk) return "PAYMENT_FAILED";

    return "SUCCESS";
  }
}
