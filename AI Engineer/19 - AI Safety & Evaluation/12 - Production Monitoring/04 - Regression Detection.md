# Regression Detection

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/regression-detection

Drift Detection covered in the previous lesson watched for gradual changes in the data and traffic a model receives. This lesson covers Regression Detection which flags when quality drops measurably below a trusted baseline usually right after something changed such as a new model version prompt or retrieval setting.

![Production quality slipping measurably below a known established baseline regression detection specifically catching this kind of quality drop an automatic alert the moment quality falls below what was once normal](../images/regression-detection/1785974457633-507117832.png)

*This is exactly what regression detection catches: production quality slipping measurably below a known established baseline.*

---

## 1. Introduction

### 1.1 What is it?

Regression Detection flags the moment quality drops measurably below a known baseline. It works at two points: before release by comparing a new version with the current one on the same golden test set and after release by watching live quality scores for a sustained drop.

### 1.2 Why does it exist?

Drift Detection covered in the previous lesson looks at changes in the world such as new topics or a different mix of users. Regression Detection looks at changes you made yourself or that your provider made. Every prompt edit model upgrade library update or index rebuild can quietly break cases that used to work. Regression Detection exists to catch those breaks and tie them to the change that caused them.

### 1.3 Why should you learn it?

LLM systems change often and a fix for one case frequently breaks another. A precise automatic signal when quality falls behind the baseline lets teams roll back within hours instead of hearing about it from angry users days later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A factory quality control system that compares each day's output against a known trusted standard immediately flags the day production quality actually drops rather than waiting for a vague sense that something feels off. Regression detection gives a model that same precise immediate comparison.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team updated its system prompt to make answers shorter. The overall pass rate on their dashboard moved only slightly so nobody noticed. Two weeks later support tickets showed that GST invoice questions now got incomplete answers. A per case regression check on their golden set would have shown exactly which cases flipped from pass to fail before the change shipped.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Evaluation Monitoring covered earlier in this module tracks quality broadly and Drift Detection watches the inputs. Regression Detection is needed as the specific trigger that compares quality before and after a change and turns broad monitoring into an actionable decision: ship or roll back.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Baseline | A known trusted quality level from the current production version or a recent stable period |
| Regression | A measurable meaningful drop in quality compared to that baseline |
| Golden set | A fixed set of test inputs with expected behaviour used to compare versions case by case |
| Paired comparison | Running old and new versions on the same inputs so differences come from the change and not from different data |
| Sustained drop | A regression confirmed across multiple checks not a single fluctuation |
| Change event | A deployment prompt edit model upgrade or config change logged with a timestamp |

### 3.2 Fundamental principles

Drift Detection watches how inputs change over time. Regression Detection compares quality before and after a change. Two rules make it reliable. First compare like with like: same inputs before release and the same traffic segments after release. Second require evidence that the drop is real such as several bad windows in a row or a statistical test rather than one noisy reading.

![Evaluation Monitoring covered in the previous lesson being the broad ongoing quality-checking process compared with Regression Detection being a specific check comparing current quality against a known baseline](../images/regression-detection/1785974459545-121154187.png)

*This comparison shows exactly how regression detection is the specific actionable trigger within the broader evaluation monitoring process.*

### 3.3 Important components

- The baseline a known trusted quality level.
- A golden set and per case results for paired comparison before release.
- A live detector such as a sustained window rule or CUSUM for after release.
- A change log so a confirmed regression can be linked to its likely cause.
- A response plan such as blocking the release or rolling back.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A known quality baseline gets established from past trusted performance.
> - Current production quality gets continuously compared against that baseline.
> - The comparison checks for whether quality has dropped meaningfully below the established baseline.
> - No drop means consistent quality a meaningful drop triggers an automatic flag for urgent investigation.

### 4.2 Internal processing

Before release the new version runs on the golden set and each case result is compared with the current version. Cases that flip from pass to fail are listed for review. After release live quality scores per hour or day feed a detector. When the drop is sustained the detector fires and the alert includes the most recent change events so the on call engineer knows what to roll back.

![A known quality baseline gets established from past trusted performance current production quality getting continuously compared against that baseline checking if quality has dropped meaningfully below the established baseline quality remaining consistent with historical trusted performance if no a regression getting flagged automatically for urgent investigation if yes](../images/regression-detection/1785974461201-141865817.png)

*This flow is exactly the practical process behind automatically catching a real measurable regression.*

### 4.3 Data flow

Regression Detection matters as a specific actionable alert because it gives a precise automatic signal the moment quality falls behind. It turns Evaluation Monitoring into a ship or roll back decision and it connects directly to Rollbacks covered earlier in Deployment & LLMOps.

![Why regression detection matters as a specific actionable alert including giving a precise automatic signal the moment quality actually falls behind turning Evaluation Monitoring covered in the previous lesson into a specific actionable trigger and connecting directly to Rollbacks covered earlier in Deployment and LLMOps](../images/regression-detection/1785974463082-11940506.png)

*Recognizing these benefits together is exactly why regression detection turns broad monitoring into a precise actionable alert.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trusted baseline is recorded and maintained and live evaluation scores from evaluation monitoring are compared against it. A meaningful sustained drop is flagged as a confirmed regression. The flag is matched with recent change events and triggers investigation and possible rollback.

![A trusted historical baseline getting recorded and maintained continuously live evaluation monitoring results covered in the previous lesson getting compared against that baseline a meaningful sustained drop getting flagged as a confirmed regression the flagged regression triggering urgent investigation and possible rollback](../images/regression-detection/1785974464800-292599848.png)

*This end-to-end view is exactly how regression detection turns ongoing monitoring into a precise actionable trigger for response.*

### 5.2 Component interaction

- The next lesson covers Performance Monitoring tracking speed and resource usage rather than quality.
- It turns Evaluation Monitoring covered in the previous lesson into a specific actionable trigger.
- It connects directly to Rollbacks covered earlier in Deployment & LLMOps as the recovery action once a regression is confirmed.

### 5.3 Scalability considerations

Regression detection scales well since it builds directly on the sampled continuous quality data already collected by evaluation monitoring.

### 5.4 Where it fits in production

Regression detection runs as an automated alert layer on top of evaluation monitoring triggering immediate team response when a real drop is confirmed.

---

## 6. Examples

### 6.1 Beginner example

Before shipping a new prompt run both versions on the same golden set and list exactly which cases broke. Looking only at the overall pass rate hides the fact that one case got fixed while two others broke.

```python
golden_results = {
    "refund_policy":   {"v1": True,  "v2": True},
    "order_tracking":  {"v1": True,  "v2": True},
    "hindi_greeting":  {"v1": True,  "v2": False},
    "cancel_order":    {"v1": False, "v2": True},
    "gst_invoice":     {"v1": True,  "v2": False},
}

def compare_versions(results, old="v1", new="v2"):
    old_rate = sum(r[old] for r in results.values()) / len(results)
    new_rate = sum(r[new] for r in results.values()) / len(results)
    broken = [name for name, r in results.items() if r[old] and not r[new]]
    fixed = [name for name, r in results.items() if not r[old] and r[new]]
    return old_rate, new_rate, broken, fixed

if __name__ == "__main__":
    old_rate, new_rate, broken, fixed = compare_versions(golden_results)
    print(f"v1 pass rate: {old_rate:.0%}  v2 pass rate: {new_rate:.0%}")
    print("Newly broken:", broken)
    print("Newly fixed:", fixed)

# Output:
# v1 pass rate: 80%  v2 pass rate: 60%
# Newly broken: ['hindi_greeting', 'gst_invoice']
# Newly fixed: ['cancel_order']
```

### 6.2 Intermediate example

After release a single bad hour is usually noise. A simple rule waits for several bad windows in a row before confirming a regression. In the example the dip at hour 1 is ignored and the alert fires only after three consecutive hours below the tolerance.

```python
def sustained_regression(scores, baseline, tolerance=0.05, windows=3):
    below = 0
    for i, score in enumerate(scores):
        below = below + 1 if score < baseline - tolerance else 0
        if below >= windows:
            return i
    return None

if __name__ == "__main__":
    hourly_pass_rate = [0.91, 0.84, 0.90, 0.92, 0.83, 0.82, 0.81, 0.80]
    hit = sustained_regression(hourly_pass_rate, baseline=0.90)
    print("Regression confirmed at hour:", hit)

# Output (hours are counted from 0):
# Regression confirmed at hour: 6
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In April 2025 OpenAI shipped a GPT-4o update that made the model overly agreeable. Users noticed within days and OpenAI rolled the update back. Its public postmortem said the offline evaluations and A/B tests had looked fine and that it would treat behaviour issues like this as launch blocking in future. The lesson is that the regression suite must include the behaviours you care about not just accuracy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of a live regression detector. It uses CUSUM which adds up small drops below the baseline day after day so a steady decline is caught even when no single day looks alarming. When it fires it reports the most recent change event.

```python
import numpy as np

def cusum_drop(scores, baseline, slack=0.02, threshold=0.15):
    total = 0.0
    for day, score in enumerate(scores):
        total = max(0.0, total + (baseline - score - slack))
        if total > threshold:
            return day, round(total, 3)
    return None, round(total, 3)

def last_change_before(day, deployments):
    earlier = [d for d in deployments if d["day"] <= day]
    return earlier[-1] if earlier else None

if __name__ == "__main__":
    rng = np.random.default_rng(0)
    baseline = 0.90
    before = baseline + rng.normal(0, 0.02, size=10)
    after = 0.84 + rng.normal(0, 0.02, size=10)
    daily_scores = np.round(np.concatenate([before, after]), 3)
    deployments = [{"day": 4, "change": "retriever top_k 5 -> 8"},
                   {"day": 10, "change": "prompt v13 -> v14"}]

    day, total = cusum_drop(daily_scores, baseline)
    print("Daily scores:", daily_scores.tolist())
    print(f"Regression flagged on day {day} (CUSUM {total})")
    print("Most recent change before that:", last_change_before(day, deployments))

# Output:
# Daily scores: [0.903, 0.897, 0.913, 0.902, 0.889, 0.907, 0.926, 0.919, 0.886, 0.875, 0.828, 0.841, 0.793, 0.836, 0.815, 0.825, 0.829, 0.834, 0.848, 0.861]
# Regression flagged on day 12 (CUSUM 0.183)
# Most recent change before that: {'day': 10, 'change': 'prompt v13 -> v14'}
```

### 7.2 Code explanation

- cusum_drop adds each day's shortfall below the baseline minus a small slack value and resets to zero when quality is healthy.
- The slack ignores tiny normal dips and the threshold controls how much accumulated drop is needed before alerting.
- Scores are simulated as about 0.90 for ten days then about 0.84 after a prompt change on day 10.
- The detector fires on day 12 and last_change_before points to the prompt change as the likely cause.

### 7.3 Best coding practices

- Require a sustained drop across multiple checks or a statistical test before confirming a regression.
- Compare versions on the same golden set and review cases that flip from pass to fail not just the average.
- Log every change event with a timestamp so alerts can point to a likely cause.
- Connect confirmed regressions directly to a clear response process like rollback or investigation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo and DeepEval: run a golden set against prompt or model versions in CI and fail the build on regressions.
- LangSmith and Langfuse: store experiment results and compare two versions case by case.
- SciPy and statsmodels: statistical tests such as McNemar's test for paired pass and fail results.

### 8.2 Frameworks

Rollbacks covered earlier in Deployment & LLMOps are the common response action once a regression is confirmed. Canary releases send a small share of traffic to the new version first so a regression affects few users.

### 8.3 Tools

Alerting covered later in this module notifies the team automatically when a regression is detected.

### 8.4 When to use each

Use the golden set comparison before every release. Use a sustained window rule or CUSUM on live scores after release. Use Evaluation Monitoring for broad ongoing tracking and Drift Detection to spot input changes that are not caused by your own releases.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a precise automatic signal the moment quality falls behind.
- Links a quality drop to the specific change that likely caused it which speeds up rollback.
- Case level comparison shows exactly which behaviours broke.

### 9.2 Drawbacks

- A poorly chosen threshold can cause either missed regressions or excessive false alarms.
- The baseline itself needs periodic review since what counts as normal can genuinely shift over time.

### 9.3 Trade-offs

Regression detection trades some threshold-tuning effort for a precise automatic actionable quality alert.

### 9.4 Common mistakes

- Flagging a regression from a single fluctuation rather than requiring a sustained drop.
- Never updating the baseline causing outdated comparisons over time.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice requires a sustained confirmed drop before triggering an automatic regression alert.

### 10.2 Optimization techniques

Review and update the baseline periodically as real legitimate improvements shift what counts as normal quality.

### 10.3 Performance recommendations

Tune alert thresholds carefully balancing catching real regressions quickly against avoiding excessive false alarms.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI rolled back a GPT-4o update in April 2025 after it became overly flattering and said in its postmortem that it would expand evaluations to block such regressions before launch.

### 11.2 Anthropic

In September 2025 Anthropic published a postmortem on three infrastructure bugs that had degraded some Claude responses over several weeks. It explained that the bugs were hard to detect with its existing evaluations and described adding more sensitive production quality checks.

### 11.3 Stanford and Berkeley research

A 2023 study titled How is ChatGPT's behavior changing over time found that GPT-3.5 and GPT-4 behaved differently on some tasks between March and June 2023. It showed why teams using hosted models need their own regression checks.

### 11.4 Google SRE

Google's Site Reliability Engineering books describe canary releases where a new version gets a small share of traffic and is compared with the stable version before full rollout.

### 11.5 Production architecture

A typical production architecture runs the golden set in CI for every prompt or model change then releases to a canary slice and compares live scores with the stable version. A sustained drop triggers an alert with the related change events and a rollback.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a regression detection system for a hypothetical deployed model.

### 12.2 Step-by-step implementation

1. Build a golden set of twenty cases with expected behaviour.
2. Run two prompt versions on it and list cases that flip from pass to fail.
3. Simulate a series of daily quality scores with a drop after a change.
4. Apply a sustained window rule or CUSUM and decide what response should trigger once a regression is confirmed.

### 12.3 Production-ready approach

A production-ready approach requires sustained confirmation before alerting connects directly to rollback processes and reviews the baseline periodically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an overly sensitive threshold flagging normal expected fluctuation as a false regression.

### 13.2 Debugging techniques

When a regression is flagged investigate specific examples from the affected period to confirm it is a real meaningful drop.

### 13.3 Monitoring

Track regression detection alert frequency over time watching for a pattern of excessive false alarms needing threshold adjustment.

### 13.4 Logging

Log every regression detection result confirmed or not supporting later review and threshold tuning.

### 13.5 Security

Include safety checks such as jailbreak and PII leak tests in the regression suite because a change can make a model less safe while accuracy stays the same. Keep the golden set private so it does not leak into prompts or fine tuning data and stop being a fair test.

### 13.6 Cost optimization

Catching a regression quickly through automated detection limits the real-world cost of a quality problem affecting many users.

---

## 14. Summary

### 14.1 Key takeaways

- Regression Detection flags a meaningful quality drop against a known baseline.
- Before release compare versions on the same golden set case by case. After release watch for a sustained drop.
- Link each regression to recent change events and connect it to rollback.

### 14.2 Important points to remember

- Require a sustained drop not a single fluctuation before confirming a regression.
- Review and update the baseline periodically.
- The next lesson covers Performance Monitoring tracking speed and resource usage rather than quality.

### 14.3 Quick revision

Regression Detection flags the moment quality drops meaningfully below a trusted baseline usually after a change. It uses paired golden set comparisons before release and sustained drop detectors like CUSUM after release. The next lesson covers Performance Monitoring tracking speed and resource usage rather than quality.

