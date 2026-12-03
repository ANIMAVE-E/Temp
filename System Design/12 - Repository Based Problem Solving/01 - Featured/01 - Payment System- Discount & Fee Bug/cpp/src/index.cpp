#include <iostream>
#include <string>
double processPayment(double amount, std::string region, double discountPercent);

int main() {
    double amount, discount;
    std::string region;
    std::cin >> amount >> region >> discount;
    printf("%.2f\n", processPayment(amount, region, discount));
    return 0;
}
