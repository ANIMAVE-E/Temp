public class Main {
    public static void main(String[] args) {
        Object[][] cases = {
          {"P1", 50.0, "NONE", 0.0, "52.00"},
          {"P2", 150.0, "NONE", 0.0, "152.00"},
          {"F1", 50.0, "US", 10.0, "50.60"},
          {"F2", 50.0, "EU", 10.0, "56.00"},
          {"F6", 100.0, "US", 10.0, "99.20"},
          {"F10", 100.0, "CA", 10.0, "103.70"},
          {"F13", 150.0, "IN", 10.0, "161.30"},
          {"F17", 200.0, "EU", 10.0, "218.00"},
          {"F21", 250.0, "US", 10.0, "245.00"},
          {"F25", 250.0, "CA", 10.0, "256.25"},
          {"F28", 300.0, "IN", 10.0, "320.60"},
          {"F30", 300.0, "CA", 10.0, "307.10"},
        };
        int passed = 0;
        for (Object[] c : cases) {
            String id = (String) c[0];
            double amount = (double) c[1];
            String region = (String) c[2];
            double discount = (double) c[3];
            String expected = (String) c[4];
            String actual = String.format("%.2f", PaymentService.processPayment(amount, region, discount));
            boolean ok = actual.equals(expected);
            if (ok) passed++;
            System.out.println((ok ? "PASS" : "FAIL") + " " + id);
        }
        System.out.println("RESULT " + passed + "/" + cases.length);
    }
}
