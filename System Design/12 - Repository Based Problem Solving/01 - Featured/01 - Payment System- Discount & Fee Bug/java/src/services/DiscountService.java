class DiscountService {
    static double applyDiscount(double amount, double discountPercent) {
        return RoundUtil.round2(amount * (1 - discountPercent / 100));
    }
}
