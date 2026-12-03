import java.util.*;

public class Main {
  static boolean runCase(List<DocumentModel> docs, String docId, String requestingUserId, String newContent, String expected) {
    DocumentRepository repo = new DocumentRepository();
    for (DocumentModel d : docs) repo.save(d);
    DocumentService svc = new DocumentService(repo);
    String result = svc.updateDocument(docId, requestingUserId, newContent);
    return result.equals(expected);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new DocumentModel("d1","u1","old")), "d1", "u1", "new", "UPDATED");
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new DocumentModel("d1","u1","old")), "d1", "u2", "hacked", "FORBIDDEN");
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(new ArrayList<>(), "d1", "u1", "new", "NOT_FOUND");
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
