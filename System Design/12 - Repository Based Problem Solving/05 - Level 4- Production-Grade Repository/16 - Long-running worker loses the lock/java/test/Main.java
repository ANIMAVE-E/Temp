public class Main {
  static boolean caseP1() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    svc.claimJob("job1", 0, 5);
    boolean extended = svc.extendLock("job1", 3, 10);
    return extended;
  }

  static boolean caseF1() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    svc.claimJob("job1", 0, 5);
    svc.extendLock("job1", 3, 10);
    boolean claimed = svc.claimJob("job1", 6, 5);
    return !claimed;
  }

  static boolean caseF2() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    svc.claimJob("job2", 0, 3);
    svc.extendLock("job2", 2, 20);
    boolean claimed = svc.claimJob("job2", 10, 3);
    return !claimed;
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
