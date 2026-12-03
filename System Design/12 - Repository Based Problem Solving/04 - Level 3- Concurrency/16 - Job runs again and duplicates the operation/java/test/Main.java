public class Main {
  static boolean caseP1() {
    JobRepository repo = new JobRepository();
    repo.createJob("job1", "PENDING");
    JobService svc = new JobService(repo);
    String result = svc.processJob("job1", 10);
    return result.equals("PROCESSED") && repo.getTotalCredited() == 10;
  }

  static boolean caseF1() {
    JobRepository repo = new JobRepository();
    repo.createJob("job1", "PENDING");
    JobService svc = new JobService(repo);
    svc.processJob("job1", 10);
    repo.setStatus("job1", "PENDING");
    String retry1 = svc.processJob("job1", 10);
    repo.setStatus("job1", "PENDING");
    String retry2 = svc.processJob("job1", 10);
    return retry1.equals("ALREADY_PROCESSED") && retry2.equals("ALREADY_PROCESSED") && repo.getTotalCredited() == 10;
  }

  static boolean caseF2() {
    JobRepository repo = new JobRepository();
    repo.createJob("job2", "PENDING");
    JobService svc = new JobService(repo);
    svc.processJob("job2", 40);
    repo.setStatus("job2", "PENDING");
    String retry1 = svc.processJob("job2", 40);
    repo.setStatus("job2", "PENDING");
    String retry2 = svc.processJob("job2", 40);
    return retry1.equals("ALREADY_PROCESSED") && retry2.equals("ALREADY_PROCESSED") && repo.getTotalCredited() == 40;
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
