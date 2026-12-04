# Agent Failure Monitoring

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-failure-monitoring

Normal services count failures as errors and crashes. Agents fail in many quieter ways. A run can hit its step limit and send a polite sorry. It can return a reply with a missing field. It can finish without error while the user clicks thumbs down or asks for a person. If only exceptions are counted the dashboard shows a tiny failure rate while a quarter of users are let down. **Agent failure monitoring** gives every finished run a label. It is either ok or one of a set of failure types. The rate of each type is counted over time. An alert fires when any rate jumps and the type points the team to the cause.

![Every finished run is classified into a failure type or ok. Each type is counted per hour. An alert fires when a rate jumps. The team fixes the type that grew](../images/aad-agent-failure-monitoring/overview.png)

*Count every way a run can let a user down.*

This lesson covers the kinds of agent failure and how to detect each one. It also covers how to watch failure rates over time. A Python example then labels a day of certificate requests and finds a failure type that the old check missed.

---

## 1. Understanding Agent Failures

These words describe the ways an agent run can fail.

- **Hard failure:** An exception or crash that stops the run.
- **Soft failure:** A run that ends normally but does not help the user.
- **Step limit:** The most steps a run may take before it is stopped.
- **Output check:** A rule that tests a reply for required parts.
- **Failure type:** A named group of failures with a shared cause.
- **Failure rate:** The share of runs that failed in a period.

> 💡 **Think of It Like This**
> 
> Think of a certificate counter at the district office in Longleng. The clerk counts only the days the printer breaks as bad days.
> 
> Yet many people leave with a slip that says come back tomorrow. Others get a certificate with the wrong name. A good supervisor counts every kind of disappointed visitor and not only the printer faults.
> 
> **The printer fault is a hard failure. The come back tomorrow slip is a soft failure. Counting each kind of visitor is labelling failure types.**

---

## 2. A Real Story: Three Percent

Longleng is a district in northern Nagaland and the home of the Phom Naga people. Its headquarters town sits on a ridge above the Dikhu valley.

### 2.1 The Setup

The district office in Longleng used an agent to help people get residence and income certificates through the state portal. Deputy commissioner Chingmak Phom wanted fewer trips to the office for simple papers. Developer Yanpong Phom counted failed runs as runs that threw an exception.

### 2.2 What Went Wrong

After lunch the portal began to expire sessions early. The agent tried to log in again and again until it hit its step limit. It then sent a polite message saying it could not finish. That reply raised no exception so it was counted as a success.

The dashboard showed three percent failures. In the afternoon two out of five people were turned away.

![The portal session expired after lunch. The agent looped to the step limit. A polite sorry reply was counted as success. The dashboard showed three percent failed](../images/aad-agent-failure-monitoring/hidden.png)

*A polite failure is still a failure.*

### 2.3 Labelling Every Run

Yanpong gave every run a label.

> 💡 **Step by Step**
> 
> - Runs with an exception were labelled exception.
> - Runs that reached the step limit were labelled step limit.
> - Replies without a certificate number were labelled bad output.
> - Runs with thumbs down were labelled user unhappy.
> - Each label was counted per hour with an alert above twenty percent.
> - The step limit count jumped after one o clock and pointed to the portal.

---

## 3. Types of Agent Failure

Each failure type needs its own way to detect it.

![A failed run can be an exception or crash or a step limit or timeout or a bad output found by a check or an unhappy user or handoff](../images/aad-agent-failure-monitoring/types.png)

*Hard failures are only one kind.*

| Type | How to Detect It |
|---|---|
| Exception | Caught error in the run |
| Step limit or timeout | Run stopped by a limit |
| Bad output | Check for required fields or format |
| Refusal or sorry reply | Match known give up phrases |
| User unhappy | Thumbs down or complaint |
| Handoff | Run passed to a person |

Cheap rules should come first because they run on every run at no cost. Step limits and timeouts and missing fields and known give up phrases are all simple checks in code. Some soft failures slip past every rule. A reply can contain a valid certificate number and still answer a different question. For those teams sample a small share of runs and score them with a judge model or a human reviewer. The lesson on Evaluation in Production covers that in detail. Treat thumbs down with care too. Most users never click either button so a low thumbs down count does not prove users are happy.

> **Golden Rule**
> 
> Count soft failures as failures. A polite reply that does not do the task fails the user just as surely as a crash.

---

## 4. Watching Failure Rates

Rates over time show when something changed.

- **Per type:** A jump in one type points to its cause.
- **Per hour:** Daily totals hide afternoon problems.
- **Per feature:** One broken feature can hide among healthy ones.
- **Against a baseline:** Alert on a rise and not on a fixed small number.
- **With examples:** Link each type to a few sample traces.

---

## 5. From Label to Fix

Each type suggests where to look first.

| Type That Grew | Where to Look |
|---|---|
| Exception | Recent code deploy |
| Step limit | A tool or site the agent keeps retrying |
| Bad output | Prompt or model change |
| User unhappy | Answer quality and tone |
| Handoff | Tasks the agent cannot handle |

---

## 6. Failure Monitoring in Python

This example runs sixty certificate requests an hour from nine to five. A few runs throw exceptions and a few replies miss the certificate number. Some users click thumbs down. From one o clock a quarter of runs loop to the step limit and send a sorry message. The script compares the old exception count with labelled failure types. It then prints the failure rate by hour.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed.

```python
import random
from collections import Counter

RNG = random.Random(17)
MAX_STEPS = 8


def one_run(hour):
    if RNG.random() < 0.02:
        return {"exception": "ValueError", "steps": 2, "reply": None, "thumbs": None}
    steps = RNG.randint(2, 6)
    if hour >= 13 and RNG.random() < 0.25:
        steps = MAX_STEPS
        reply = "Sorry I could not finish this request"
    elif RNG.random() < 0.04:
        reply = "Certificate number is"
    else:
        reply = f"Your certificate LNG-{RNG.randint(1000, 9999)} is ready"
    thumbs = "down" if RNG.random() < 0.05 else "up"
    return {"exception": None, "steps": steps, "reply": reply, "thumbs": thumbs}


def classify(run):
    if run["exception"]:
        return "exception"
    if run["steps"] >= MAX_STEPS:
        return "step limit"
    if "LNG-" not in run["reply"]:
        return "bad output"
    if run["thumbs"] == "down":
        return "user unhappy"
    return "ok"


def main():
    runs = [(hour, one_run(hour)) for hour in range(9, 18) for _ in range(60)]
    naive = sum(r["exception"] is not None for _, r in runs)
    print(f"{len(runs)} runs from 9 to 17 hours")
    print(f"Old check counts only exceptions: {naive} failures ({naive / len(runs):.1%})")
    print()
    labels = Counter(classify(r) for _, r in runs)
    failed = sum(v for k, v in labels.items() if k != "ok")
    print(f"New check with failure types: {failed} failures ({failed / len(runs):.1%})")
    for name, count in labels.most_common():
        print(f"  {name:<13} {count:>4}")
    print()
    print("Failure rate by hour")
    print("  hour  rate   step limit")
    for hour in range(9, 18):
        hr = [r for h, r in runs if h == hour]
        bad = [classify(r) for r in hr if classify(r) != "ok"]
        rate = len(bad) / len(hr)
        sl = bad.count("step limit")
        flag = "  <- alert" if rate > 0.20 else ""
        print(f"  {hour:>4}  {rate:>4.0%}  {sl:>10}{flag}")


main()
```

### 6.2 What You Will See

Save the file as failure_monitoring.py and run `python failure_monitoring.py`.

```text
540 runs from 9 to 17 hours
Old check counts only exceptions: 16 failures (3.0%)

New check with failure types: 137 failures (25.4%)
  ok             403
  step limit      78
  user unhappy    22
  bad output      21
  exception       16

Failure rate by hour
  hour  rate   step limit
     9    8%           0
    10   12%           0
    11   17%           0
    12   12%           0
    13   30%          14  <- alert
    14   40%          18  <- alert
    15   33%          14  <- alert
    16   43%          18  <- alert
    17   33%          14  <- alert
```

### 6.3 How the Code Works

1. **one_run.** Makes one run with steps and reply and user feedback.
2. **classify.** Gives each run a label in a fixed order of checks.
3. **naive.** Counts only runs with an exception.
4. **labels.** Counts runs per label for the whole day.
5. **by hour.** Prints the failure rate and step limit count with an alert.

Look at the two totals. Counting only exceptions gave 3 percent. Labelling every run gave 25.4 percent with step limit the largest type. The hourly view shows rates under twenty percent in the morning. From one o clock they rise to between 30 and 43 percent and every hour has step limit failures. The script uses a fixed twenty percent alert line to stay short. In production compare each hour with a baseline as section 4 explains. The morning here already sits between 8 and 17 percent so a fixed line could fire on a normal busy hour or miss a slow climb.

### 6.4 Try These Changes Yourself

1. Add a handoff label for replies that ask for a person.
2. Alert when one type doubles against the morning rate.
3. Print one sample run for each label.

---

## 7. Common Mistakes

These mistakes make failure rates look better than they are.

### 7.1 Mistakes Teams Make

- Counting only exceptions.
- Treating sorry replies as success.
- No output checks for required parts.
- Ignoring user feedback.
- One daily total that hides bad hours.
- No link from a failure type to example runs.

> **Golden Rule**
> 
> Label every run with one type and keep the labels fixed. Stable labels let you compare this week with last week.

---

## 8. Interview Questions

These questions check whether you understand failure monitoring.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a soft failure? | A run that ends normally but does not help the user. |
| Why are exceptions not enough? | Many agent failures raise no error. |
| How do you catch bad output? | Checks for required fields or format. |
| Why label failure types? | Each type points to a different cause. |
| Why watch rates by hour? | Daily totals hide short bad periods. |
| What does a step limit jump suggest? | The agent is looping on a tool or site. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Label every run.
- Count soft failures.
- Check outputs for required parts.
- Watch rates per type and hour.
- Link types to sample runs.

### 9.2 What Comes Next

Many failures follow a change. The next lesson **Prompt and Model Versioning** covers keeping track of what changed.

