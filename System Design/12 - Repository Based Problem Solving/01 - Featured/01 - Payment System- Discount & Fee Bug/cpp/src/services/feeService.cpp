double round2(double n);

const double PROCESSING_FEE = 2.00;

double addProcessingFee(double amount) {
    return round2(amount + PROCESSING_FEE);
}
