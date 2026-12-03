import java.util.*;

public class Main {
  static boolean runCase(List<String> insertOrder, int pageNumber, int pageSize, List<String> expectedIds) {
    ItemRepository repo = new ItemRepository();
    for (String id : insertOrder) repo.save(new ItemModel(id, "name-" + id));
    ItemService svc = new ItemService(repo);
    List<String> result = new ArrayList<>();
    for (ItemModel i : svc.getPage(pageNumber, pageSize)) result.add(i.id);
    return result.equals(expectedIds);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList("a","b","c","d"), 1, 2, Arrays.asList("a","b"));
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList("c","a","d","b"), 1, 2, Arrays.asList("a","b"));
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(Arrays.asList("z","x","a","y"), 2, 2, Arrays.asList("y","z"));
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
