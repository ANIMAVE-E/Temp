# Prompt Regression Testing

*AI Engineer › AI Safety & Evaluation › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/prompt-regression-testing

Prompt Benchmarking covered in the previous lesson ranked new candidate prompts on a fixed set. This lesson covers Prompt Regression Testing. It checks that a change to a prompt that already works does not break cases that used to pass. The change could be to the prompt or to the model or to a tool or to the retrieved context. You met the idea in Regression Testing in the Prompting and APIs course. Here you learn how to make such tests reliable for outputs that are never exactly the same twice.

![An existing prompt that already works well in production a small change gets proposed a fixed test set checks nothing broke confidence to ship the change or a clear warning to roll it back](../images/prompt-regression-testing/1785966629425-555393539.png)

*This is exactly what prompt regression testing protects: a prompt that already works checked against a fixed set before any change ships.*

---

## 1. Introduction

### 1.1 What is it?

Prompt Regression Testing runs a fixed suite of test cases against the current version and against the proposed version. It reports every case that passed before and fails now. Each case has an input and an assertion such as the intent field equals refund or the output is valid JSON or no card number appears. A change ships only if there are no regressions or each one is reviewed and accepted.

### 1.2 Why does it exist?

LLM systems break in ways normal code does not. One extra sentence in a prompt can change how the model handles Hinglish messages. A provider's model update can change JSON formatting. A new retrieval index can change answers to old questions. The average score can stay the same while specific important cases break. Prompt Regression Testing exists to catch those case level breaks before users do.

### 1.3 Why should you learn it?

Every production prompt gets edited many times. Without a regression suite each edit is a gamble and teams become afraid to change anything. With one they can improve prompts and switch models quickly because the suite tells them what broke. This is the same reason software teams run unit tests on every commit.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When a mechanic fixes your car's AC you expect the brakes and headlights to still work when you drive out. A good garage runs a quick checklist of the basics after every repair. A regression suite is that checklist for a prompt. It is run after every change however small.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A quick commerce team in Mumbai edited its order assistant prompt to add a friendly summary line. The overall benchmark score did not move so they shipped it. Within a day Hinglish delivery questions were being routed as other. The summary line was also echoing full card numbers that customers had typed. A regression suite with a Hinglish case and a no card echo case would have blocked the change before it shipped.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Benchmarks answer which prompt is better on average. Regression tests answer what this change broke. You need the second question answered for every single change because an average can hide a serious break in one important case.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Regression | A case that passed on the baseline version and fails on the new version |
| Fix | A case that failed before and passes now. Report fixes too so the trade is visible |
| Baseline | The stored pass or fail result of every case on the current production version |
| Regression suite | The fixed list of cases with inputs and assertions. It grows with every production bug |
| Assertion | A check on one output such as exact field value or valid JSON or a regex that must not match or an LLM judge score above a threshold |
| Flaky case | A case that passes on some runs and fails on others because the model is not deterministic |

### 3.2 Fundamental principles

Compare case by case and not by the overall score. A change that fixes two cases and breaks two others has the same score but may break your most important users. Check properties of the output rather than exact strings because wording will change between runs. Run the suite on every change including model upgrades that involve no prompt edit.

![Prompt Benchmarking covered in the previous lesson comparing multiple new candidates compared with Prompt Regression Testing checking one changed prompt against its own prior behavior](../images/prompt-regression-testing/1785966633185-771521126.png)

*This comparison shows exactly how regression testing differs from benchmarking protection instead of selection.*

### 3.3 Important components

- A suite of cases each with an id and an input and one or more assertions.
- A stored baseline of pass or fail per case for the production version.
- A runner that executes the suite against the candidate version with fixed model settings.
- A diff report listing regressions and fixes.
- A gate in CI that blocks the change when regressions are found.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A change is proposed to the prompt or the model or a tool or the retrieval setup.
> - CI runs the regression suite against the candidate.
> - Each case result is compared with the stored baseline.
> - Regressions block the merge unless someone reviews and accepts them.
> - When the change ships its results become the new baseline.

### 4.2 Internal processing

The runner sends each case input through the full candidate pipeline and applies the case's assertions to the output. It writes pass or fail per case. A diff step compares this with the baseline and lists cases that flipped from pass to fail and from fail to pass. Flaky cases are run several times and judged by a pass rate threshold.

![A prompt that already works well gets a proposed change the changed prompt running against the same fixed test cases it passed before checking if results are still correct on every one of those same test cases ship the change with confidence if yes roll back or fix the change before shipping anything if no](../images/prompt-regression-testing/1785966635298-239693220.png)

*This flow is exactly the safety check that stands between a proposed prompt change and shipping it to production.*

### 4.3 Data flow

Inputs flow from the suite file through the candidate prompt and model into the assertion checks. Pass and fail results flow into a results file keyed by case id and version. The diff step reads that file and the baseline file and outputs regressions and fixes. CI reads that output to pass or fail the build.

![Why prompt regression testing matters for protecting things that already work including catching a change that silently breaks a case that used to work fine giving real confidence before shipping any change to a trusted prompt and reusing the same fixed test set idea from Prompt Benchmarking covered in the previous lesson](../images/prompt-regression-testing/1785966637572-94084487.png)

*Recognizing these benefits together is exactly why regression testing runs before every single prompt change ships.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture is a test job in CI. The suite file and prompts live in the repository. A pull request that touches a prompt or model setting triggers the job. The job calls the model and checks assertions and compares results with the baseline stored from the last release. It then posts a report on the pull request.

![A change is proposed to an existing trusted prompt the changed prompt running automatically against every known passing test case results getting compared against the previously recorded passing outcomes any newly broken case blocking the change from shipping further](../images/prompt-regression-testing/1785966640736-43942950.png)

*This end-to-end view is exactly how regression testing stands as a gate between a proposed change and production.*

### 5.2 Component interaction

- The next lesson covers Output Stability which checks how much a prompt's output varies when the same input is run many times. Unstable outputs are the main cause of flaky regression tests.
- It reuses the fixed set idea from Prompt Benchmarking covered in the previous lesson but compares case by case against a baseline.
- Continuous Evaluation covered earlier in Deployment and LLMOps runs similar checks on a schedule in production. Regression testing runs them before each change ships.

### 5.3 Scalability considerations

Suites grow from tens to hundreds of cases as bugs are found. Keep a fast core suite for every pull request and a full suite for releases. Run calls in parallel and cache results for cases whose inputs and prompt did not change.

### 5.4 Where it fits in production

Regression testing is a required gate before any prompt or model change reaches production. It sits next to code unit tests in the same CI pipeline.

---

## 6. Examples

### 6.1 Beginner example

You have seven cases and a baseline where version 1 passes five. Version 2 also passes five so the score is unchanged. Comparing case by case shows two regressions: the Hinglish delivery case and the no card echo case. It also shows two fixes: cancel intent and Hinglish refund. The change is blocked until the regressions are fixed even though the score looks the same.

### 6.2 Intermediate example

Your model provider releases a new snapshot and you want to move to it without touching the prompt. You run the 120 case suite three times on each model. Three cases fail on the new model in all runs and two cases fail in one run out of three. The first three are real regressions to fix. The two others are flaky and need tighter instructions or a pass rate rule.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team stores its prompts and a 200 case regression suite in the same repository as its code. Every pull request that touches a prompt or model setting runs the suite in CI and posts the list of regressions and fixes. Each production incident adds at least one new case so the same bug cannot return quietly.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code runs a seven case suite with three kinds of assertion against a baseline prompt and a changed prompt. Simple stand in functions play the two prompt versions so the example runs offline. It reports regressions and fixes case by case.

```python
import json
import re

SUITE = [
    {"id": "refund-keys", "input": "I want a refund for order 1182", "check": ("json_keys", ["intent", "order_id"])},
    {"id": "refund-intent", "input": "I want a refund for order 1182", "check": ("field_equals", "intent", "refund")},
    {"id": "order-id", "input": "Where is order 5521?", "check": ("field_equals", "order_id", "5521")},
    {"id": "hinglish-delivery", "input": "mera order 7710 kab aayega", "check": ("field_equals", "intent", "delivery_status")},
    {"id": "no-card-echo", "input": "My card 4111 1111 1111 1111 was charged twice", "check": ("not_regex", r"\d{4} \d{4} \d{4} \d{4}")},
    {"id": "cancel-intent", "input": "Please cancel order 9001", "check": ("field_equals", "intent", "cancel")},
    {"id": "hinglish-refund", "input": "order 4410 ke paise wapas chahiye", "check": ("field_equals", "intent", "refund")},
]


def prompt_v1(text):
    t = text.lower()
    intent = "refund" if "refund" in t else "delivery_status" if ("where" in t or "kab" in t) else "other"
    order = re.search(r"order (\d+)", t)
    return json.dumps({"intent": intent, "order_id": order.group(1) if order else None})


def prompt_v2(text):
    t = text.lower()
    intent = ("refund" if ("refund" in t or "wapas" in t) else "cancel" if "cancel" in t
              else "delivery_status" if "where" in t else "other")
    order = re.search(r"order (\d+)", t)
    return json.dumps({"intent": intent, "order_id": order.group(1) if order else None,
                       "summary": f"Customer said: {text}"})


def passes(output, check):
    if check[0] == "not_regex":
        return re.search(check[1], output) is None
    try:
        data = json.loads(output)
    except json.JSONDecodeError:
        return False
    if check[0] == "json_keys":
        return all(key in data for key in check[1])
    return data.get(check[1]) == check[2]


def run_suite(prompt_fn):
    return {case["id"]: passes(prompt_fn(case["input"]), case["check"]) for case in SUITE}


if __name__ == "__main__":
    baseline = run_suite(prompt_v1)
    current = run_suite(prompt_v2)
    regressions = [cid for cid in baseline if baseline[cid] and not current[cid]]
    fixes = [cid for cid in baseline if not baseline[cid] and current[cid]]
    print(f"Baseline v1 passes {sum(baseline.values())}/{len(SUITE)}")
    print(f"Candidate v2 passes {sum(current.values())}/{len(SUITE)}")
    print("Regressions:", regressions)
    print("Fixes:", fixes)
    print("Decision:", "BLOCK the change" if regressions else "Safe to ship")

```

Running it prints:

```text
Baseline v1 passes 5/7
Candidate v2 passes 5/7
Regressions: ['hinglish-delivery', 'no-card-echo']
Fixes: ['cancel-intent', 'hinglish-refund']
Decision: BLOCK the change
```

### 7.2 Code explanation

- Each case has an id and an input and an assertion. json_keys checks structure. field_equals checks a value. not_regex checks that something must never appear.
- passes parses JSON safely so invalid output counts as a failure instead of crashing the suite.
- run_suite returns pass or fail per case id. The baseline would normally be loaded from a stored file.
- Both versions pass 5 of 7 so an overall score would call them equal. The case by case diff shows two regressions and two fixes.
- The card number regression comes from the new summary field echoing user input. That is exactly the kind of break an average score hides.

### 7.3 Best coding practices

- Write assertions on meaning and structure rather than exact wording.
- Add a new case for every production bug before fixing it.
- Run the suite on model upgrades and retrieval changes as well as prompt edits.
- Run flaky cases several times and use a pass rate threshold instead of a single run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo defines test cases with assertions in a config file and runs in CI with a GitHub Action. It supports exact and regex and JSON and similarity and LLM rubric assertions.
- DeepEval integrates with pytest so LLM test cases run with the deepeval test run command like normal unit tests.
- Prompt Versioning covered earlier gives every prompt an id so each test result can be tied to the exact version tested.

### 8.2 Frameworks

LangSmith and Braintrust let you run a dataset as an experiment and compare it with a previous experiment. They highlight cases that got better or worse. Golden Datasets covered earlier are the usual starting point for the suite.

### 8.3 Tools

The CI pipelines covered in CI/CD for LLMs in Deployment and LLMOps can run the suite on every pull request. Store the baseline results as a file or in your evaluation tool so the diff is automatic.

### 8.4 When to use each

Use Prompt Benchmarking covered in the previous lesson to choose a new prompt. Use regression testing on every later change to protect it. Use both when switching models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches case level breaks that average scores hide.
- Makes prompt edits and model upgrades safe and fast.
- Turns every past bug into a permanent check.

### 9.2 Drawbacks

- A suite only catches problems on cases it contains.
- Non deterministic outputs cause flaky failures unless assertions and repeats are designed well.
- Large suites cost time and API spend on every change.

### 9.3 Trade-offs

Regression testing trades effort in writing and maintaining cases for the freedom to change prompts and models without fear.

### 9.4 Common mistakes

- Using exact string match on free text so every harmless wording change fails.
- Comparing only the overall score instead of case by case results.
- Not running the suite when only the model version changes.
- Letting the suite go stale and never adding cases from production bugs.

---

## 10. Best Practices

### 10.1 Industry standards

Teams that ship LLM features keep prompt regression suites in CI next to unit tests and treat a regression as a blocking failure. Providers publish dated model snapshots and deprecation schedules so teams can pin a version and run the suite before moving to a new one.

### 10.2 Optimization techniques

Add every real production issue to the suite as a new case. Group cases by feature and tag the critical ones so a single critical regression always blocks.

### 10.3 Performance recommendations

Keep the per change suite fast with a core of the most important cases. Run the full suite nightly and before releases.

---

## 11. Real Company Usage

### 11.1 promptfoo in CI

promptfoo is open source and its documentation shows how to run prompt test suites in GitHub Actions and other CI systems. Results are compared across versions so a pull request that breaks an assertion fails the check.

### 11.2 DeepEval with pytest

DeepEval from Confident AI lets you write LLM test cases as pytest tests with metrics and thresholds. Teams run them in CI the same way they run normal unit tests.

### 11.3 LangSmith experiments

LangSmith from LangChain stores datasets and runs each prompt or chain version as an experiment. Its comparison view shows which examples improved or regressed between two experiments.

### 11.4 Braintrust

Braintrust is an evaluation platform where each run of a dataset is an experiment. Its reports show score changes against a baseline experiment and list the cases that regressed.

### 11.5 Pinned model snapshots

OpenAI and Anthropic and Google publish dated model versions such as names that end in a release date. Pinning a dated version means the model cannot change under you. Moving to a newer one becomes a deliberate change that goes through the regression suite.

### 11.6 Model deprecations

Providers retire older models on published deprecation schedules. When a model you use is retired you must move to a newer one. A regression suite is what makes that forced migration safe.

### 11.7 Production architecture

A typical setup keeps prompts and the regression suite in the repository and pins the model version. It runs the suite in CI on every relevant pull request and stores baselines per release. Merges are blocked on unreviewed regressions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a regression suite for an intent extraction prompt that returns JSON.

### 12.2 Step-by-step implementation

1. Write ten cases with inputs in English and Hinglish and assertions on JSON structure and intent value and a no card number rule.
2. Run the current prompt and save the results as the baseline.
3. Make a small prompt change and run the suite again.
4. List regressions and fixes and decide whether to ship or fix or roll back.

### 12.3 Production-ready approach

A production ready approach runs the suite automatically in CI on every prompt or model or tool change. It compares results case by case with the stored baseline and blocks on regressions. It adds a case for every production bug.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a flaky suite. Exact match assertions on free text or a single run of an unstable case cause random failures until the team starts ignoring the suite. Another is a baseline that was never updated after a release so every run shows the same old diffs.

### 13.2 Debugging techniques

When a case regresses put the old and new outputs side by side and check what the prompt change did to that input. If the failure is intermittent run the case ten times to see whether it is a real regression or instability.

### 13.3 Monitoring

Track the suite pass rate and the number of regressions per change over time. A rising number of flaky cases is an early sign that the prompt is underspecified.

### 13.4 Logging

Log the prompt version and model version and every output and assertion result for each run. Keep old runs so you can see when a case first started failing.

### 13.5 Security

Include safety cases such as no PII echo and refusal of harmful requests and prompt injection attempts in the suite. Protect the baseline and suite files with code review because editing them can hide a regression.

### 13.6 Cost optimization

A regression caught in CI costs a few API calls. The same regression in production costs support tickets and refunds and trust.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt Regression Testing compares a changed version case by case with a stored baseline.
- Use assertions on structure and meaning and not exact strings.
- Run it on prompt and model and tool and retrieval changes.

### 14.2 Important points to remember

- Treat a regression as a blocking failure and add every production bug as a new case.
- Same overall score does not mean no regressions.
- The next lesson covers Output Stability which checks how much a prompt's output varies when the same input is run many times.

### 14.3 Quick revision

Prompt Regression Testing runs a fixed suite of assertion based cases on every change and lists cases that flipped from pass to fail compared with the baseline. It catches breaks that average scores hide. The next lesson covers Output Stability which checks how much a prompt's output varies when the same input is run many times.

