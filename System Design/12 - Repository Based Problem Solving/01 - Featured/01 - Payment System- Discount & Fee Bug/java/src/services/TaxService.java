import java.util.HashMap;
import java.util.Map;

class TaxService {
    static Map<String, Double> RATES = new HashMap<>() {{
        put("US", 0.08); put("EU", 0.20); put("IN", 0.18); put("UK", 0.20);
        put("CA", 0.13); put("AU", 0.10); put("NONE", 0.0);
    }};

    static double calculateTax(double amount, String region) {
        double rate = RATES.getOrDefault(region, 0.0);
        return RoundUtil.round2(amount * rate);
    }
}
