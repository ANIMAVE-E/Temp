import java.util.*;

public class Main {
  static class Req {
    String id; int delayMs;
    Req(String id, int delayMs) { this.id = id; this.delayMs = delayMs; }
  }

  static boolean runCase(List<Req> requests, List<String> expectedIds) {
    ItemRepository repo = new ItemRepository();
    List<Req> byCompletion = new ArrayList<>(requests);
    byCompletion.sort(Comparator.comparingInt(r -> r.delayMs));
    for (Req r : byCompletion) repo.save(new ItemModel(r.id, "name-" + r.id));
    ItemService svc = new ItemService(repo);
    List<String> result = new ArrayList<>();
    for (ItemModel i : svc.listItemsSortedById()) result.add(i.id);
    return result.equals(expectedIds);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(
      Arrays.asList(new Req("a", 10), new Req("b", 20), new Req("c", 30)),
      Arrays.asList("a", "b", "c"));
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(
      Arrays.asList(new Req("c", 5), new Req("a", 15), new Req("b", 25)),
      Arrays.asList("a", "b", "c"));
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(
      Arrays.asList(new Req("z", 5), new Req("x", 10), new Req("y", 15), new Req("a", 20)),
      Arrays.asList("a", "x", "y", "z"));
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
