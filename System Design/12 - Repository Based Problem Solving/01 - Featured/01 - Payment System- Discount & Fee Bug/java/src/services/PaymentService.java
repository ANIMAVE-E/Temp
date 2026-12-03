class PaymentService {
    static double processPayment(double amount, String region, double discountPercent) {
        double amountWithFee = FeeService.addProcessingFee(amount);
        double tax = TaxService.calculateTax(amountWithFee, region);
        double totalWithTax = RoundUtil.round2(amountWithFee + tax);
        double finalAmount = DiscountService.applyDiscount(totalWithTax, discountPercent);
        return finalAmount;
    }
}
