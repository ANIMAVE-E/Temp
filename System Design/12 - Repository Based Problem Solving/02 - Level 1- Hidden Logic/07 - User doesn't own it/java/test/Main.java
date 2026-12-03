import java.util.*;

public class Main {
  static boolean runCase(List<ProjectModel> projects, List<TaskModel> tasks, String taskId, String requestingUserId, String expected) {
    ProjectRepository projectRepo = new ProjectRepository();
    for (ProjectModel p : projects) projectRepo.save(p);
    TaskRepository taskRepo = new TaskRepository();
    for (TaskModel t : tasks) taskRepo.save(t);
    TaskService svc = new TaskService(taskRepo, projectRepo);
    String result = svc.deleteTask(taskId, requestingUserId);
    return result.equals(expected);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(
      Arrays.asList(new ProjectModel("proj1","u1")),
      Arrays.asList(new TaskModel("t1","proj1","u2","x")),
      "t1", "u1", "DELETED");
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(
      Arrays.asList(new ProjectModel("proj1","u1")),
      Arrays.asList(new TaskModel("t1","proj1","u2","x")),
      "t1", "u2", "FORBIDDEN");
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(
      Arrays.asList(new ProjectModel("proj1","u1")),
      new ArrayList<>(),
      "t1", "u1", "NOT_FOUND");
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
