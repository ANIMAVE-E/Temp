import java.util.*;

public class Main {
  static boolean runCase(List<CommentModel> comments, String commentId, String requestingUserId, String expected) {
    CommentRepository repo = new CommentRepository();
    for (CommentModel c : comments) repo.save(c);
    CommentService svc = new CommentService(repo);
    String result = svc.deleteComment(commentId, requestingUserId);
    return result.equals(expected);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new CommentModel("c1","u1","hi")), "c1", "u1", "DELETED");
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new CommentModel("c1","u1","hi")), "c1", "u2", "FORBIDDEN");
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(new ArrayList<>(), "c1", "u1", "NOT_FOUND");
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
