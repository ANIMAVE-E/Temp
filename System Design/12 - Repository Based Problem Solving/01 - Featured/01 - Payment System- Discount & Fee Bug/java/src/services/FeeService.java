class FeeService {
    static final double PROCESSING_FEE = 2.00;

    static double addProcessingFee(double amount) {
        return RoundUtil.round2(amount + PROCESSING_FEE);
    }
}
