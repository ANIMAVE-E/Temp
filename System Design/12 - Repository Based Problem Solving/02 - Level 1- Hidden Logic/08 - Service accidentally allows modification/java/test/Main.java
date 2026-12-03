import java.util.*;

public class Main {
  static boolean runCase(List<SettingModel> settings, String key, String newValue, String role, String expected) {
    SettingsRepository repo = new SettingsRepository();
    for (SettingModel s : settings) repo.save(s);
    SettingsService svc = new SettingsService(repo);
    String result = svc.updateSetting(key, newValue, role);
    return result.equals(expected);
  }

  public static void main(String[] args) {
    int passed = 0, total = 3;

    boolean p1 = runCase(Arrays.asList(new SettingModel("maxUsers","10")), "maxUsers", "20", "ADMIN", "UPDATED");
    System.out.println((p1 ? "PASS" : "FAIL") + " P1");
    if (p1) passed++;

    boolean f1 = runCase(Arrays.asList(new SettingModel("maxUsers","10")), "maxUsers", "999", "VIEWER", "FORBIDDEN");
    System.out.println((f1 ? "PASS" : "FAIL") + " F1");
    if (f1) passed++;

    boolean f2 = runCase(new ArrayList<>(), "maxUsers", "20", "ADMIN", "NOT_FOUND");
    System.out.println((f2 ? "PASS" : "FAIL") + " F2");
    if (f2) passed++;

    System.out.println("RESULT " + passed + "/" + total);
  }
}
