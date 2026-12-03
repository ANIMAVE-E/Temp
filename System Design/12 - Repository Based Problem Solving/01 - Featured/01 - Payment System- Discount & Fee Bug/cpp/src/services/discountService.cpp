double round2(double n);

double applyDiscount(double amount, double discountPercent) {
    return round2(amount * (1 - discountPercent / 100));
}
