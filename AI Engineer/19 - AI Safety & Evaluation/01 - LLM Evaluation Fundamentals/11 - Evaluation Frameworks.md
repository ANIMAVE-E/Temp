# Evaluation Frameworks

*AI Engineer › AI Safety & Evaluation › LLM Evaluation Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/evaluation-frameworks

Evaluation Datasets covered in the previous lesson supply the consistent test cases an evaluation needs. This lesson covers Evaluation Frameworks the tooling that bundles ready-made metrics judges and reporting into one consistent toolkit instead of building every piece from scratch.

![Many separate metrics and judges each needing its own custom code an evaluation framework bundling them into one consistent toolkit instead faster more reliable evaluation setup without reinventing every piece yourself](../images/evaluation-frameworks/1785953544683-655370236.png)

*This is exactly what an evaluation framework provides: ready-made metrics and judges bundled together instead of reinventing each piece yourself.*

---

## 1. Introduction

### 1.1 What is it?

An Evaluation Framework is a toolkit that loads an evaluation dataset and runs your model or app on it. It scores every output with ready-made metrics and judge integrations and produces a report. Most frameworks can also fail a CI build when a score drops below a threshold.

Several open source frameworks are widely used. They overlap but each has a sweet spot.

| Framework | Made by | Best for |
|---|---|---|
| lm-evaluation-harness | EleutherAI | Running standard academic benchmarks on base and open models from the command line |
| OpenAI Evals | OpenAI | A registry of reference-based and model graded evals defined in YAML and Python |
| Inspect | UK AI Security Institute | Agent and safety evaluations built from tasks and solvers and scorers |
| promptfoo | promptfoo (open source) | Prompt and app regression tests in CI using a YAML config with assertions |
| DeepEval | Confident AI | Pytest style unit tests for LLM apps with metrics such as G-Eval and faithfulness |
| Ragas | Ragas (open source) | RAG specific metrics such as faithfulness and context precision and context recall |
| LangSmith / Langfuse / MLflow | LangChain / Langfuse / Databricks | Datasets plus experiment tracking so runs on different versions can be compared side by side |

### 1.2 Why does it exist?

Writing custom scoring scripts from scratch is slow error-prone and needs constant maintenance. Evaluation Frameworks exist to provide tested reusable metrics and judges ready to use immediately.

### 1.3 Why should you learn it?

This closes the LLM Evaluation Fundamentals module. It turns the Evaluation Pipeline and Evaluation Datasets covered earlier into something you can run on every change. Picking the right framework early saves weeks of writing and debugging your own scoring code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A carpenter uses a well-made toolbox rather than forging every individual tool by hand for each project. An evaluation framework gives a team that same ready-made toolbox instead of building every metric and judge from scratch each time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team spent weeks writing and debugging their own custom scoring scripts for several different metrics only to find subtle bugs later that had been quietly skewing their results. Adopting an evaluation framework with tested reusable implementations removed that risk and saved significant time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Evaluation Datasets covered in the previous lesson supply the test cases. Evaluation Frameworks are needed to actually run and score against them efficiently without reinventing tested metrics and judges from scratch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Metric library | A collection of ready-made tested scoring implementations |
| Assertion | A pass or fail rule on one output such as contains a word or matches a JSON schema |
| Judge integration | Built-in support for using an LLM as a reference-free evaluator |
| Threshold gate | A minimum score below which the run fails which lets evaluation block a bad change in CI |
| Evaluation report | A structured summary per metric and per category that a framework produces automatically |

### 3.2 Fundamental principles

Writing custom scoring scripts from scratch is slow error-prone and needs constant maintenance. Using an evaluation framework provides tested reusable metrics and judges ready to use.

![Writing custom scoring scripts from scratch being slow error-prone and needing constant maintenance compared with using an evaluation framework providing tested reusable metrics and judges ready to use](../images/evaluation-frameworks/1785953548251-627918900.png)

*This comparison shows exactly why an evaluation framework saves real time and risk compared to building every metric from scratch.*

### 3.3 Important components

- A dataset loader that reads the cases from files or a hosted dataset.
- A runner that calls the model or the full app for each case often in parallel with caching and retries.
- The metric library and judge integrations for reference-based and reference-free scoring.
- Reporting and threshold gates that produce a summary and an exit code for CI.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A team needs to evaluate a model against several different metrics.
> - An evaluation framework provides ready-made metrics and judge integrations.
> - The team configures the framework with their own dataset and criteria.
> - Consistent reliable evaluation results come out with far less custom code written.

### 4.2 Internal processing

A team needs several metrics the framework provides ready-made implementations the team configures it with their dataset and criteria and consistent results come out with far less custom code.

![A team needing to evaluate a model against several different metrics an evaluation framework providing ready-made metrics and judge integrations the team configuring the framework with their own dataset and criteria consistent reliable evaluation results coming out with far less custom code written](../images/evaluation-frameworks/1785953550471-519029917.png)

*This flow is exactly the practical process behind using a framework to evaluate efficiently without reinventing every piece.*

### 4.3 Data flow

Evaluation Frameworks matter for efficient reliable evaluation because they save significant time versus building every metric and judge from scratch provide tested trustworthy implementations rather than custom error-prone code and make it easy to add a new metric or compare multiple approaches.

![Why evaluation frameworks matter for efficient reliable evaluation including saving significant time versus building every metric and judge from scratch providing tested trustworthy implementations rather than custom error-prone code and making it easy to add a new metric or compare multiple approaches](../images/evaluation-frameworks/1785953552589-802975167.png)

*Recognizing these benefits together is exactly why evaluation frameworks became the standard tool for running systematic checks.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team building an Evaluation Pipeline covered earlier relies on an evaluation framework to supply ready-made metrics judges and reporting tools. The team configures the framework with their evaluation dataset covered earlier producing reliable consistent evaluation reports with minimal custom code.

![A team building an Evaluation Pipeline covered earlier an evaluation framework supplying ready-made metrics judges and reporting tools the team configuring the framework with their evaluation dataset covered earlier reliable consistent evaluation reports produced with minimal custom code](../images/evaluation-frameworks/1785953554467-784200848.png)

*This end-to-end view is exactly how an evaluation framework ties the pipeline and dataset together into an efficient reliable system.*

### 5.2 Component interaction

- The next module covers Response Quality Evaluation which judges specific qualities such as correctness and relevance.
- This ties together the Evaluation Pipeline and Evaluation Datasets covered earlier in this module.
- It connects to the Evaluate library in the Hugging Face Ecosystem which supplies many standard metrics, and to CI/CD for LLMs in Deployment and LLMOps.

### 5.3 Scalability considerations

A mature evaluation framework can run many metrics in parallel across a large dataset supporting evaluation at real production scale efficiently.

### 5.4 Where it fits in production

An evaluation framework becomes the backbone of a production evaluation pipeline. It runs inside CI/CD for LLMs covered earlier in Deployment and LLMOps on every prompt or model change.

---

## 6. Examples

### 6.1 Beginner example

A student fine-tunes a small open model and wants its scores on HellaSwag and GSM8K. Instead of writing scoring code they run lm-evaluation-harness with one command and get numbers that are comparable with published results.

### 6.2 Intermediate example

A team configures promptfoo with 80 test cases for their support bot. Each case has a contains assertion for the required fact and an llm-rubric assertion for tone. The same config runs two prompt versions side by side and shows which cases each one fails.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company adopts one framework across all its LLM projects. Every repository has an eval config and a CI job that runs it on each pull request. Results go to a shared dashboard so a regression in any team's bot shows up the same day. Teams stop maintaining separate and slightly different scoring scripts.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below is a small framework with the core features real ones have. It has pluggable metrics and per category reports and a threshold gate that exits with code 1 so CI can block the change.

```python
import sys
from collections import defaultdict


def exact_match(output, case):
    return float(output.strip().lower() == case["expected"].strip().lower())


def contains_expected(output, case):
    return float(case["expected"].lower() in output.lower())


def short_enough(output, case):
    return float(len(output.split()) <= case.get("max_words", 50))


class EvalSuite:
    def __init__(self, thresholds):
        self.metrics = {}
        self.thresholds = thresholds

    def metric(self, name, fn):
        self.metrics[name] = fn
        return self

    def run(self, model_fn, dataset):
        totals = defaultdict(list)
        by_category = defaultdict(lambda: defaultdict(list))
        for case in dataset:
            output = model_fn(case["input"])
            for name, fn in self.metrics.items():
                value = fn(output, case)
                totals[name].append(value)
                by_category[case["category"]][name].append(value)
        report = {name: round(sum(v) / len(v), 2) for name, v in totals.items()}
        per_category = {
            cat: {name: round(sum(v) / len(v), 2) for name, v in metrics.items()}
            for cat, metrics in by_category.items()
        }
        failed = [n for n, t in self.thresholds.items() if report[n] < t]
        return report, per_category, failed


if __name__ == "__main__":
    dataset = [
        {"input": "Capital of India?", "expected": "New Delhi", "category": "geo"},
        {"input": "Capital of Japan?", "expected": "Tokyo", "category": "geo"},
        {"input": "2 + 2?", "expected": "4", "category": "math"},
        {"input": "10 / 4?", "expected": "2.5", "category": "math"},
    ]
    answers = {
        "Capital of India?": "New Delhi",
        "Capital of Japan?": "The capital of Japan is Tokyo.",
        "2 + 2?": "4",
        "10 / 4?": "2",
    }

    suite = (
        EvalSuite(thresholds={"contains_expected": 0.9})
        .metric("exact_match", exact_match)
        .metric("contains_expected", contains_expected)
        .metric("short_enough", short_enough)
    )
    report, per_category, failed = suite.run(answers.get, dataset)
    print("overall:", report)
    print("per category:", per_category)
    print("failed thresholds:", failed)
    sys.exit(1 if failed else 0)
```

Output (the process exits with code 1 because contains_expected is below 0.9):

```text
overall: {'exact_match': 0.5, 'contains_expected': 0.75, 'short_enough': 1.0}
per category: {'geo': {'exact_match': 0.5, 'contains_expected': 1.0, 'short_enough': 1.0}, 'math': {'exact_match': 0.5, 'contains_expected': 0.5, 'short_enough': 1.0}}
failed thresholds: ['contains_expected']
```

Real frameworks express the same idea as configuration. Here is a promptfoo config with one reference-based assertion and one judge based assertion. Change the provider line to the model you use.

```yaml
description: Support bot regression suite
prompts:
  - file://prompts/support_v2.txt
providers:
  - openai:gpt-4.1-mini
tests:
  - vars:
      question: What is the late fee for a missed EMI?
    assert:
      - type: icontains
        value: "500"
      - type: llm-rubric
        value: Replies politely and does not invent any extra fees
```

And lm-evaluation-harness runs a public benchmark on a Hugging Face model in one command:

```bash
pip install lm-eval
lm_eval --model hf --model_args pretrained=EleutherAI/pythia-160m --tasks hellaswag,gsm8k --batch_size 8
```

### 7.2 Code explanation

- metric registers any scoring function. Each one receives the output and the whole case so it can read expected answers or limits.
- run scores every case with every metric and keeps per category lists so a weak category is not hidden by a good average.
- thresholds turn the report into a pass or fail decision and sys.exit(1) makes CI stop the change.
- contains_expected shows why you must know how a metric works. It would also pass 14 for an expected answer of 4.

### 7.3 Best coding practices

- Reuse a tested existing metric before writing a custom one.
- Read how each built-in metric is computed before trusting it for a decision.
- Report per category scores and not only one average.
- Pin the framework and judge model versions so scores stay comparable over time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- lm-evaluation-harness and lighteval for standard benchmarks on open models.
- promptfoo and DeepEval and OpenAI Evals for testing prompts and LLM apps.
- Ragas for RAG pipelines and Inspect for agent and safety evaluations.
- The Evaluate library covered earlier in the Hugging Face Ecosystem as a foundation of standard metrics.

### 8.2 Frameworks

LangSmith and Langfuse and MLflow combine datasets with experiment tracking. Each evaluation run is stored with its prompt and model version so runs can be compared side by side. This connects to Experiment Tracking covered earlier in Production Machine Learning.

### 8.3 Tools

Evaluation Datasets covered in the previous lesson are the standard input a framework like this consumes.

### 8.4 When to use each

Use a small custom script like the one above for a quick prototype. Use lm-evaluation-harness for public benchmarks and promptfoo or DeepEval for app regression tests in CI. Add Ragas when the app is a RAG system and Inspect when you evaluate agents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Saves significant time versus building every metric and judge from scratch.
- Provides tested trustworthy implementations rather than custom error-prone code.

### 9.2 Drawbacks

- A framework's built-in metric may not perfectly fit every unique specialized need.
- Learning a new framework's conventions takes some initial time investment.

### 9.3 Trade-offs

An evaluation framework trades some flexibility for genuine reliability and significant time saved compared to custom scoring code.

### 9.4 Common mistakes

- Writing a custom metric when a tested built-in one already covers the same need.
- Adopting a framework without understanding exactly how its built-in metrics are calculated.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice adopts a shared evaluation framework across a team or company giving every project the same reliable tested metrics.

### 10.2 Optimization techniques

Combine reference-based and reference-free metrics within the same framework run for a fuller picture of quality.

### 10.3 Performance recommendations

Understand exactly how a framework's built-in metric is calculated before relying on its score for an important decision.

---

## 11. Real Company Usage

### 11.1 Hugging Face

The Hugging Face Open LLM Leaderboard ran its scores with EleutherAI's lm-evaluation-harness so every model was measured with the same tasks and settings.

### 11.2 UK AI Security Institute

The UK AI Security Institute built Inspect and released it as open source. It uses Inspect for its own evaluations of frontier models.

### 11.3 OpenAI

OpenAI open sourced its Evals framework and registry so users could contribute evals and run them on OpenAI models.

### 11.4 EleutherAI

EleutherAI maintains lm-evaluation-harness which many open model releases use to report benchmark numbers.

### 11.5 Ragas community

Ragas is an open source project used by many RAG teams. Its faithfulness and context metrics are also integrated into tools such as LangSmith and Langfuse.

### 11.6 Production architecture

A typical production architecture keeps one shared framework and an eval config in each repository. CI runs it on every change with threshold gates and results flow to a tracking tool for comparison.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out adopting an evaluation framework for a multi-metric evaluation need.

### 12.2 Step-by-step implementation

1. List the metrics your project actually needs both reference-based and reference-free.
2. Choose or build a small framework registering each metric consistently.
3. Run the framework against your evaluation dataset covered in the previous lesson.
4. Review the resulting report and describe how you would extend it with a new metric.

### 12.3 Production-ready approach

A production-ready approach standardizes on a shared framework integrates it with CI/CD and keeps its metrics well understood across the team.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is misunderstanding exactly how a framework's built-in metric is calculated leading to a misinterpreted result.

### 13.2 Debugging techniques

When a framework's result looks surprising review its metric implementation directly rather than assuming it works exactly as expected.

### 13.3 Monitoring

Track framework-produced results over time similar to Continuous Evaluation covered earlier for a meaningful trend.

### 13.4 Logging

Log the exact framework version and configuration used for every evaluation run supporting later comparison.

### 13.5 Security

Only use a trusted well-maintained evaluation framework since a flawed metric implementation can silently mislead important decisions.

### 13.6 Cost optimization

Adopting a shared framework across a team avoids duplicated effort building and maintaining separate custom scoring code.

---

## 14. Summary

### 14.1 Key takeaways

- An Evaluation Framework bundles ready-made metrics judges and reporting into one toolkit.
- It saves significant time and reduces error compared to building every piece from scratch.
- It ties together the Evaluation Pipeline and Evaluation Datasets both covered earlier into a practical system.

### 14.2 Important points to remember

- Prefer a tested built-in metric over writing custom scoring code.
- Understand exactly how a framework's metric is calculated before trusting its result.
- The next module covers Response Quality Evaluation judging specific qualities like correctness and relevance.

### 14.3 Quick revision

An Evaluation Framework bundles ready-made tested metrics judges and reporting into one consistent toolkit saving significant time over building every evaluation piece from scratch. This completes the LLM Evaluation Fundamentals module. The next module covers Response Quality Evaluation judging specific qualities like correctness and relevance.

