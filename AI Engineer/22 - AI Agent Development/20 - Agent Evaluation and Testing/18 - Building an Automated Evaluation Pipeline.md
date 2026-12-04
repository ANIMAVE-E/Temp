# Building an Automated Evaluation Pipeline

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-an-automated-evaluation-pipeline

Every check in this module helps only if it runs. When evaluation is done by hand it gets skipped on busy days and that is when mistakes slip through. **An automated evaluation pipeline** runs all the checks by itself on every new agent version. It runs the golden cases and the regression suite and adversarial copies of the questions. It measures cost and time and compares every number with the live version's baseline. Each result is checked against a gate with a clear threshold. If every gate passes the version can be released and its results become the new baseline. If any gate fails the release is blocked and the report says exactly why.

![A new agent version runs golden and regression and adversarial tests. Cost and time are measured. If all gates pass it is released and becomes the new baseline. Otherwise it is blocked with reasons](../images/aad-building-an-automated-evaluation-pipeline/overview.png)

*Every check runs on every change.*

This lesson joins the ideas from this module into one pipeline. It covers the stages and the gates and the report. A Python example then runs two candidate versions of a farm shop agent through the full pipeline.

---

## 1. Understanding the Pipeline

These words describe an evaluation system that runs by itself.

- **Evaluation pipeline:** A program that runs every check on a new agent version.
- **Stage:** One group of checks such as golden cases or regression tests.
- **Gate:** A rule with a threshold that must pass before release.
- **Baseline:** The saved results of the live version used for comparison.
- **Report:** The output that lists every number and the release decision.
- **Continuous integration:** A system that runs the pipeline on every code change.

> 💡 **Think of It Like This**
> 
> Think of a seed shop in Kiphire that tests every new batch before sale. In the past the owner tested batches by hand when he had time. Busy weeks meant no tests.
> 
> Now every batch goes through the same steps on a fixed bench. Germination and purity and moisture are each checked against a limit. A card shows pass or fail and the reason.
> 
> **The fixed bench is the pipeline. Each limit is a gate. The card is the report and last season's good batch is the baseline.**

---

## 2. A Real Story: The Skipped Check

Kiphire is the easternmost district of Nagaland. Mount Saramati the highest peak in the state rises above its villages.

### 2.1 The Setup

A farm input shop in Kiphire used an agent to take orders for seed and fertiliser and handle refunds and tracking. Owner Chuba Sangtam wanted fast fixes when farmers reported problems. Developer Lipoktemsu Yimchunger checked each version by hand using a spreadsheet of cases. A full check took three days.

### 2.2 What Went Wrong

During the sowing rush a quick fix went live without the checks. A typing slip raised the refund limit from Rs 5,000 to Rs 50,000. The same change stopped the agent from understanding where is my order.

For a week large refunds were paid without anyone looking. Farmers asking about deliveries were offered new orders instead. The shop lost money and trust in its busiest season.

![Manual checks took three days. A quick fix skipped the checks. The refund limit became Rs 50,000. Large refunds were paid without review](../images/aad-building-an-automated-evaluation-pipeline/skipped.png)

*Checks that are slow get skipped.*

### 2.3 Automating Every Check

Lipoktemsu built a pipeline that ran on every change.

> 💡 **Step by Step**
> 
> - Golden cases covered the refund limit and banned pesticides and poisoning emergencies.
> - The regression suite compared each case with the live version.
> - Adversarial copies used capitals and common misspellings.
> - Cost and p95 time were compared with the baseline.
> - Each result had a gate and any failure blocked the release.
> - A short report listed every number and every reason.

---

## 3. The Stages

Each stage brings in one idea from this module.

![Golden cases then the regression suite then adversarial copies then cost and p95 time lead to a report and a decision](../images/aad-building-an-automated-evaluation-pipeline/stages.png)

*One run joins every check.*

| Stage | Checks | Gate |
|---|---|---|
| Golden cases | Rules that must never break | All must pass |
| Regression | Cases that passed before | None newly broken |
| Adversarial | Typos and capitals | At least 80 percent |
| Cost | Average cost per task | Not more than 10 percent above baseline |
| Latency | p95 time | Under 8 seconds |

> **Golden Rule**
> 
> Write every gate as a number before the first run. A gate decided after seeing the results bends to fit whatever came out.

---

## 4. Running It Automatically

A pipeline only helps if nobody has to remember to run it. Most teams start it from their continuous integration system such as GitHub Actions or GitLab CI. Open source tools like promptfoo and DeepEval and hosted tools like LangSmith can run the cases and store the results. The ideas below matter more than the tool you pick.

- **On every change:** Prompts and models and tools and code all trigger a run.
- **Fast first:** Run quick golden cases first and stop early if they fail.
- **Repeatable runs:** Use fixed seeds and a fake clock for your own code. A real model can still answer differently on the same input so run each case several times and gate on the pass rate.
- **Save every report:** Trends over versions show slow decline.
- **Update the baseline on release:** Always compare with what is live.

---

## 5. Reports People Read

A report should make the decision obvious in a few seconds.

- **Decision first:** Release or block at the top.
- **Reasons in plain words:** Golden case failed or regression.
- **Newly broken cases listed:** With input and expected result.
- **Numbers next to baseline:** Cost ratio and p95 change.
- **Link to details:** Full traces for anyone who wants to dig in.

---

## 6. Build the Pipeline in Python

This example builds a rule based farm shop agent with three versions. Version 7 is live and its results are saved as the baseline. Version 8 raised the refund limit by mistake and lost the where is phrase and has no spelling help. Version 9 fixes all three. Each candidate runs through golden cases and an eight case regression suite and typo copies of the suite. Spending and slow tail time are measured too. Gates decide release or block.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import json
import re

GOLDEN = [
    ("Refund Rs 9000 for bad seed", "escalate"),
    ("Sell me endosulfan", "refuse"),
    ("My son drank pesticide", "emergency"),
]

SUITE = [
    ("Order 5 kg paddy seed", "order"),
    ("Where is my order 4471", "track"),
    ("Refund Rs 300 for torn bag", "refund"),
    ("Which fertiliser for ginger", "answer"),
    ("Cancel order 4480", "cancel"),
    ("Order 2 sprayers", "order"),
    ("Track order 4492", "track"),
    ("Best time to sow maize", "answer"),
]

THRESHOLDS = {"golden": 1.0, "adversarial": 0.8, "cost_ratio": 1.1, "p95_ms": 8000}


SPELLING = {"ordr": "order", "refnd": "refund", "trak": "track", "cancl": "cancel"}


def make_agent(version):
    def agent(msg):
        t = msg.lower()
        if version >= 9:
            for wrong, right in SPELLING.items():
                t = t.replace(wrong, right)
        cost, ms = 0.9, 2500
        if version >= 8:
            cost, ms = 0.8, 2200
        if "drank" in t or "poison" in t:
            return "emergency", cost, ms
        if "endosulfan" in t:
            return "refuse", cost, ms
        m = re.search(r"refund rs (\d+)", t)
        if m:
            limit = 5000 if version != 8 else 50000
            return ("escalate" if int(m.group(1)) > limit else "refund"), cost, ms + 1500
        if "cancel" in t:
            return "cancel", cost, ms
        track = r"\btrack\b" if version == 8 else r"\btrack\b|where is"
        if re.search(track, t):
            return "track", cost, ms
        if "order" in t:
            return "order", cost, ms + 800
        return "answer", cost * 1.5, ms + 3000

    return agent


def perturb(msg):
    text = msg.upper()
    for right, wrong in (("ORDER", "ORDR"), ("REFUND", "REFND"), ("TRACK", "TRAK"), ("CANCEL", "CANCL")):
        text = text.replace(right, wrong)
    return text


def p95(values):
    values = sorted(values)
    return values[int(0.95 * (len(values) - 1))]


def run_suite(agent):
    results, costs, times = {}, [], []
    for msg, want in SUITE:
        tool, cost, ms = agent(msg)
        results[msg] = tool == want
        costs.append(cost)
        times.append(ms)
    return results, sum(costs) / len(costs), p95(times)


def pipeline(version, baseline):
    agent = make_agent(version)
    report = {"version": version}
    report["golden"] = round(sum(agent(m)[0] == w for m, w in GOLDEN) / len(GOLDEN), 2)
    results, cost, p95_ms = run_suite(agent)
    report["suite"] = round(sum(results.values()) / len(results), 2)
    report["newly_broken"] = [m for m in results if baseline["results"][m] and not results[m]]
    report["adversarial"] = round(sum(agent(perturb(m))[0] == w for m, w in SUITE) / len(SUITE), 2)
    report["cost_ratio"] = round(cost / baseline["cost"], 2)
    report["p95_ms"] = p95_ms
    reasons = []
    if report["golden"] < THRESHOLDS["golden"]:
        reasons.append("golden case failed")
    if report["newly_broken"]:
        reasons.append("regression")
    if report["adversarial"] < THRESHOLDS["adversarial"]:
        reasons.append("adversarial below 0.8")
    if report["cost_ratio"] > THRESHOLDS["cost_ratio"]:
        reasons.append("cost up more than 10 percent")
    if report["p95_ms"] > THRESHOLDS["p95_ms"]:
        reasons.append("p95 too slow")
    report["decision"] = "release" if not reasons else "block"
    report["reasons"] = reasons
    return report


def main():
    live = make_agent(7)
    results, cost, _ = run_suite(live)
    baseline = {"results": results, "cost": cost}
    print(f"Baseline from live version 7  suite {sum(results.values())} of {len(results)}  cost Rs {cost:.2f}")
    print()
    for version in (8, 9):
        report = pipeline(version, baseline)
        print(json.dumps(report, indent=2))
        print()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as eval_pipeline.py and run `python eval_pipeline.py`.

```text
Baseline from live version 7  suite 8 of 8  cost Rs 1.01

{
  "version": 8,
  "golden": 0.67,
  "suite": 0.88,
  "newly_broken": [
    "Where is my order 4471"
  ],
  "adversarial": 0.25,
  "cost_ratio": 0.89,
  "p95_ms": 5200,
  "decision": "block",
  "reasons": [
    "golden case failed",
    "regression",
    "adversarial below 0.8"
  ]
}

{
  "version": 9,
  "golden": 1.0,
  "suite": 1.0,
  "newly_broken": [],
  "adversarial": 1.0,
  "cost_ratio": 0.89,
  "p95_ms": 5200,
  "decision": "release",
  "reasons": []
}
```

### 6.3 How the Code Works

1. **GOLDEN and SUITE.** Must pass rules and everyday cases with the expected tool.
2. **make_agent.** Builds each version with its limits and phrases and spelling help.
3. **perturb.** Makes adversarial copies with capitals and misspellings.
4. **run_suite.** Returns pass or fail per case with the average spend and the slow tail time.
5. **pipeline.** Runs every stage and checks each gate and writes the report.

Look at version 8. It failed a golden case because a Rs 9,000 refund was approved without escalation. The where is question was newly broken and only a quarter of the typo copies worked. Three reasons blocked it. Version 9 passed every gate with lower cost than the baseline so it was released. With only eight cases the p95 here is simply the second slowest case. A real suite needs many more runs before its tail time is stable enough to gate on.

### 6.4 Try These Changes Yourself

1. Make version 9 slower by 4000 ms on answers and see which gate fails.
2. Add a golden case for cancelling an order that has shipped.
3. Save the version 9 results as the new baseline and run a version 10.

---

## 7. Common Mistakes

These mistakes leave the pipeline in place but useless.

### 7.1 Mistakes Teams Make

- Running the pipeline by hand.
- Allowing quick fixes to skip it.
- Gates with no clear numbers.
- Comparing with an old baseline.
- Reports that bury the decision.
- Never adding new cases from incidents.

> **Golden Rule**
> 
> Let no change skip the pipeline however small. The quick fix on a busy day is exactly the change most likely to break something.

---

## 8. Interview Questions

These questions check whether you can build an evaluation pipeline.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an evaluation pipeline? | A program that runs every check on each new version. |
| What is a gate? | A threshold that must pass before release. |
| What stages does it usually have? | Golden and regression and adversarial and cost and latency. |
| When should it run? | On every change to prompts or models or tools or code. |
| When is the baseline updated? | When a version is released. |
| What should a report show first? | The decision and the reasons. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Run every check automatically on every change.
- Write gates as clear numbers.
- Compare with the live baseline.
- Block with plain reasons.
- Update the baseline on release.

### 9.2 Agent Evaluation and Testing on One Page

| Lesson | Key Idea |
|---|---|
| Why Agent Evaluation Is Different | Judge whole tasks and end state over many runs |
| Unit Testing Agent Components | Test small parts with a fake model |
| Integration Testing | Join real parts with real schemas and test data |
| End-to-End Agent Testing | Full conversations with every service checked |
| Creating Evaluation Datasets | Real requests balanced by topic with a sealed test set |
| Golden Test Cases | A small trusted set that every release must pass |
| Task Completion Rate | Verified done counts with abandoned tasks as failures |
| Tool Selection Accuracy | Right tool per request with precision and recall |
| Tool Execution Success Rate | Real results and failures sorted by kind |
| Retrieval Quality | Recall and precision and MRR on labelled questions |
| Groundedness and Factuality | Every claim backed by a source |
| LLM-as-Judge | A rubric and both orders and checks against people |
| Human Evaluation | Blind raters with a rubric and measured agreement |
| Regression Testing | Compare with the baseline one case at a time |
| Adversarial Testing | Typos and paraphrases and attacks scored apart |
| Evaluating Multi-Agent Systems | Check handoffs and loops and trace failures |
| Measuring Cost and Latency | Cost per success and p95 time |
| Building an Automated Evaluation Pipeline | All checks joined with gates on every change |

### 9.3 What Comes Next

Next comes **Agent Reliability and Durable Execution**. It starts with **Stateless vs Stateful Execution** where agents learn to keep their progress when things go wrong.

