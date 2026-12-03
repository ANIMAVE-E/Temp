public class Main {
  static boolean caseP1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    String deleteResult = svc.deleteProduct("p1");
    Integer price = svc.getPrice("p1");
    return "DELETED".equals(deleteResult) && price == null;
  }

  static boolean caseF1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    svc.getPrice("p1");
    svc.deleteProduct("p1");
    Integer price = svc.getPrice("p1");
    return price == null;
  }

  static boolean caseF2() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p2", 200);
    ProductService svc = new ProductService(repo);
    svc.getPrice("p2");
    svc.getPrice("p2");
    svc.deleteProduct("p2");
    Integer price = svc.getPrice("p2");
    return price == null;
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
