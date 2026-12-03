public class Main {
  static boolean caseP1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    ProductService.ReadToken token = svc.startRead("p1");
    Integer value = svc.commitRead(token);
    return value == 100 && svc.getPrice("p1") == 100;
  }

  static boolean caseF1() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p1", 100);
    ProductService svc = new ProductService(repo);
    ProductService.ReadToken token = svc.startRead("p1");
    svc.updatePrice("p1", 150);
    svc.commitRead(token);
    Integer finalPrice = svc.getPrice("p1");
    return finalPrice == 150;
  }

  static boolean caseF2() {
    ProductRepository repo = new ProductRepository();
    repo.writeToDatabase("p2", 200);
    ProductService svc = new ProductService(repo);
    ProductService.ReadToken token = svc.startRead("p2");
    svc.updatePrice("p2", 999);
    svc.commitRead(token);
    Integer finalPrice = svc.getPrice("p2");
    return finalPrice == 999;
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
