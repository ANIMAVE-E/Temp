import java.util.*;

public class Main {
  static boolean runCase(List<String> insertOrder, String expectedId) {
    ItemRepository repo = new ItemRepository();
    for (String id : insertOrder) repo.save(new ItemModel(id, "name-" + id));
    ItemService svc = new ItemService(repo);
    ItemModel result = svc.getItemWithLowestId();
    return result != null && result.id.equals(expectedId);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList("a","b","c"), "a");
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList("c","a","b"), "a");
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList("z","x","y","a"), "a");
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
