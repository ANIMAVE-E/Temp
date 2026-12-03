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
    repo.createJob("job2", "PENDING");
    JobService svc = new JobService(repo);
    svc.processJob("job1", 10);
    svc.processJob("job2", 15);
    return repo.getTotalCredited() == 25;
  }

  static boolean caseF2() {
    JobRepository repo = new JobRepository();
    repo.createJob("job1", "PENDING");
    repo.createJob("job2", "PENDING");
    repo.createJob("job3", "PENDING");
    JobService svc = new JobService(repo);
    svc.processJob("job1", 5);
    svc.processJob("job2", 10);
    svc.processJob("job3", 15);
    return repo.getTotalCredited() == 30;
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
