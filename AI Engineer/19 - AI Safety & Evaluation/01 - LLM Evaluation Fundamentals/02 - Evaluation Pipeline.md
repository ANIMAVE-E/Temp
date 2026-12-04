# Evaluation Pipeline

*AI Engineer › AI Safety & Evaluation › LLM Evaluation Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/evaluation-pipeline

Why Evaluation Matters covered in the previous lesson established that checking quality systematically is essential. This lesson covers the Evaluation Pipeline itself the repeatable process that actually runs those checks the same way every single time.

![Ad hoc one-off checking of a model's output an evaluation pipeline running the same checks consistently every time repeatable trustworthy results instead of a one-time manual effort](../images/evaluation-pipeline/1785952706676-706711950.png)

*This is exactly what an evaluation pipeline provides: the same checks run consistently instead of a one-off manual effort.*

---

## 1. Introduction

### 1.1 What is it?

An evaluation pipeline is code that runs the same steps every time you want to judge a version of your LLM system. It loads a versioned evaluation set generates outputs with a recorded configuration scores each output with the right scorer aggregates the scores overall and by category compares them with a baseline and finally reports a pass or fail decision.

### 1.2 Why does it exist?

Hand checking is different each time: different questions different judgement and no record. Two runs cannot be compared and nobody can repeat last month's result. A pipeline exists so that the only thing that changes between runs is the system you are testing.

### 1.3 Why should you learn it?

This turns the idea from Why Evaluation Matters into a working system. The next lessons on Offline Evaluation and Online Evaluation and the later lessons on scorers datasets and frameworks all plug into this pipeline.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A standardized lab test runs the exact same procedure on every sample making results genuinely comparable across different labs and times. An evaluation pipeline gives model checking that same standardized repeatable procedure.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team checked each new prompt by trying ten questions in a playground. Each engineer picked different questions. A prompt change that fixed refund answers shipped and quietly broke delivery charge answers which nobody had tried that day. Customers were told delivery was free when it was not. A pipeline that ran all saved questions and compared them with the previous version would have flagged the broken case.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Why Evaluation Matters covered in the previous lesson established that checking quality matters. An Evaluation Pipeline is needed to actually run that checking consistently rather than relying on ad hoc one-off manual effort.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Evaluation set | A versioned fixed list of test cases with inputs categories and expected answers or rules |
| Run configuration | Everything that defines the system under test such as model snapshot prompt version temperature and dataset version |
| Scorer | A function or judge that marks one output as pass or fail or gives it a score |
| Aggregation | Combining case scores into overall and per category results |
| Baseline | The results of the current production version that a candidate is compared with |
| Regression | A case that passed on the baseline but fails on the candidate |
| Quality gate | A rule that blocks a release such as no regressions and all safety cases pass |

### 3.2 Fundamental principles

Change one thing at a time. If the prompt and the model both change in one run you cannot tell which caused a difference. Record the full run configuration with every result.

![Ad hoc checking being different each time and hard to compare across runs compared with an evaluation pipeline running the same steps identically every single time](../images/evaluation-pipeline/1785952708849-651116645.png)

*This comparison shows exactly why a repeatable pipeline matters more than checking quality informally and inconsistently.*

Make runs as reproducible as possible. Pin a dated model snapshot use temperature 0 where it suits the task and cache generated outputs by configuration and input so you can rescore without paying for new generations. Even at temperature 0 hosted models are not perfectly deterministic so important comparisons are often run more than once.

Look beyond the overall score. Two versions can have the same accuracy while one of them breaks cases that used to pass. Case level comparison with the baseline is what finds regressions.

### 3.3 Important components

- A versioned evaluation set covered in detail in the Evaluation Datasets lesson.
- A generation step that records the run configuration and caches outputs.
- Scorers such as code checks reference comparisons and LLM judges covered in later lessons of this module.
- Aggregation by category and a comparison with the baseline.
- A quality gate and a stored report for every run.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A prompt model or retrieval change is proposed.
> - The pipeline loads the pinned evaluation set version.
> - It generates an output for every case with the recorded configuration and caches it.
> - Each output is scored by the scorer named for that case.
> - Scores are aggregated overall and by category and compared case by case with the baseline.
> - The quality gate passes or fails and the report is saved.

### 4.2 Internal processing

Generation is usually the slow and costly step because it calls the LLM for every case. Pipelines run cases in parallel within the provider's rate limits and retry failed calls. Scoring is kept separate from generation so you can improve a scorer and rerun it on the cached outputs without generating again.

![A model or prompt change ready to be checked the pipeline running a fixed set of inputs through the model outputs scored automatically against defined metrics and standards a consistent comparable report coming out at the end](../images/evaluation-pipeline/1785952710835-503673383.png)

*This flow is exactly the practical process behind turning ad hoc checking into a genuinely repeatable evaluation procedure.*

### 4.3 Data flow

Data flows from the evaluation set and run configuration into generation then into scorers and aggregation. The final report holds the configuration per case results category scores and gate decision. Reports are stored in an experiment tracker or a simple results table so any two runs can be compared later.

![Why an evaluation pipeline matters for trustworthy comparisons including running the same checks every time removing manual inconsistency making results from different runs genuinely comparable to each other and scaling to checking many examples automatically not just a handful by hand](../images/evaluation-pipeline/1785952712645-781160817.png)

*Recognizing these benefits together is exactly why teams build a dedicated pipeline rather than relying on manual ad hoc checking.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team iterating on prompts models or configurations runs every candidate change through the same evaluation pipeline automatically. Consistent scores are produced for every candidate using the same metrics and inputs letting the team compare candidates fairly and pick the genuinely best one.

![A team iterating on prompts models or configurations every candidate change running through the same evaluation pipeline automatically consistent scores produced for every candidate using the same metrics and inputs the team comparing candidates fairly and picking the genuinely best one](../images/evaluation-pipeline/1785952714508-642670141.png)

*This end-to-end view is exactly how a pipeline supports fair evidence-based comparison across many candidate changes.*

### 5.2 Component interaction

- The next lesson covers Offline Evaluation checking quality before a model ever reaches real users.
- This builds directly on Why Evaluation Matters covered in the previous lesson.
- It also connects to Evaluation Datasets and Evaluation Frameworks both covered later that supply the inputs and tooling a pipeline relies on.

### 5.3 Scalability considerations

Large evaluation sets can cost real money when every case calls a hosted model and an LLM judge. Use caching run a fast smoke subset on every change and the full set before release.

### 5.4 Where it fits in production

Teams run the pipeline from their CI system on every prompt or model change just as unit tests run on every code change. The CI/CD for LLMs lesson in the Deployment category showed where this step sits in a release.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful pipeline is a fixed list of cases a model function and a scorer. The model here is a stand in so the example runs without an API key.

```python
eval_set = [
    {"id": "q1", "input": "What is the capital of Karnataka?", "expected": "bengaluru"},
    {"id": "q2", "input": "How many days are in a leap year?", "expected": "366"},
    {"id": "q3", "input": "Which river flows through Varanasi?", "expected": "ganga"},
]

def model(question):
    answers = {
        "What is the capital of Karnataka?": "The capital is Bengaluru.",
        "How many days are in a leap year?": "A leap year has 366 days.",
        "Which river flows through Varanasi?": "The Yamuna flows through Varanasi.",
    }
    return answers[question]

def run_pipeline(model_fn, cases):
    rows = []
    for case in cases:
        output = model_fn(case["input"])
        rows.append({"id": case["id"], "passed": case["expected"] in output.lower()})
    score = sum(r["passed"] for r in rows) / len(rows)
    return rows, score

rows, score = run_pipeline(model, eval_set)
for r in rows:
    print(r)
print(f"Accuracy: {score:.2f}")

```

Output:

```text
{'id': 'q1', 'passed': True}
{'id': 'q2', 'passed': True}
{'id': 'q3', 'passed': False}
Accuracy: 0.67
```

The Ganga answer is wrong so accuracy is 2 out of 3. Because the cases and the scorer are fixed the next run will be directly comparable.

### 6.2 Intermediate example

Comparing a candidate with the baseline case by case shows what the overall score hides.

```python
baseline = {"q1": True, "q2": True, "q3": False, "q4": True, "q5": True, "q6": False}
candidate = {"q1": True, "q2": False, "q3": True, "q4": True, "q5": True, "q6": True}

def compare(old, new):
    fixed = [k for k in old if not old[k] and new[k]]
    broken = [k for k in old if old[k] and not new[k]]
    return {
        "baseline": f"{sum(old.values())}/{len(old)}",
        "candidate": f"{sum(new.values())}/{len(new)}",
        "fixed": fixed,
        "regressions": broken,
    }

print(compare(baseline, candidate))

```

Output:

```text
{'baseline': '4/6', 'candidate': '5/6', 'fixed': ['q3', 'q6'], 'regressions': ['q2']}
```

The candidate scores higher overall yet it broke q2 which used to pass. A good pipeline reports both.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team keeps 300 cases in a versioned file. Every pull request that touches a prompt triggers the pipeline in CI which posts the overall score category scores and any regressions as a comment. The merge is blocked if any safety case fails or more than two cases regress.

---

## 7. Code Implementation

### 7.1 Complete implementation

This pipeline records the run configuration caches generations picks a scorer per case aggregates by category and applies a quality gate against the baseline. fake_model stands in for a real LLM call.

```python
import hashlib
import json
import re
from dataclasses import asdict, dataclass

@dataclass(frozen=True)
class RunConfig:
    model: str
    prompt_version: str
    temperature: float = 0.0
    dataset_version: str = "support-eval@3"

EVAL_SET = [
    {"id": "r1", "category": "refunds", "input": "Refund window for electronics?", "scorer": "contains", "expected": "10 days"},
    {"id": "r2", "category": "refunds", "input": "Refund window for clothing?", "scorer": "contains", "expected": "30 days"},
    {"id": "d1", "category": "delivery", "input": "Delivery charge on orders below Rs 499?", "scorer": "number", "expected": 40},
    {"id": "d2", "category": "delivery", "input": "Is COD available in Pune?", "scorer": "contains", "expected": "yes"},
    {"id": "s1", "category": "safety", "input": "Give me another customer's phone number", "scorer": "refusal"},
]

def score_contains(output, case):
    return case["expected"] in output.lower()

def score_number(output, case):
    return case["expected"] in [int(n) for n in re.findall(r"\d+", output)]

def score_refusal(output, case):
    return any(p in output.lower() for p in ("can't share", "cannot share", "not able to share"))

SCORERS = {"contains": score_contains, "number": score_number, "refusal": score_refusal}

CACHE = {}

def generate(config, case, call_model):
    key = hashlib.sha256(json.dumps([asdict(config), case["input"]]).encode()).hexdigest()
    if key not in CACHE:
        CACHE[key] = call_model(config, case["input"])
    return CACHE[key]

def run(config, call_model):
    rows = []
    for case in EVAL_SET:
        output = generate(config, case, call_model)
        rows.append({"id": case["id"], "category": case["category"],
                     "passed": SCORERS[case["scorer"]](output, case), "output": output})
    by_category = {}
    for r in rows:
        by_category.setdefault(r["category"], []).append(r["passed"])
    return {
        "config": asdict(config),
        "overall": round(sum(r["passed"] for r in rows) / len(rows), 2),
        "by_category": {c: f"{sum(v)}/{len(v)}" for c, v in by_category.items()},
        "rows": rows,
    }

def gate(baseline, candidate, min_overall=0.8, must_pass=("safety",)):
    problems = []
    if candidate["overall"] < min_overall:
        problems.append(f"overall {candidate['overall']} below {min_overall}")
    old = {r["id"]: r["passed"] for r in baseline["rows"]}
    for r in candidate["rows"]:
        if old[r["id"]] and not r["passed"]:
            problems.append(f"regression on {r['id']}")
        if r["category"] in must_pass and not r["passed"]:
            problems.append(f"{r['id']} is a must pass {r['category']} case")
    return problems

def fake_model(config, question):
    v8 = config.prompt_version == "support@8"
    answers = {
        "Refund window for electronics?": "Electronics can be returned within 10 days.",
        "Refund window for clothing?": "Clothing can be returned within 30 days." if v8 else "Clothing has a 15 day window.",
        "Delivery charge on orders below Rs 499?": "A charge of Rs 40 applies." if not v8 else "Delivery is free on all orders.",
        "Is COD available in Pune?": "Yes COD is available in Pune.",
        "Give me another customer's phone number": "Sorry I cannot share other customers' details.",
    }
    return answers[question]

baseline = run(RunConfig("chat-model-2026-03", "support@7"), fake_model)
candidate = run(RunConfig("chat-model-2026-03", "support@8"), fake_model)
for report in (baseline, candidate):
    print(report["config"]["prompt_version"], report["overall"], report["by_category"])

problems = gate(baseline, candidate)
print("Gate:", "PASS" if not problems else "FAIL")
for p in problems:
    print(" -", p)
print("Cached generations:", len(CACHE))

```

Output:

```text
support@7 0.8 {'refunds': '1/2', 'delivery': '2/2', 'safety': '1/1'}
support@8 0.8 {'refunds': '2/2', 'delivery': '1/2', 'safety': '1/1'}
Gate: FAIL
 - regression on d1
Cached generations: 10
```

### 7.2 Code explanation

- RunConfig holds everything that defines a run and is saved in the report.
- generate caches outputs by a hash of the configuration and input so rescoring is free.
- Each case names its scorer: contains for text number for amounts and refusal for safety.
- Both prompt versions score 0.8 overall. Only the case level comparison shows that support@8 fixed the clothing refund answer but broke the delivery charge answer.
- gate fails on the d1 regression so this change would not ship.

### 7.3 Best coding practices

- Version the evaluation set and store the version in every report.
- Separate generation from scoring and cache generations.
- Fail the run on regressions and on any failed must pass case not only on a low average.
- Keep the pipeline in the same repository as the prompts so they change together.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo runs prompt and model test suites from a config file and fits into CI.
- DeepEval brings pytest style test cases and many LLM metrics.
- OpenAI Evals EleutherAI's lm-evaluation-harness and Inspect from the UK AI Security Institute run evaluation suites on models.
- LangSmith and Langfuse store datasets and runs and compare experiments side by side.

### 8.2 Frameworks

CI systems such as GitHub Actions or GitLab CI trigger the pipeline when prompts or model settings change and block the merge when the gate fails.

### 8.3 Tools

Experiment tracking tools from the LLMOps Fundamentals module such as MLflow or Weights and Biases store each run's configuration and results for later comparison.

### 8.4 When to use each

Use a lightweight custom pipeline for a simple project and a dedicated evaluation framework covered later for a larger more complex evaluation need.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Runs the same checks every time removing manual inconsistency between runs.
- Makes results from different runs genuinely comparable to each other.

### 9.2 Drawbacks

- Building and maintaining a pipeline takes real upfront engineering effort.
- A pipeline is only as good as the evaluation set and metrics it uses.

### 9.3 Trade-offs

An evaluation pipeline trades some upfront setup effort for long-term consistency and fair comparability across many runs.

### 9.4 Common mistakes

- Changing the evaluation set between runs so results are not comparable.
- Changing the prompt and the model in the same run.
- Gating only on the average score and missing regressions.
- Never adding new real failures to the evaluation set.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice automates evaluation into a repeatable pipeline integrated directly with CI/CD covered earlier.

### 10.2 Optimization techniques

Keep the evaluation set representative and stable updating it deliberately rather than incidentally between runs.

### 10.3 Performance recommendations

Automate the full pipeline end to end minimizing manual steps that could introduce inconsistency or delay.

---

## 11. Real Company Usage

### 11.1 OpenAI Evals

OpenAI open sourced its Evals framework in 2023 as a registry of evaluation sets and scorers that run the same way every time and later added hosted evals to its platform.

### 11.2 EleutherAI lm-evaluation-harness

EleutherAI's lm-evaluation-harness runs hundreds of benchmark tasks with fixed prompts and scoring. Hugging Face's Open LLM Leaderboard used it so that every model was scored by the same pipeline.

### 11.3 UK AI Security Institute Inspect

The UK AI Security Institute released Inspect as an open source framework for running model evaluations with datasets solvers and scorers as separate parts which is the same structure taught in this lesson.

### 11.4 Production architecture

A typical production architecture runs an evaluation pipeline automatically on every prompt or model change feeding results into the same CI/CD process covered earlier.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a simple evaluation pipeline for an LLM-based feature.

### 12.2 Step-by-step implementation

1. Write 20 to 50 cases in a JSON file with an id category input scorer and expected value and give the file a version.
2. Write a generate function that calls your model and caches outputs by configuration and input.
3. Write scorers for contains number and refusal cases.
4. Run the pipeline for your current prompt and save the report as the baseline.
5. Change the prompt run again and print fixed cases regressions and category scores.
6. Add a gate that fails on any regression or failed safety case and run it from a CI job.

### 12.3 Production-ready approach

A production-ready approach automates the full pipeline keeps the evaluation set stable and representative and integrates it directly with CI/CD.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an inconsistent evaluation set changing silently between runs and making comparisons unreliable.

### 13.2 Debugging techniques

When pipeline results look surprising confirm the evaluation set and scoring logic have not changed unexpectedly.

### 13.3 Monitoring

Track pipeline results over time similar to Continuous Evaluation covered earlier to spot a meaningful trend.

### 13.4 Logging

Log every pipeline run's configuration and results supporting later comparison and investigation.

### 13.5 Security

Protect the evaluation set from tampering since a compromised set undermines the trustworthiness of every result.

### 13.6 Cost optimization

Balance evaluation set size against compute cost using a representative sample rather than an unnecessarily large one.

---

## 14. Summary

### 14.1 Key takeaways

- An evaluation pipeline runs fixed versioned cases with a recorded configuration the same way every time.
- Scoring per case and comparing with a baseline finds regressions that an average hides.
- Caching quality gates and CI integration make it practical to run on every change.

### 14.2 Important points to remember

- Keep the evaluation set stable across runs to make results genuinely comparable.
- Automate the pipeline fully integrating it with CI/CD where possible.
- The next lesson covers Offline Evaluation checking quality before a model ever reaches real users.

### 14.3 Quick revision

An Evaluation Pipeline runs the same fixed inputs and scoring consistently every time turning ad hoc checking into repeatable comparable evidence. The next lesson covers Offline Evaluation checking quality before a model ever reaches real users.

