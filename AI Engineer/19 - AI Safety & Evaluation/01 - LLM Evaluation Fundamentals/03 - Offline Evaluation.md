# Offline Evaluation

*AI Engineer › AI Safety & Evaluation › LLM Evaluation Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/offline-evaluation

The Evaluation Pipeline in the previous lesson gave you a repeatable way to score a version of an LLM system. This lesson covers Offline Evaluation: using that pipeline on saved data to judge candidate models and prompts before any real user sees them.

![A new model or prompt version not yet live for real users offline evaluation checking its quality safely before it ever reaches them confidence to launch or a clear reason not to](../images/offline-evaluation/1785952802209-267574631.png)

*This is exactly what offline evaluation provides: safe honest quality checking before any real user is ever exposed to a candidate.*

---

## 1. Introduction

### 1.1 What is it?

Offline evaluation measures a candidate model prompt or RAG setup on a fixed dataset without live users. The data can be a hand written golden set real past queries replayed from logs or synthetic cases generated to cover gaps. The candidate is scored on quality and also on latency cost and safety and is compared with the current production baseline.

### 1.2 Why does it exist?

Online Evaluation in the next lesson uses real live traffic so a broken candidate harms real users. Offline evaluation is cheap fast and safe. You can try ten prompt variants in an afternoon and throw away the bad ones before any of them touch production.

### 1.3 Why should you learn it?

Offline evaluation is the first gate in almost every LLM release process. Doing it well means avoiding two traps: an evaluation set that leaks into your prompts so scores look better than reality and differences that are only noise because the set is too small.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new aircraft design is tested extensively in simulations and on the ground before a single passenger ever boards it. Offline evaluation gives a model candidate that same safe thorough testing before any real user is ever exposed to it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team switched its support bot to a cheaper model after a quick offline check showed overall accuracy dropping by only 4 points. Within a week complaints from Hindi speaking customers doubled. The offline data had a Hindi slice where the cheaper model was much worse but nobody looked at results by slice. A slice level gate would have rejected the switch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Online tests take days and carry risk. Offline evaluation is needed to filter candidates quickly and safely so that only promising ones reach real users. It cannot capture every real world effect which is why the next lesson adds online evaluation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Golden set | A curated set of cases with trusted expected answers |
| Log replay | Running a candidate on real past user queries taken from production logs |
| Held-out test set | Cases never used while writing prompts or training so they give an honest score |
| Contamination | Overlap between the evaluation data and training data or prompt examples which inflates scores |
| Slice | A subset of cases such as one language topic or customer type scored separately |
| Quality bar | The minimum result a candidate must reach on each metric before it moves on |
| Offline online gap | The difference between offline scores and real user outcomes after launch |

### 3.2 Fundamental principles

Offline evaluation checks quality before anything reaches users while Online Evaluation in the next lesson checks it with real traffic. They answer different questions so mature teams use both.

![Online Evaluation covered in the next lesson checking quality using real live user traffic compared with Offline Evaluation checking quality safely before anything reaches real users at all](../images/offline-evaluation/1785952806605-587951743.png)

*This comparison shows exactly why offline evaluation runs first as a safe check before any real-world risk is taken.*

Keep a development split and a test split. Tune prompts while looking at the development cases and check the final choice once on the test cases. If you keep editing a prompt until the test set passes you have overfitted to the test set and the score no longer predicts real performance.

Report by slice and with uncertainty. A small overall change can hide a large drop for one language or topic and a difference of a few points on a few hundred cases can be pure noise. A paired bootstrap on the same cases shows whether a difference is real.

### 3.3 Important components

- The evaluation pipeline from the previous lesson that runs candidates and scores them.
- Held-out data from golden sets log replay or synthetic generation with contamination checks.
- Scorers for quality plus measurements of latency cost and safety.
- Slice level reporting and a paired comparison with the baseline.
- A quality bar per metric and per important slice that decides whether a candidate moves to online testing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect held-out cases from a golden set and replayed production queries and remove any that overlap with prompt examples or training data.
> - Split them into development and test sets.
> - Iterate on candidates using only the development set.
> - Run the final candidates and the baseline on the test set and measure quality latency cost and safety.
> - Compare with the baseline overall and per slice with confidence intervals.
> - Reject candidates below the bar and send the best one to online evaluation.

### 4.2 Internal processing

For log replay the pipeline reads past requests from production logs removes personal data and sends them to the candidate. Many of these have no expected answer so they are scored with reference-free methods or an LLM judge covered later in this module. The same cases are run through the baseline so each case gives a paired comparison.

![A candidate model or prompt version ready to test it running against a fixed evaluation set covered earlier scores revealing whether it meets the required quality bar a launch decision made safely before any real user sees the candidate](../images/offline-evaluation/1785952808587-592819961.png)

*This flow is exactly the practical process behind safely checking a candidate before it ever reaches real users.*

### 4.3 Data flow

Golden cases and replayed logs flow into a contamination filter and then into development and test splits. Candidates read only the development split during iteration. The test split feeds the final run whose results go into a comparison table with metrics by slice and a decision for each candidate.

![Why offline evaluation matters before a real launch including catching a real quality problem before it ever reaches a real user letting a team compare many candidates safely without any real-world risk and providing a clear evidence-based gate before committing to a real launch](../images/offline-evaluation/1785952810626-338545483.png)

*Recognizing these benefits together is exactly why offline evaluation is the standard first step before any real launch.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team with several candidate prompts or model versions runs each one through the evaluation pipeline covered earlier offline and safely. Scores reveal which candidates meet the required quality bar reliably and only a candidate that passes offline evaluation moves toward a real launch.

![A team with several candidate prompts or model versions each candidate running through the evaluation pipeline covered earlier offline safely scores revealing which candidates meet the required quality bar reliably only a candidate that passes offline evaluation moving toward a real launch](../images/offline-evaluation/1785952813126-651267815.png)

*This end-to-end view is exactly how offline evaluation acts as a safe gate before any candidate reaches a real launch decision.*

### 5.2 Component interaction

- The next lesson covers Online Evaluation checking quality using real live user traffic afterward.
- This directly applies the Evaluation Pipeline covered in the previous lesson.
- It also relies on Evaluation Datasets covered later supplying the held-out set offline evaluation checks against.

### 5.3 Scalability considerations

Offline runs can use thousands of cases with no user risk but each case may cost a model call and a judge call. Use cached generations a cheap smoke set for quick iteration and the full test set only for final decisions.

### 5.4 Where it fits in production

Offline evaluation is the first gate. Candidates that pass move on to shadow or A/B tests covered in Online Evaluation next and then to a gradual rollout from the Deployment and LLMOps category.

---

## 6. Examples

### 6.1 Beginner example

A candidate is run on a small held-out set and must reach a quality bar of 0.8.

```python
QUALITY_BAR = 0.8

held_out = [
    {"input": "12 x 8", "expected": "96"},
    {"input": "15% of 200", "expected": "30"},
    {"input": "Square root of 144", "expected": "12"},
    {"input": "7 cubed", "expected": "343"},
    {"input": "1000 / 8", "expected": "125"},
]

def candidate_model(question):
    answers = {"12 x 8": "96", "15% of 200": "30", "Square root of 144": "12",
               "7 cubed": "243", "1000 / 8": "125"}
    return answers[question]

def run_offline_evaluation(model_fn, cases, bar):
    correct = sum(model_fn(c["input"]).strip() == c["expected"] for c in cases)
    accuracy = correct / len(cases)
    return {"correct": correct, "total": len(cases), "accuracy": accuracy, "passed": accuracy >= bar}

print(run_offline_evaluation(candidate_model, held_out, QUALITY_BAR))

```

Output:

```text
{'correct': 4, 'total': 5, 'accuracy': 0.8, 'passed': True}
```

The candidate gets 7 cubed wrong since the answer is 343 and still just passes the bar. On five cases one more mistake would fail it which shows why real evaluation sets need far more cases.

### 6.2 Intermediate example

Before trusting a score remove contaminated cases and keep a separate test split. This example flags a case that copies words from the prompt's few-shot example and then splits the clean cases.

```python
import random

def ngrams(text, n=8):
    words = text.lower().split()
    return {" ".join(words[i:i + n]) for i in range(len(words) - n + 1)}

def contaminated(eval_cases, dev_texts, n=8):
    dev_grams = set().union(*(ngrams(t, n) for t in dev_texts))
    return [c["id"] for c in eval_cases if ngrams(c["input"], n) & dev_grams]

few_shot_examples = [
    "Customer asks whether a damaged phone delivered yesterday can be returned within the refund window",
]
cases = [
    {"id": "c1", "input": "Can a damaged phone delivered yesterday can be returned within the refund window for electronics"},
    {"id": "c2", "input": "Is cash on delivery available for orders shipped to Pune"},
    {"id": "c3", "input": "How long does a refund take to reach my UPI account after pickup"},
    {"id": "c4", "input": "Can I change the delivery address after the order has shipped"},
    {"id": "c5", "input": "Do you charge for delivery on orders below 499 rupees"},
]
leaked = contaminated(cases, few_shot_examples)
print("Overlapping with prompt examples:", leaked)

rng = random.Random(42)
ids = [c["id"] for c in cases if c["id"] not in leaked]
rng.shuffle(ids)
dev, test = ids[:2], ids[2:]
print("Dev split for prompt tuning:", sorted(dev))
print("Test split for the final check:", sorted(test))

```

Output:

```text
Overlapping with prompt examples: ['c1']
Dev split for prompt tuning: ['c3', 'c4']
Test split for the final check: ['c2', 'c5']
```

Case c1 shares a long run of words with a prompt example so the model may just echo it. It is dropped and the remaining cases are split so prompts are tuned on c3 and c4 and checked once on c2 and c5.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every week a team replays 2000 anonymised production queries through each candidate and the baseline. The report shows accuracy p95 latency and cost per thousand requests overall and for each language and topic. Only a candidate that loses nothing important and shows a real gain moves to a 5 percent online test.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script compares two candidates with the production baseline on 400 simulated cases across three slices. It reports accuracy p95 latency cost and a paired bootstrap confidence interval for the accuracy difference and then applies a decision rule. In practice the rows would come from your evaluation pipeline.

```python
import random
import statistics

rng = random.Random(0)
N = 400
slices = ["refunds"] * 120 + ["delivery"] * 160 + ["hindi_queries"] * 120

def simulate(accuracy_by_slice, latency_ms, cost_per_1k_inr):
    rows = []
    for s in slices:
        rows.append({
            "slice": s,
            "correct": rng.random() < accuracy_by_slice[s],
            "latency_ms": rng.gauss(latency_ms, latency_ms * 0.2),
        })
    return {"rows": rows, "cost_per_1k_inr": cost_per_1k_inr}

candidates = {
    "baseline": simulate({"refunds": 0.86, "delivery": 0.90, "hindi_queries": 0.80}, 1800, 95),
    "cheaper_model": simulate({"refunds": 0.84, "delivery": 0.91, "hindi_queries": 0.62}, 900, 30),
    "new_prompt": simulate({"refunds": 0.93, "delivery": 0.92, "hindi_queries": 0.82}, 1900, 98),
}

def paired_bootstrap(base_rows, cand_rows, rounds=2000, seed=1):
    r = random.Random(seed)
    diffs = [c["correct"] - b["correct"] for b, c in zip(base_rows, cand_rows)]
    means = sorted(statistics.fmean(r.choices(diffs, k=len(diffs))) for _ in range(rounds))
    return statistics.fmean(diffs), means[int(0.025 * rounds)], means[int(0.975 * rounds)]

def summarise(name, result, base):
    rows = result["rows"]
    acc = statistics.fmean(r["correct"] for r in rows)
    p95 = sorted(r["latency_ms"] for r in rows)[int(0.95 * len(rows))]
    by_slice = {s: round(statistics.fmean(r["correct"] for r in rows if r["slice"] == s), 2) for s in sorted(set(slices))}
    line = f"{name:14} acc {acc:.3f} p95 {p95:5.0f} ms cost Rs {result['cost_per_1k_inr']}/1k"
    if name != "baseline":
        diff, low, high = paired_bootstrap(base["rows"], rows)
        line += f" diff {diff:+.3f} [{low:+.3f}, {high:+.3f}]"
    return line, by_slice

base = candidates["baseline"]
for name, result in candidates.items():
    line, by_slice = summarise(name, result, base)
    print(line)
    print(" " * 15, dict(sorted(by_slice.items())))

def decide(name, result, base, max_slice_drop=0.10):
    _, base_slices = summarise("baseline", base, base)
    _, slices_now = summarise(name, result, base)
    dropped = [s for s in base_slices if base_slices[s] - slices_now[s] > max_slice_drop]
    if dropped:
        return f"reject: {', '.join(dropped)} dropped more than {max_slice_drop:.0%}"
    _, low, _ = paired_bootstrap(base["rows"], result["rows"])
    if low > 0:
        return "send to online test"
    return "no clear win yet: add cases or keep baseline"

print()
for name in ("cheaper_model", "new_prompt"):
    print(f"{name}: {decide(name, candidates[name], base)}")

```

Output:

```text
baseline       acc 0.858 p95  2436 ms cost Rs 95/1k
                {'delivery': 0.88, 'hindi_queries': 0.86, 'refunds': 0.82}
cheaper_model  acc 0.818 p95  1206 ms cost Rs 30/1k diff -0.040 [-0.092, +0.010]
                {'delivery': 0.92, 'hindi_queries': 0.62, 'refunds': 0.88}
new_prompt     acc 0.897 p95  2603 ms cost Rs 98/1k diff +0.040 [-0.005, +0.085]
                {'delivery': 0.96, 'hindi_queries': 0.8, 'refunds': 0.91}

cheaper_model: reject: hindi_queries dropped more than 10%
new_prompt: no clear win yet: add cases or keep baseline
```

### 7.2 Code explanation

- simulate stands in for running a candidate on the same 400 cases and records correctness and latency per case.
- paired_bootstrap resamples the per case differences between candidate and baseline 2000 times to get a 95 percent interval.
- The cheaper model is three times cheaper and twice as fast and its overall drop looks small but the Hindi slice falls from 0.86 to 0.62 so it is rejected.
- The new prompt is 4 points better but the interval still includes zero so the gain is not proven. The right move is more test cases before an online test.
- decide checks slice drops first and only then requires a clear overall win.

### 7.3 Best coding practices

- Set the quality bar from business needs per metric and per important slice.
- Run baseline and candidates on exactly the same cases so comparisons are paired.
- Never tune prompts on the test split.
- Report latency and cost next to quality so trade-offs are visible.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo DeepEval and Ragas run offline test suites for prompts and RAG systems.
- LangSmith and Langfuse store datasets from production traces and run experiments that compare candidates.
- lm-evaluation-harness and Inspect run standard benchmark suites offline.

### 8.2 Frameworks

CI/CD for LLMs from the Deployment category runs offline evaluation automatically and blocks a release that fails the bar.

### 8.3 Tools

The Evaluation Datasets lesson later in this module covers how to build and version the golden and replay sets used here.

### 8.4 When to use each

Use offline evaluation before any candidate reaches real traffic and Online Evaluation covered next once it has already passed that first safe check.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches a real quality problem before it ever reaches a real user.
- Lets a team compare many candidates safely without any real-world risk.

### 9.2 Drawbacks

- A fixed dataset never covers every real scenario so offline scores can differ from live results.
- Offline scores cannot show user behaviour such as whether people found an answer helpful.
- Datasets go stale as products and user questions change.

### 9.3 Trade-offs

Offline evaluation trades some real-world completeness for a safe risk-free first check before launch.

### 9.4 Common mistakes

- Tuning prompts until the test set passes which overfits to it.
- Using cases that overlap with few-shot examples or fine-tuning data.
- Looking only at the overall score and missing a slice that collapsed.
- Treating a small difference on a small set as a real improvement.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice requires every candidate to pass offline evaluation before it is even considered for real traffic.

### 10.2 Optimization techniques

Keep the held-out evaluation set genuinely separate from anything used in training or prompt development.

### 10.3 Performance recommendations

Measure latency and cost offline as well as quality since a candidate that is slightly better but twice as slow may still be the wrong choice.

---

## 11. Real Company Usage

### 11.1 Model release reports

OpenAI Anthropic Google and Meta publish offline benchmark and safety evaluation results in technical reports and system cards before or at release. These are offline evaluations run on fixed datasets.

### 11.2 Contamination research

Studies of benchmarks such as GSM8K have found that some models score noticeably lower on fresh look alike questions than on the public test set which is evidence of contamination. This is why teams keep private held-out sets.

### 11.3 Recommendation systems

Netflix has written publicly that offline metrics do not always predict online results which is why it uses offline evaluation to shortlist candidates and A/B tests to make the final decision.

### 11.4 Production architecture

A typical production architecture requires passing offline evaluation as a mandatory gate before a candidate proceeds to Online Evaluation covered next.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out an offline evaluation gate for a candidate model or prompt.

### 12.2 Step-by-step implementation

1. Collect 200 cases from a golden set and anonymised past queries and tag each with a slice such as language or topic.
2. Remove cases that overlap with your prompt examples and split the rest into development and test sets.
3. Tune two candidate prompts using only the development set.
4. Run both candidates and the baseline on the test set and record accuracy latency and cost.
5. Report results by slice and compute a paired bootstrap interval for each difference.
6. Write down which candidate moves to an online test and why.

### 12.3 Production-ready approach

A production-ready approach never skips offline evaluation keeps its evaluation set genuinely held out and enforces the quality bar consistently.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluation set contamination where the held-out set accidentally overlaps with training or development data.

### 13.2 Debugging techniques

When offline evaluation results look suspiciously good check for accidental overlap between the evaluation set and any data used in development.

### 13.3 Monitoring

Track offline results for every candidate over time and compare them with the online results that follow. A growing gap means the offline dataset no longer reflects real users and needs refreshing.

### 13.4 Logging

Log every offline evaluation run's configuration and results supporting later audit of exactly why a candidate did or did not launch.

### 13.5 Security

Protect the held-out evaluation set from being accidentally exposed or used in training preserving its usefulness as an honest check.

### 13.6 Cost optimization

Catching a broken candidate offline is far cheaper than discovering it only after exposing real users during Online Evaluation.

---

## 14. Summary

### 14.1 Key takeaways

- Offline evaluation scores candidates on saved data before any user sees them.
- Held-out uncontaminated data and a separate test split keep scores honest.
- Slice level results and confidence intervals stop you from shipping hidden regressions or noise.

### 14.2 Important points to remember

- Keep the evaluation set genuinely held out avoiding any overlap with development data.
- Never skip offline evaluation even under time pressure.
- The next lesson covers Online Evaluation checking quality using real live user traffic afterward.

### 14.3 Quick revision

Offline Evaluation checks a candidate model or prompt's quality safely against a held-out evaluation set before any real user is ever exposed to it acting as the required first gate before launch. The next lesson covers Online Evaluation checking quality using real live user traffic afterward.

