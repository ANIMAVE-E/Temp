#include <string>
double addProcessingFee(double amount);
double calculateTax(double amount, std::string region);
double applyDiscount(double amount, double discountPercent);
double round2(double n);

double processPayment(double amount, std::string region, double discountPercent) {
    double amountWithFee = addProcessingFee(amount);
    double tax = calculateTax(amountWithFee, region);
    double totalWithTax = round2(amountWithFee + tax);
    double finalAmount = applyDiscount(totalWithTax, discountPercent);
    return finalAmount;
}
