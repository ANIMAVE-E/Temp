public class Main {
  static boolean caseP1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    String updateResult = svc.updatePrice("p1", 150);
    Integer price = svc.getPrice("p1");
    return "UPDATED".equals(updateResult) && price != null && price == 150;
  }

  static boolean caseF1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    svc.getPrice("p1");
    svc.updatePrice("p1", 150);
    Integer price = svc.getPrice("p1");
    return price != null && price == 150;
  }

  static boolean caseF2() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p2", 200);
    ProductService svc = new ProductService(repo);
    svc.getPrice("p2");
    svc.getPrice("p2");
    svc.updatePrice("p2", 999);
    Integer price = svc.getPrice("p2");
    return price != null && price == 999;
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
