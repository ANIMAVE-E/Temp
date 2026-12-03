public class Main {
  static boolean caseP1() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    WorkerService.ClaimToken token = svc.startClaim("job1");
    boolean claimed = svc.commitClaim(token);
    return claimed;
  }

  static boolean caseF1() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    WorkerService.ClaimToken tokenA = svc.startClaim("job1");
    WorkerService.ClaimToken tokenB = svc.startClaim("job1");
    boolean claimedA = svc.commitClaim(tokenA);
    boolean claimedB = svc.commitClaim(tokenB);
    int claimCount = (claimedA ? 1 : 0) + (claimedB ? 1 : 0);
    return claimCount == 1;
  }

  static boolean caseF2() {
    JobRepository repo = new JobRepository();
    WorkerService svc = new WorkerService(repo);
    WorkerService.ClaimToken tokenA = svc.startClaim("job2");
    WorkerService.ClaimToken tokenB = svc.startClaim("job2");
    WorkerService.ClaimToken tokenC = svc.startClaim("job2");
    boolean claimedA = svc.commitClaim(tokenA);
    boolean claimedB = svc.commitClaim(tokenB);
    boolean claimedC = svc.commitClaim(tokenC);
    int claimCount = (claimedA ? 1 : 0) + (claimedB ? 1 : 0) + (claimedC ? 1 : 0);
    return claimCount == 1;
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
