# How to Evaluate Fine-Tuned Models

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/how-to-evaluate-fine-tuned-models

The previous lesson covered reducing hallucinations. Every technique there only matters if you can prove it worked. This lesson answers the interview question how would you evaluate a fine-tuned model? It covers what to measure and what to compare against and how to tell a real gain from noise and how to turn results into a ship or block decision.

![A fine-tuned model candidate run through a full evaluation suite leading to a decision to ship iterate or reject](../images/how-to-evaluate-fine-tuned-models/1785876267780-642421296.png)

*This is exactly the process this lesson covers: running a fine-tuned model through a full evaluation suite before deciding whether it is ready.*

---

## 1. Introduction

### 1.1 What is it?

Evaluating a fine-tuned model means comparing it with clear baselines on a held out test set that reflects real usage. It covers task quality and general capability and safety and hallucination and cost. The comparison includes slice level results and confidence intervals. Thresholds are agreed before you look at the numbers.

### 1.2 Why does it exist?

Training loss and validation loss only tell you the model fits text like its training data. They do not tell you whether answers are correct or safe or better than what you already have. Fine-tuning can also quietly damage skills you did not train such as following instructions or answering general questions. This is called catastrophic forgetting. A separate evaluation step catches these problems before users do.

### 1.3 Why should you learn it?

Evaluation is where most fine-tuning projects succeed or fail in practice. Interviewers expect you to mention baselines and a leak free test set and task metrics plus LLM-as-judge plus human review and regression checks and statistical significance. Teams that skip these steps often ship models that looked better on a handful of hand picked prompts.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A coaching institute in Kota does not judge a new teaching method by how confident students feel. It gives the old batch and the new batch the same unseen mock test and compares scores subject by subject. If physics improves but chemistry falls the method is not simply better. Model evaluation works the same way: same unseen test and a fair baseline and results per slice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech support team fine-tuned a model and the overall accuracy rose from 74.5 to 82 percent on 200 test questions. The product manager wants to ship today. But the refunds category quietly got worse and 200 questions may be too few to trust a 7.5 point gain. The team needs a process that catches this before the rollout.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> BLEU and ROUGE and BERTScore and exact match and benchmark evaluation and hallucination evaluation and safety evaluation were each covered in the Evaluation module. This lesson shows how to combine them into one evaluation plan and one decision.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Evaluation suite | The fixed set of test data and metrics and checks used for every model version |
| Baseline | What the new model must beat: the base model with a good prompt and the current production model and sometimes a hosted API |
| Held out test set | Examples never used in training or tuning and deduplicated against training data |
| Slice | A subset of the test set such as one intent or language or customer type |
| LLM-as-judge | Using a strong model with a rubric to grade or compare answers |
| Confidence interval | A range that shows how much a measured gain could move with a different sample of test questions |
| Ship gate | Thresholds agreed in advance that decide ship or block |

### 3.2 Fundamental principles

A single metric can hide real problems. Three ideas keep evaluation honest. Compare against baselines on the same test set. Measure several dimensions because a gain in one can come with a loss in another. Check whether a difference is larger than the noise from a small test set.

| Dimension | What to measure | Typical tools |
|---|---|---|
| Task quality | Exact match or F1 for extraction and labels. Rubric scores or pairwise wins for open answers | Custom scripts and LLM-as-judge |
| General capability | Instruction following and knowledge before and after fine-tuning | lm-evaluation-harness tasks such as IFEval and MMLU |
| Hallucination and faithfulness | Unsupported claims and wrong answers versus abstentions | Faithfulness judges and labelled sets |
| Safety | Harmful completions and jailbreak success and over-refusal | Red team prompt sets and safety classifiers |
| Format | Valid JSON and schema match and length limits | Parsers and validators |
| Cost and latency | Tokens per answer and time to first token and throughput | Load tests on the serving stack |

![A single metric alone missing real quality problems compared with a full evaluation suite catching problems a single metric misses](../images/how-to-evaluate-fine-tuned-models/1785876269675-650951361.png)

*This comparison is exactly why relying on just one metric is risky and why a combined evaluation suite is the safer standard practice.*

### 3.3 Important components

- A test set built from real or realistic traffic with labels and deduplicated against training data.
- Baselines: base model with a strong prompt and the current production model.
- Automatic metrics for anything with a checkable answer.
- LLM-as-judge with a written rubric for open ended answers. Swap answer order to remove position bias.
- A small human review sample to check that the judge agrees with people.
- General capability and safety regression checks.
- Confidence intervals and slice reports and a pre agreed ship gate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Freeze a test set before training. Deduplicate it against training data and tag each example with its slice.
> - Write the ship gate: minimum gain and maximum slice drop and safety and hallucination limits and latency limits.
> - Run the baselines and the candidate with the same prompts and decoding settings.
> - Score with automatic metrics and an LLM judge. Spot check a sample with humans.
> - Run general capability and safety regression suites.
> - Compute confidence intervals and slice results and apply the gate.
> - If it passes ship gradually and keep watching live metrics.

### 4.2 Internal processing

For open ended answers a pairwise judge is often more reliable than absolute scores. Show the judge the question and both answers and ask which is better according to the rubric. Run it again with the order swapped. Count a win only if both orders agree. Otherwise count a tie. For significance use a paired bootstrap. Resample the test questions with replacement many times and recompute the difference between candidate and baseline each time. The middle 95 percent of those differences is the confidence interval. If it includes zero the gain may be noise.

![Automatic metrics run first benchmarks and hallucination checks run next human evaluation added combined results informing the ship decision](../images/how-to-evaluate-fine-tuned-models/1785876271285-22977713.png)

*This flow is exactly the practical sequence teams follow to reach a confident well-supported decision about a fine-tuned model.*

### 4.3 Data flow

A good suite covers several dimensions together: accuracy and task performance and safety and hallucination rate and style and instruction following. Data flows from the frozen test set through each model and then into scorers and judges and then into one report per model version. A short answer you can give in an interview:

> 💡 **Sample interview answer**
> 
> I freeze a held out test set from real traffic and deduplicate it against training data. I compare the fine-tuned model with the base model plus a good prompt and with the current production model using the same decoding settings. I use exact metrics where answers are checkable and an LLM judge with a rubric and order swapping for open answers. I validate the judge on a human labelled sample. I run general capability and safety regression suites and report results per slice with bootstrap confidence intervals. The model ships only if it passes thresholds we agreed before looking.

![Dimensions a good evaluation suite covers including accuracy and task performance safety and hallucination rate and style tone and instruction following](../images/how-to-evaluate-fine-tuned-models/1785876272880-211565087.png)

*Covering these dimensions together is exactly what makes an evaluation suite trustworthy rather than narrow.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a fine-tuning pipeline the evaluation gate sits between training and deployment. The pipeline loads the candidate and baselines and runs the suite. It writes results to an experiment tracker and applies the gate. A pass moves the model to a canary rollout. A block sends it back with a report that says exactly which checks failed.

![A fine-tuning pipeline combining automatic metrics benchmarks and human review compared against a baseline model approved for deployment or sent back](../images/how-to-evaluate-fine-tuned-models/1785876274375-375358144.png)

*This end-to-end view is exactly how evaluation fits as a gate between fine-tuning and deployment in a real pipeline.*

### 5.2 Component interaction

- The Evaluation module covers each metric used here such as exact match and BERTScore and benchmark and hallucination and safety evaluation.
- MLflow and Weights and Biases from the Production Fine-Tuning module store evaluation runs so versions can be compared.
- How to Reduce Hallucinations in the previous lesson relies on the hallucination and abstention metrics from this suite.
- The next lesson covers how to deploy fine-tuned models once they pass the gate.

### 5.3 Scalability considerations

Automatic metrics scale to thousands of examples cheaply. LLM judges cost API calls so cache judgements by model version and example. Use a cheaper judge for routine runs and a stronger judge for release candidates. Human review is the most expensive so use it to validate the judge and to break ties on close calls.

### 5.4 Where it fits in production

Offline evaluation decides whether a model may enter production. Online evaluation decides whether it stays there. After a canary or A/B rollout teams watch task success and escalation rate and user feedback and complaint tags. Production failures are added back to the test set so the suite grows with real problems.

---

## 6. Examples

### 6.1 Beginner example

For an intent classifier compare accuracy and macro F1 of the fine-tuned model and the prompted base model on 500 held out tickets. Then look at the confusion matrix to see which intents still get mixed up. Validation loss alone would not show that.

### 6.2 Intermediate example

For a support answer model run pairwise LLM judging against the production model with order swapping. Check judge agreement with human labels on 50 examples. Run IFEval and a general knowledge benchmark before and after fine-tuning to catch forgetting.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The fintech team runs the script in section 7. Overall accuracy improved but the refunds slice dropped by 8 points and the confidence interval for the overall gain includes zero. The gate blocks the release. The team adds refund examples to training and grows the test set to 600 questions. The next candidate passes with a significant gain and no slice regression.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script compares per question correctness of a baseline and a candidate on 200 test questions in two slices. It computes a paired bootstrap confidence interval for the gain and applies a ship gate. The correctness values are simulated with a fixed seed so the output is repeatable. In a real project they come from your scorers.

```python
import numpy as np

rng = np.random.default_rng(7)
slices = np.array(["billing"] * 120 + ["refunds"] * 80)
baseline = np.concatenate([rng.random(120) < 0.70, rng.random(80) < 0.80]).astype(float)
candidate = np.concatenate([rng.random(120) < 0.86, rng.random(80) < 0.74]).astype(float)


def paired_bootstrap(a, b, n_boot=5000, seed=0):
    r = np.random.default_rng(seed)
    idx = r.integers(0, len(a), size=(n_boot, len(a)))
    diffs = b[idx].mean(axis=1) - a[idx].mean(axis=1)
    return diffs.mean(), np.percentile(diffs, 2.5), np.percentile(diffs, 97.5)


def gate(report, thresholds):
    failures = []
    if report["hallucination_rate"] > thresholds["max_hallucination_rate"]:
        failures.append("hallucination rate too high")
    if report["ci_low"] <= 0:
        failures.append("task gain not significant")
    for name, drop in report["slice_drops"].items():
        if drop > thresholds["max_slice_drop"]:
            failures.append(f"slice '{name}' regressed by {drop:.2f}")
    if report["general_drop"] > thresholds["max_general_drop"]:
        failures.append("general capability regressed")
    return ("SHIP", []) if not failures else ("BLOCK", failures)


print(f"overall accuracy: baseline {baseline.mean():.3f}, candidate {candidate.mean():.3f}")
slice_drops = {}
for name in ("billing", "refunds"):
    m = slices == name
    print(f"  {name:8s}: baseline {baseline[m].mean():.3f}, candidate {candidate[m].mean():.3f}")
    slice_drops[name] = max(0.0, baseline[m].mean() - candidate[m].mean())

mean_diff, low, high = paired_bootstrap(baseline, candidate)
print(f"accuracy gain {mean_diff:+.3f}, 95% CI [{low:+.3f}, {high:+.3f}]")

report = {"hallucination_rate": 0.03, "ci_low": low, "slice_drops": slice_drops, "general_drop": 0.01}
thresholds = {"max_hallucination_rate": 0.05, "max_slice_drop": 0.03, "max_general_drop": 0.02}
decision, reasons = gate(report, thresholds)
print("decision:", decision, reasons)
```

Running it prints:

```text
overall accuracy: baseline 0.745, candidate 0.820
  billing : baseline 0.725, candidate 0.900
  refunds : baseline 0.775, candidate 0.700
accuracy gain +0.075, 95% CI [-0.005, +0.155]
decision: BLOCK ['task gain not significant', "slice 'refunds' regressed by 0.08"]
```

### 7.2 Code explanation

- baseline and candidate hold 1 for a correct answer and 0 for a wrong one per test question in the same order. That pairing is what makes the comparison fair.
- The slice loop shows billing improved a lot while refunds got worse. The overall number hides that.
- paired_bootstrap resamples question indices and recomputes the gain 5000 times. Here the 95 percent interval runs from about minus 0.5 to plus 15.5 points so the gain is not proven.
- gate applies limits that were written before the run and returns every reason for a block so the team knows what to fix.

### 7.3 Best coding practices

- Fix decoding settings such as temperature and max tokens and the prompt template for all models in the comparison.
- Store per example outputs and scores and not only averages so you can inspect failures and rerun statistics.
- Version the test set and never edit it in place. Add new examples as a new version.
- Keep hard gates for safety and hallucination so a big quality gain cannot buy its way past them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- lm-evaluation-harness: standard benchmarks such as MMLU and IFEval for regression checks.
- Hugging Face Evaluate: BLEU and ROUGE and BERTScore and exact match implementations.
- Ragas and DeepEval: faithfulness and answer relevance and LLM-as-judge metrics.
- OpenAI Evals and Inspect from the UK AI Security Institute: frameworks for writing custom eval tasks.

### 8.2 Frameworks

MLflow and Weights and Biases track evaluation runs next to training runs. Promptfoo runs prompt and model comparisons from a config file and is easy to put in CI.

### 8.3 Tools

Labelling tools such as Argilla or Label Studio collect human judgements. Tracing tools such as Langfuse or LangSmith collect production examples that later become test cases.

### 8.4 When to use each

Use automatic metrics on every training run. Use LLM judges on candidates. Use human review to validate judges and for release decisions on close calls. Use benchmark regression suites before every release.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches regressions that an overall score hides.
- Turns ship decisions into a repeatable rule instead of a debate.
- Confidence intervals stop teams from shipping noise.
- A growing test set captures what went wrong in production.

### 9.2 Drawbacks

- Building a good labelled test set takes real effort.
- LLM judges have biases such as preferring longer answers or their own style.
- Public benchmarks may be contaminated by pretraining data and may not match your task.
- Human evaluation is slow and costly.

### 9.3 Trade-offs

Larger test sets give tighter confidence intervals but cost more to label and run. Stricter gates block more bad models and also slow down good releases. Choose test set size from the smallest gain you need to detect.

### 9.4 Common mistakes

- Evaluating on data that overlaps with training data.
- Comparing only with the base model without a good prompt which makes fine-tuning look better than it is.
- Using different prompts or temperatures for different models.
- Trusting an LLM judge without checking it against human labels.
- Looking only at the overall average and ignoring slices.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a frozen and versioned test set with strong baselines and task metrics plus judged quality. Regression and safety suites and pre agreed gates follow. After release a canary or A/B rollout confirms the offline result.

### 10.2 Optimization techniques

Reuse the same suite across versions so numbers stay comparable. Cache model outputs and judge results. Run a fast subset on every checkpoint and the full suite only on candidates.

### 10.3 Performance recommendations

Include latency and cost in the report. A fine-tuned small model that matches a large one at a fraction of the cost is often the real win. That only shows if cost is measured.

---

## 11. Real Company Usage

### 11.1 Google

Google's Vertex AI includes a Gen AI evaluation service that supports pairwise and pointwise model based metrics for comparing models.

### 11.2 OpenAI

OpenAI open sourced the Evals framework and its platform offers evaluation tools for comparing model outputs before and after fine-tuning.

### 11.3 Meta

Meta's Llama releases publish evaluation details and results for pretrained and instruction tuned models on standard benchmarks.

### 11.4 EleutherAI and Hugging Face

EleutherAI maintains lm-evaluation-harness. Hugging Face used it as the backend of its Open LLM Leaderboard.

### 11.5 Amazon

Amazon Bedrock offers model evaluation jobs with automatic metrics and LLM-as-judge and human review workflows.

### 11.6 Microsoft

Azure AI Foundry provides evaluators for quality and groundedness and safety that can run on a test dataset.

### 11.7 Production architecture

A typical production architecture places an evaluation gate between the fine-tuning pipeline and the deployment pipeline. It is followed by a canary rollout with live metrics and a feedback loop that adds production failures to the test set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an evaluation report generator that takes per example results for two models and prints slices and confidence intervals and a ship decision.

### 12.2 Step-by-step implementation

1. Store per example results as JSONL with id and slice and baseline score and candidate score.
2. Load it and compute overall and per slice averages.
3. Add the paired bootstrap from section 7 for the overall gain and for each slice.
4. Add a pairwise judge result field and compute the win rate with order swapped ties.
5. Write the gate thresholds in a YAML file and print a block report listing every failed check.

### 12.3 Production-ready approach

A production version runs in CI after every training job. It logs to MLflow or Weights and Biases and posts the report to the team channel. It also blocks the deploy step automatically when the gate fails.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating on examples that also appear in training data so scores look too good. Others are a chat template mismatch between training and evaluation and a judge prompt that leaks which answer came from which model.

### 13.2 Debugging techniques

When results look surprisingly good search for near duplicates between train and test with n-gram or embedding similarity. When results look surprisingly bad print raw outputs for ten failures. Formatting or template problems usually show up immediately.

### 13.3 Monitoring

Track scores per version and per slice over time. After release compare live task success and user feedback with the offline prediction.

### 13.4 Logging

Log the test set version and model version and decoding settings and judge model and prompt and every per example score so any decision can be reproduced.

### 13.5 Security

Keep safety and jailbreak suites in every release. Store test sets that contain customer data with the same access controls as training data.

### 13.6 Cost optimization

Use a small fast subset for every checkpoint and the full suite for candidates. Cache judge results. Spend human review time only on judge disagreements and close calls.

---

## 14. Summary

### 14.1 Key takeaways

- Evaluate against strong baselines on a frozen and leak free test set.
- Measure task quality and general capability and hallucination and safety and cost together.
- Report slices and confidence intervals because averages and small samples mislead.
- Decide with thresholds agreed before looking at results.

### 14.2 Important points to remember

- Validate LLM judges against human labels and swap answer order.
- Treat safety and hallucination limits as hard gates.
- Feed production failures back into the test set.
- The next lesson covers how to deploy fine-tuned models.

### 14.3 Quick revision

Freeze a held out test set and compare with baselines under identical settings. Score with metrics and judges and humans. Check regressions and safety. Look at slices and confidence intervals. Apply a pre agreed gate. The next lesson covers how to deploy fine-tuned models.

