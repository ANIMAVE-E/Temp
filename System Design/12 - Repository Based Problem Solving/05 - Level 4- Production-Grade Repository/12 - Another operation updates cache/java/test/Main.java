public class Main {
  static boolean caseP1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    int discounted = svc.applyDiscount("p1", 10);
    int price = svc.getPrice("p1");
    return discounted == 90 && price == 90;
  }

  static boolean caseF1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    svc.applyDiscount("p1", 10);
    Integer dbPrice = repo.readFromDatabase("p1");
    return dbPrice != null && dbPrice == 90;
  }

  static boolean caseF2() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p2", 200);
    ProductService svc = new ProductService(repo);
    svc.applyDiscount("p2", 50);
    repo.evictFromCache("p2");
    int price = svc.getPrice("p2");
    return price == 100;
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = caseP1();
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = caseF1();
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = caseF2();
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
