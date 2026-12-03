public class Main {
  static boolean caseP1() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    boolean claimedA = svc.claimJob("job1", "workerA", 0, 100);
    boolean released = svc.releaseLock("job1", "workerA");
    boolean claimedB = svc.claimJob("job1", "workerB", 1, 100);
    return claimedA && released && claimedB;
  }

  static boolean caseF1() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    svc.claimJob("job1", "workerA", 0, 100);
    svc.claimJob("job1", "workerB", 1, 100);
    svc.releaseLock("job1", "workerB");
    boolean claimedC = svc.claimJob("job1", "workerC", 2, 100);
    return !claimedC;
  }

  static boolean caseF2() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    svc.claimJob("job2", "workerX", 0, 50);
    svc.claimJob("job2", "workerY", 1, 50);
    svc.releaseLock("job2", "workerY");
    boolean claimedZ = svc.claimJob("job2", "workerZ", 2, 50);
    return !claimedZ;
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
