# Avoiding Performance Regressions

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-avoiding-performance-regressions

Every lesson in this module was about making agents better. Each change also risks making something else worse. A new prompt for one scheme can break replies in another language. Tuned weights can forget a date format. A provider can update a model under the same name. Such a drop is called a **performance regression**. Avoiding regressions means protecting what already works while you improve. A regression suite holds cases for every important skill and every bug ever fixed. A release gate blocks a version that loses ground in any group even if the overall score rises. New versions go to a small share of live traffic first and roll back on their own if errors climb. Model and prompt versions are pinned so nothing changes without a test.

![A candidate version runs the full regression suite. Any lost ground is blocked by a gate. Then a canary runs on a few percent of users. The version is rolled out or rolled back](../images/aad-avoiding-performance-regressions/overview.png)

*Improve without losing what works.*

This lesson joins the ideas from this module into a release process. It covers the regression suite and the gate and the canary and version pinning. A Python example then takes a scholarship helper through two release attempts and a canary that rolls back.

---

## 1. Understanding Regressions

These words describe protecting an agent while it changes.

- **Regression:** A drop in a skill that used to work.
- **Regression suite:** A fixed set of cases that every new version must pass.
- **Release gate:** Automatic rules that decide whether a version may ship.
- **Canary release:** Sending a small share of traffic to a new version first.
- **Rollback:** Switching traffic back to the last good version.
- **Version pinning:** Fixing the exact model and prompt in use.

> 💡 **Think of It Like This**
> 
> Think of the old temple restorers in Kalna. When they repair one wall they first photograph every carving nearby. After the work they compare each carving with its photograph.
> 
> A new repair method is tried first on one small panel. If cracks appear they stop and undo it before touching the rest.
> 
> **The photographs are the regression suite. Comparing them is the release gate. The small panel is the canary and undoing the work is the rollback.**

---

## 2. A Real Story: The New Scholarship

Kalna is a town in Purba Bardhaman district of West Bengal on the Bhagirathi river. It is known for its many terracotta temples.

### 2.1 The Setup

A school education office in Kalna ran a helper that answered students about scholarships in Bengali and English. Officer Tapas Ghosh wanted it ready for a new state scholarship before the session started. Developer Mitali Pal tuned the model on the new scheme and updated the prompt.

### 2.2 What Went Wrong

The new version answered questions about the new scholarship far better. Its overall score stayed about the same so it shipped. Bengali replies had become worse and dates were now printed in a format students misread. Two bugs fixed last year came back.

Some students missed deadlines for the old scholarships they were already getting.

![The update added the new scholarship. Bengali replies and dates quietly broke. The overall score looked the same. Students missed old deadlines](../images/aad-avoiding-performance-regressions/broke.png)

*One gain hid several losses.*

### 2.3 A Safe Release Process

Mitali built a process every version had to pass.

> 💡 **Step by Step**
> 
> - She built a suite of 100 cases across five skill groups.
> - Every bug fixed in the past became a case in the suite.
> - A gate blocked any version where an old bug returned or a group fell by more than five points.
> - A cost check blocked versions that were much dearer per run.
> - Passing versions went live for five percent of students and doubled each hour.
> - An error rate above six percent sent traffic back to the old version.

---

## 3. Layers of Protection

Each layer catches what the one before missed.

![A protected agent rests on a regression suite with past bugs and a release gate per group and a canary with auto rollback and pinned versions of the model and prompt](../images/aad-avoiding-performance-regressions/layers.png)

*Four layers working together.*

| Layer | What It Catches |
|---|---|
| Regression suite | Skills and old bugs that break |
| Gate per group | Losses hidden in the overall score |
| Cost and speed budget | Versions that are slower or dearer |
| Canary | Faults that only show on live traffic |
| Pinned versions | Silent changes from providers |

> **Golden Rule**
> 
> Add every fixed bug to the regression suite. A bug that comes back a second time costs far more trust than the first time.

---

## 4. Writing a Good Gate

Gates must be strict but fair.

- **Per group limits:** No skill group may drop by more than a set amount.
- **Zero tolerance for old bugs:** Past bug cases must always pass.
- **Allow for noise:** Small swings from model randomness should not block.
- **Budgets:** Cost and latency must stay within limits.
- **Clear reasons:** A blocked release should say exactly why.

Allowing for noise needs real numbers and not a guess. Run the current live version against the suite two or three times and note how far each group swings between runs of the same version. Set each group limit above that swing. In the example below each group has 20 cases so one case is worth 5 points. A limit of 5 points lets one case flip by chance and blocks two. For a case that passes only sometimes run it three to five times and gate on its pass rate. Past bug cases should be written so they pass every time on a good version. Then a single failure is a clear signal.

The gate works best when it runs on its own. Put the suite in the same CI pipeline as your code tests. Trigger it on every change to the prompt or the tools or the model name and not only on code changes. Store each run's scores with the version tags so the next comparison has a baseline ready.

---

## 5. After Release

Protection continues once a version is live.

- **Watch live metrics:** Success and errors and feedback by group.
- **Keep the old version warm:** Rollback must take minutes.
- **Pin and plan upgrades:** Test a new base model before switching.
- **Feed back failures:** Turn live problems into new suite cases.
- **Review regularly:** Retire stale cases and add new skills.

---

## 6. A Regression Gate in Python

This example builds a suite of 100 cases in five groups with three past bug cases in each. The live version v4 is the baseline. A first try at v5 is much better on the new scheme. It breaks Bengali replies and dates and brings back old bugs even though its overall score matches v4. A fixed v5 passes the gate. Its canary then hits a fault that only shows on live traffic and rolls back. After that fault is fixed the canary reaches full rollout.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. String seeds keep the results fixed.

```python
import random

CATEGORIES = ["new scheme", "old scheme", "bengali reply", "date format", "tool call"]


def make_suite(rng):
    suite = []
    for cat in CATEGORIES:
        for i in range(20):
            suite.append({"id": f"{cat[:3]}-{i:02d}", "cat": cat, "past_bug": i < 3})
    return suite


PASS_RATE = {
    "v4 live": {"new scheme": 0.55, "old scheme": 0.95, "bengali reply": 0.95, "date format": 1.0, "tool call": 0.95},
    "v5 first try": {"new scheme": 0.95, "old scheme": 0.90, "bengali reply": 0.70, "date format": 0.80, "tool call": 0.95},
    "v5 fixed": {"new scheme": 0.95, "old scheme": 0.95, "bengali reply": 0.95, "date format": 1.0, "tool call": 0.95},
}
BUGS_HELD = {"v4 live", "v5 fixed"}
COST = {"v4 live": 0.42, "v5 first try": 0.44, "v5 fixed": 0.47}


def run_suite(version, suite):
    results = {}
    for case in suite:
        rng = random.Random(f"{version}-{case['id']}")
        if case["past_bug"] and version in BUGS_HELD:
            results[case["id"]] = True
        else:
            results[case["id"]] = rng.random() < PASS_RATE[version][case["cat"]]
    return results


def gate(base, cand, suite, base_cost, cand_cost):
    reasons = []
    newly_failed = [c for c in suite if base[c["id"]] and not cand[c["id"]]]
    bug_fails = [c["id"] for c in newly_failed if c["past_bug"]]
    if bug_fails:
        reasons.append(f"old bugs came back {bug_fails}")
    for cat in CATEGORIES:
        ids = [c["id"] for c in suite if c["cat"] == cat]
        b = sum(base[i] for i in ids) / len(ids)
        n = sum(cand[i] for i in ids) / len(ids)
        if n < b - 0.05:
            reasons.append(f"{cat} fell {b:.0%} to {n:.0%}")
    if cand_cost > base_cost * 1.15:
        reasons.append("cost per run up more than 15 percent")
    return newly_failed, reasons


def canary(rng, bad_hour=None):
    for hour in range(1, 7):
        share = min(100, 5 * 2 ** (hour - 1))
        error = 0.03 + (0.09 if bad_hour and hour >= bad_hour else 0.0) + rng.uniform(-0.01, 0.01)
        print(f"    hour {hour}  traffic {share:>3}%  error rate {error:.1%}")
        if error > 0.06:
            print("    error rate over 6 percent so traffic goes back to v4")
            return False
    return True


def main():
    suite = make_suite(random.Random(1))
    base = run_suite("v4 live", suite)
    for version in ("v5 first try", "v5 fixed"):
        cand = run_suite(version, suite)
        newly, reasons = gate(base, cand, suite, COST["v4 live"], COST[version])
        score_b = sum(base.values()) / len(suite)
        score_c = sum(cand.values()) / len(suite)
        print(f"{version}: suite {score_c:.0%} against live {score_b:.0%}  newly failing cases {len(newly)}")
        for r in reasons:
            print(f"  block: {r}")
        print(f"  gate: {'BLOCKED' if reasons else 'PASSED'}")
        print()
    print("Canary for v5 fixed")
    rng = random.Random(7)
    ok = canary(rng, bad_hour=4)
    print(f"  result: {'full rollout' if ok else 'rolled back'}")
    print()
    print("Canary again after fixing the live only fault")
    ok = canary(rng)
    print(f"  result: {'full rollout' if ok else 'rolled back'}")


main()
```

### 6.2 What You Will See

Save the file as regression_gate.py and run `python regression_gate.py`.

```text
v5 first try: suite 91% against live 91%  newly failing cases 9
  block: old bugs came back ['ben-01', 'dat-01', 'dat-02']
  block: bengali reply fell 95% to 75%
  block: date format fell 100% to 90%
  gate: BLOCKED

v5 fixed: suite 95% against live 91%  newly failing cases 5
  gate: PASSED

Canary for v5 fixed
    hour 1  traffic   5%  error rate 2.6%
    hour 2  traffic  10%  error rate 2.3%
    hour 3  traffic  20%  error rate 3.3%
    hour 4  traffic  40%  error rate 11.1%
    error rate over 6 percent so traffic goes back to v4
  result: rolled back

Canary again after fixing the live only fault
    hour 1  traffic   5%  error rate 3.1%
    hour 2  traffic  10%  error rate 2.7%
    hour 3  traffic  20%  error rate 2.1%
    hour 4  traffic  40%  error rate 3.0%
    hour 5  traffic  80%  error rate 2.1%
    hour 6  traffic 100%  error rate 2.9%
  result: full rollout
```

### 6.3 How the Code Works

1. **make_suite.** Builds cases in five groups and marks past bugs.
2. **run_suite.** Scores a version on every case with fixed seeds.
3. **gate.** Blocks returned bugs and group drops over five points and big cost rises.
4. **canary.** Doubles traffic each hour and rolls back when errors pass six percent.
5. **main.** Gates both v5 attempts and runs two canaries.

Look at the first attempt at v5. Its overall score matched v4 at 91 percent yet the gate blocked it. Three old bugs returned and Bengali replies fell from 95 to 75 percent. The fixed v5 scored 95 percent and passed. Its first canary reached 40 percent of traffic before errors jumped to 11 percent and it rolled back. The second canary stayed near 3 percent errors and reached full rollout.

### 6.4 Try These Changes Yourself

1. Raise the group drop limit to 25 points and see which version passes.
2. Make the canary start at 1 percent and count the hours to full rollout.
3. Make v5 fixed 20 percent dearer per run and check the gate.

---

## 7. Common Mistakes

These mistakes let regressions reach users.

### 7.1 Mistakes Teams Make

- Judging releases by one overall score.
- Not adding fixed bugs to the suite.
- Sending a new version to all users at once.
- No quick way to roll back.
- Letting the model provider change versions silently.
- Never adding live failures to the suite.

> **Golden Rule**
> 
> Release to a small share of users first. Some faults appear only with real traffic and a canary limits the harm they cause.

---

## 8. Interview Questions

These questions check whether you can avoid regressions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a regression? | A drop in a skill that used to work. |
| What belongs in a regression suite? | Key skills and every bug fixed in the past. |
| Why gate per group? | Overall scores hide losses in one group. |
| What is a canary release? | A new version tried on a few users first. |
| When should a canary roll back? | When live errors pass a set limit. |
| Why pin model versions? | So providers cannot change behaviour silently. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Keep a regression suite with every fixed bug.
- Gate releases per group and on cost.
- Ship through a canary with automatic rollback.
- Pin model and prompt versions.
- Turn live failures into new suite cases.

### 9.2 Agent Learning and Adaptation on One Page

| Lesson | Key Idea |
|---|---|
| Static vs Adaptive Agents | Learn from outcomes with limits and exploration |
| Learning from User Feedback | Group feedback and review corrections |
| Preference Learning | Learn taste from which answer people pick |
| Feedback Collection | One tap at the end with run and version tags |
| Memory-Based Adaptation | Remember facts and lessons with expiry |
| Prompt Optimization | Score prompt variants and confirm on held out cases |
| Agent Behavior Evaluation | Check how the agent acted from traces |
| Fine-Tuning Fundamentals | Train weights with care for overfitting and forgetting |
| Supervised Fine-Tuning | Clean chat records of inputs and answers |
| Preference Optimization Concepts | RLHF or DPO with beta as the anchor |
| When to Use Fine-Tuning | Stable high volume tasks that repay training |
| When Not to Use Fine-Tuning | Changing facts go to retrieval instead |
| Evaluating Agent Improvements | Paired cases and ranges and group breakdowns |
| Avoiding Performance Regressions | Suites and gates and canaries and pinning |

### 9.3 What Comes Next

This is the end of the **AI Agent Development** course. You have gone from a first agent loop through tools and memory and multi agent systems to security and evaluation and production and learning. The best next step is to build one complete agent project of your own. Pick a real problem near you and give it tools and memory and guardrails. Add tracing and tests and a safe release process and keep improving it with feedback.

