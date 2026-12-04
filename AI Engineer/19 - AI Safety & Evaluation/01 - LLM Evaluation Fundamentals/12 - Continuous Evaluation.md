# Continuous Evaluation

*AI Engineer › AI Safety & Evaluation › LLM Evaluation Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/continuous-evaluation

Error Monitoring covered in the previous lesson catches requests that fail. Many LLM problems do not fail at all. The answer arrives on time in valid JSON and is simply wrong. This lesson covers Continuous Evaluation which keeps measuring answer quality after launch by rerunning test sets on a schedule and scoring a sample of real production traffic.

![A model already deployed and serving real traffic continuous evaluation keeping checking its output quality ongoing afterward confidence that the model still performs well long after launch day](../images/continuous-evaluation/1785948106494-465359120.png)

*This is exactly what continuous evaluation provides: ongoing confidence that a deployed model still performs well long after its initial launch.*

---

## 1. Introduction

### 1.1 What is it?

Continuous Evaluation means quality is measured all the time and not only once before release. It has two halves. Offline evaluation reruns a fixed golden dataset against the live system on every change and on a schedule such as every night. Online evaluation scores a sample of real production requests using automatic checks and LLM judges and user signals and human review.

Both halves produce quality scores that are stored over time and shown on dashboards and alerted on just like latency and error rate. The idea extends the Evaluation lesson from the Hugging Face Ecosystem material and the golden datasets from Prompting and APIs into production.

### 1.2 Why does it exist?

A model that passed every test at launch can get worse without anyone changing your code. Users start asking about new products that your documents do not cover. The retrieval index is rebuilt and loses some chunks. A provider updates the model behind an alias you call. Someone edits a prompt for one case and breaks another. Continuous evaluation exists because LLM quality depends on all of these moving parts and none of them raise an error when they go wrong.

### 1.3 Why should you learn it?

Teams that only test before launch learn about quality drops from customers. Teams with continuous evaluation see a dashboard line go down and can tie it to a specific change. This lesson also prepares you for A/B Testing next and for Drift Detection and Feedback Loops and Rollbacks later in this module which all rely on reliable quality signals.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant chain does not only taste a new dish once on launch day. Its quality team visits branches every week and orders a few dishes at random and scores them on a fixed checklist. If the scores at one branch drop the team finds out why before regular customers stop coming. Continuous evaluation is that weekly visit for your AI system.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Delhi insurance company launched a policy question assistant that scored 91 percent on its golden set. Four months later a new health plan launched and the documents were added to the knowledge base with a different format. Retrieval often missed them. The assistant confidently answered with details of the old plan. Nobody noticed until complaints reached the compliance team. A nightly golden set run with a few questions about each plan and a sampled online check for grounding would have shown the drop the morning after the new documents went in.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Monitoring from the previous module tells you whether the system is up and fast and affordable. Continuous Evaluation tells you whether it is still right. You need both because a fast cheap system that gives wrong answers is still a broken product.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Offline evaluation | Running a fixed dataset with known good answers or grading rules against the system |
| Online evaluation | Scoring a sample of real production requests after they happen |
| Golden dataset | A curated set of inputs with expected answers or rubrics that represents important use cases |
| LLM as judge | Using a model with a written rubric to score answers when exact matching is not possible |
| Rule based check | A deterministic test such as valid JSON or a citation present or answer length within limits |
| Quality regression | A drop in scores compared with a baseline that is larger than normal noise |
| Sampling rate | The share of production traffic that gets scored such as 5 percent |

### 3.2 Fundamental principles

Use a fixed yardstick and an open window. The golden set is the fixed yardstick. Because it never changes any drop in its score means the system changed. Online samples are the open window. They show how the system does on what users actually ask today including topics your golden set never covered.

Treat scores as noisy measurements. A pass rate from 50 samples can move several points by chance. Compare against a baseline with confidence intervals and alert on sustained drops in a rolling window rather than on one bad day. Check that automatic scorers agree with human reviewers before you trust them.

![A one-time evaluation before launch covered earlier being checked once then never again compared with continuous evaluation checking output quality again and again throughout production life](../images/continuous-evaluation/1785948108516-515906789.png)

*This comparison shows exactly why continuous evaluation matters more than a single check performed only before launch.*

### 3.3 Important components

- A versioned golden dataset covering main intents and edge cases and known past failures.
- Scorers which include rule based checks and reference based metrics and LLM judges with rubrics.
- A scheduler that runs offline evals nightly and on every prompt or model or index change.
- A sampler that selects production traces for online scoring and removes personal data.
- A store of scores over time with model and prompt and index versions attached.
- Dashboards and alerts and a human review queue for low scoring cases.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each night and on every change run the golden set against the production configuration and store the scores with version details.
> - In production sample a small share of requests and their retrieved context.
> - Score each sampled request with rule checks and an LLM judge.
> - Compute rolling averages and compare with the baseline.
> - Alert when a score drops beyond normal noise and send the lowest scoring cases to human review.
> - Add confirmed failures to the golden set so they are tested forever after.

### 4.2 Internal processing

Online evaluation runs asynchronously so it never slows the user. The application writes each request and response and context to a trace store. A worker picks sampled traces and runs the scorers and writes scores back to the trace. Sampling by a hash of the trace ID makes the choice stable and repeatable. An LLM judge receives the question and context and answer plus a rubric and returns a score and a short reason which helps reviewers.

![A model serving real predictions in production a sample of predictions regularly checked against known good answers quality scores tracked over time not just once at launch a real decline in quality caught quickly not discovered much later](../images/continuous-evaluation/1785948110225-655927459.png)

*This flow is exactly the practical process behind catching a quality problem long after a model's initial launch.*

### 4.3 Data flow

Golden set cases flow from version control through the live pipeline and their scores flow into the metrics store tagged with versions. Production traces flow from the app into the trace store and a sample flows to the scoring worker. Scores flow to dashboards. Low scores flow to a review queue and reviewed failures flow back into the golden set. That last loop is what makes the system better over time.

![Why continuous evaluation matters for long-term model reliability including catching a real quality decline that a one-time launch check would miss confirming a model still performs well as real-world data changes over time and building ongoing confidence not just a single point-in-time approval](../images/continuous-evaluation/1785948111980-377638371.png)

*Recognizing these benefits together is exactly why teams check model quality continuously rather than only once before launch.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The LLM application writes traces to an observability store. A scheduler triggers nightly offline runs. A scoring worker reads sampled traces and golden set results and calls rule checks and a judge model. Scores go to the metrics system for dashboards and alerts and to a review queue for human labels which in turn update the golden set.

![A model deployed and actively serving production traffic a sample of real predictions regularly evaluated against known good answers quality metrics tracked continuously feeding a long-term dashboard the team alerted early if real-world quality ever starts slipping](../images/continuous-evaluation/1785948113736-311636511.png)

*This end-to-end view is exactly how continuous evaluation keeps a deployed model's quality visible well past its initial launch.*

### 5.2 Component interaction

- This builds on CI/CD for LLMs from the Deployment module where the same golden set gates releases. Continuous evaluation keeps running it after release.
- Tracing and Metrics from the previous module provide the traces to sample and the place to store scores.
- The next lesson covers A/B Testing which compares two versions on live traffic using the same scorers.
- Drift Detection and Feedback Loops and Rollbacks later in this module act on the signals continuous evaluation produces.

### 5.3 Scalability considerations

LLM judges cost money and time per call so you cannot score every request at high volume. Score a fixed percentage plus every request that has a negative user signal. Stratify the sample so small but important features still get enough cases. Run cheap rule checks on everything and expensive judges on the sample.

### 5.4 Where it fits in production

Every LLM feature that users rely on should have a nightly golden set run and at least a small online sample with rule checks. High risk domains such as finance and health and legal add human review of a weekly sample and stricter alert thresholds.

---

## 6. Examples

### 6.1 Beginner example

The simplest continuous evaluation reruns the same golden questions every week and tracks the pass rate. Here each case passes when the answer includes the required facts. The answers stand in for the system output in three different weeks.

```python
import json

GOLDEN = [
    {"q": "What is the refund window?", "must_include": ["7 days"]},
    {"q": "Can I pay with UPI?", "must_include": ["UPI"]},
    {"q": "How do I reset my password?", "must_include": ["Forgot password"]},
    {"q": "Do you ship to Sri Lanka?", "must_include": ["not"]},
]

ANSWERS_BY_WEEK = {
    "week-45": ["Refunds are accepted within 7 days of delivery.", "Yes, UPI and cards both work.",
                "Tap Forgot password on the login screen.", "We do not ship outside India yet."],
    "week-46": ["Refunds are accepted within 7 days of delivery.", "Yes, UPI works.",
                "Tap Forgot password on the login screen.", "Yes, we ship everywhere."],
    "week-47": ["You can ask for a refund soon after delivery.", "Yes, UPI works.",
                "Please contact support.", "Yes, we ship everywhere."],
}


def score(answer, case):
    return all(term.lower() in answer.lower() for term in case["must_include"])


history = []
for week, answers in ANSWERS_BY_WEEK.items():
    passed = sum(score(a, c) for a, c in zip(answers, GOLDEN))
    history.append({"run": week, "pass_rate": passed / len(GOLDEN)})

baseline = history[0]["pass_rate"]
for row in history:
    flag = "  ALERT" if row["pass_rate"] < baseline - 0.1 else ""
    print(json.dumps(row) + flag)
```

Output:

```text
{"run": "week-45", "pass_rate": 1.0}
{"run": "week-46", "pass_rate": 0.75}  ALERT
{"run": "week-47", "pass_rate": 0.25}  ALERT

```

Nothing in the code changed between these weeks yet quality fell. Because the questions are fixed the drop must come from the system such as a prompt edit or an index rebuild or a model update.

### 6.2 Intermediate example

Before raising an alarm check whether a drop is bigger than chance. The Wilson interval gives a range for a pass rate from a sample.

```python
import math


def wilson_interval(passed, total, z=1.96):
    p = passed / total
    denom = 1 + z**2 / total
    centre = (p + z**2 / (2 * total)) / denom
    half = z * math.sqrt(p * (1 - p) / total + z**2 / (4 * total**2)) / denom
    return centre - half, centre + half


for label, passed, total in [("baseline", 46, 50), ("this week", 41, 50), ("baseline", 920, 1000), ("this week", 820, 1000)]:
    low, high = wilson_interval(passed, total)
    print(f"{label:<10} {passed}/{total} = {passed / total:.0%}  95% interval {low:.0%} to {high:.0%}")
```

Output:

```text
baseline   46/50 = 92%  95% interval 81% to 97%
this week  41/50 = 82%  95% interval 69% to 90%
baseline   920/1000 = 92%  95% interval 90% to 94%
this week  820/1000 = 82%  95% interval 79% to 84%

```

With 50 samples the two intervals overlap so a 10 point drop may be noise and you should collect more data. With 1,000 samples the intervals are far apart and the drop is real. This is why small golden sets need tolerance and why online sampling volume matters.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A banking help assistant runs 300 golden questions every night against production settings. It also samples 3 percent of live conversations plus every conversation with a thumbs down. Rule checks run on all sampled answers and an LLM judge scores groundedness and helpfulness. A dashboard shows both scores by intent. When the judge score for credit card questions dropped for three days in a row the team traced it to a retrieval index rebuild and restored the previous index the same afternoon.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small online evaluator. It samples about 20 percent of traces by hashing the trace ID and scores each with rule checks and a judge and keeps a rolling window that alerts when the average falls below 0.7. The judge here is a stand in so the example runs offline. In the simulated traffic answers become vague after trace 60.

```python
import hashlib
from collections import deque

SAMPLE_PERCENT = 20
WINDOW = 5
ALERT_BELOW = 0.7


def sampled(trace_id, percent=SAMPLE_PERCENT):
    bucket = int(hashlib.sha256(trace_id.encode()).hexdigest(), 16) % 100
    return bucket < percent


def rule_checks(answer, contexts):
    return {
        "not_empty": bool(answer.strip()),
        "has_citation": "[" in answer and "]" in answer,
        "grounded": any(word in " ".join(contexts).lower() for word in answer.lower().split() if len(word) > 6),
    }


def judge(question, answer):
    return 1.0 if "refund" in question.lower() and "refund" in answer.lower() else 0.5


def evaluate(trace):
    checks = rule_checks(trace["answer"], trace["contexts"])
    score = 0.5 * (sum(checks.values()) / len(checks)) + 0.5 * judge(trace["question"], trace["answer"])
    return round(score, 2), checks


window = deque(maxlen=WINDOW)
traces = [
    {"id": f"t{i}", "question": "When will my refund arrive?",
     "answer": "Refunds are processed within 5 working days [1]." if i < 60 else "Please wait.",
     "contexts": ["Refunds are processed within 5 working days after pickup."]}
    for i in range(100)
]

for trace in traces:
    if not sampled(trace["id"]):
        continue
    score, checks = evaluate(trace)
    window.append(score)
    rolling = sum(window) / len(window)
    flag = "  ALERT" if len(window) == WINDOW and rolling < ALERT_BELOW else ""
    print(f"{trace['id']:>4} score={score:.2f} rolling={rolling:.2f}{flag}")
```

Output:

```text
  t3 score=1.00 rolling=1.00
 t11 score=1.00 rolling=1.00
 t15 score=1.00 rolling=1.00
 t16 score=1.00 rolling=1.00
 t18 score=1.00 rolling=1.00
 t21 score=1.00 rolling=1.00
 t27 score=1.00 rolling=1.00
 t40 score=1.00 rolling=1.00
 t41 score=1.00 rolling=1.00
 t45 score=1.00 rolling=1.00
 t49 score=1.00 rolling=1.00
 t52 score=1.00 rolling=1.00
 t78 score=0.42 rolling=0.88
 t79 score=0.42 rolling=0.77
 t87 score=0.42 rolling=0.65  ALERT

```

A real judge calls a model with a rubric and asks for a JSON score. Keep the judge model and rubric versioned so scores stay comparable over time.

```python
import json
import os

from openai import OpenAI

client = OpenAI()
JUDGE_MODEL = os.environ["JUDGE_MODEL"]

RUBRIC = """You grade answers from a customer support assistant.
Score 1 if the answer is correct and supported by the context.
Score 0.5 if it is partly correct or vague.
Score 0 if it is wrong or not supported by the context.
Reply as JSON: {"score": number, "reason": string}"""


def llm_judge(question, answer, contexts):
    response = client.chat.completions.create(
        model=JUDGE_MODEL,
        temperature=0,
        response_format={"type": "json_object"},
        messages=[
            {"role": "system", "content": RUBRIC},
            {"role": "user", "content": json.dumps({"question": question, "context": contexts, "answer": answer})},
        ],
    )
    return json.loads(response.choices[0].message.content)
```

### 7.2 Code explanation

- sampled hashes the trace ID so the same trace is always in or out of the sample. Random sampling would make reruns inconsistent.
- rule_checks are cheap and deterministic. They catch empty answers and missing citations and answers that share no meaningful words with the retrieved context.
- judge returns a score for qualities rules cannot check. The final score blends both halves equally.
- The rolling window of 5 scores smooths single bad answers and the alert fires only when the window is full and its average is below 0.7.
- The alert fired three sampled traces after quality dropped which shows the trade-off between a small window that reacts fast and a large one that is less noisy.
- llm_judge uses temperature 0 and JSON output and a fixed rubric so scores are as repeatable as possible.

### 7.3 Best coding practices

- Version the golden set and the rubric and the judge model and store them with every score.
- Pin model snapshots where your provider offers them so the model does not change under you without notice.
- Run evaluation asynchronously so it never adds latency to user requests.
- Remove or mask personal data before sending production samples to a judge model.
- Check judge scores against human labels on a sample before trusting them for alerts.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas for RAG metrics such as faithfulness and answer relevance and context precision.
- DeepEval for pytest style LLM metrics including LLM judged metrics.
- promptfoo for running golden sets against prompts and models from a config file.
- OpenAI Evals and the Evals API for defining datasets and graders.
- Hugging Face Evaluate and scikit-learn metrics for classic reference based scores such as accuracy and F1.

### 8.2 Frameworks

LLM observability platforms such as Langfuse and LangSmith and Arize Phoenix and Braintrust store traces and datasets and can run evaluators on sampled production traces automatically. They show scores over time per prompt and model version.

### 8.3 Tools

Workflow schedulers such as cron jobs or Airflow or GitHub Actions scheduled workflows run nightly offline evals. Annotation tools such as Label Studio or Argilla or the review queues inside observability platforms collect human labels.

### 8.4 When to use each

| Method | Best for |
|---|---|
| Golden set offline run | Detecting regressions after any change with a stable yardstick |
| Rule based checks on all traffic | Format and citation and length and safety checks that are cheap and exact |
| LLM judge on a sample | Correctness and groundedness and helpfulness at scale |
| User signals | Thumbs down and escalations and rephrased questions as cheap hints of failure |
| Human review | Calibrating judges and high risk domains and building the golden set |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches silent quality drops that monitoring cannot see.
- Ties quality changes to specific prompt and model and index versions.
- Builds a growing golden set from real failures.
- Gives evidence for model upgrades and rollbacks.

### 9.2 Drawbacks

- LLM judges cost money and can be biased or inconsistent.
- Golden sets go stale if they are not updated with new topics.
- Small samples give noisy scores.
- Scoring production data raises privacy questions.

### 9.3 Trade-offs

Larger samples and more judge calls give more reliable scores but cost more. Stricter alert thresholds catch problems sooner but fire more false alarms. A practical setup uses cheap checks everywhere and judges on a modest sample and humans on a small weekly slice.

### 9.4 Common mistakes

- Evaluating only once before launch.
- Trusting an LLM judge without checking it against human labels.
- Changing the golden set and the system at the same time so the cause of a score change is unclear.
- Alerting on single day drops from tiny samples.
- Never adding production failures back into the golden set.

---

## 10. Best Practices

### 10.1 Industry standards

Teams building serious LLM products keep golden sets in version control and run them in CI and on a schedule. They sample production traces for automatic scoring and keep a human review loop. Model upgrades are evaluated on the golden set before switching traffic.

### 10.2 Optimization techniques

Use a smaller judge model where its agreement with humans is good enough. Cache judge results for repeated question and answer pairs. Run rule checks first and send only uncertain cases to the judge.

### 10.3 Performance recommendations

Keep the nightly golden run under an hour so results are ready each morning. Size the online sample so each important feature gets at least a few hundred scored answers per week which keeps intervals narrow enough to act on.

---

## 11. Real Company Usage

### 11.1 Langfuse

Langfuse is an open source LLM observability platform that stores traces and datasets and supports running LLM as judge evaluators on production traces with scores tracked over time.

### 11.2 LangSmith

LangSmith from the LangChain team provides datasets and offline experiments and online evaluators that score sampled production runs.

### 11.3 Arize Phoenix

Arize Phoenix is an open source tool for tracing and evaluating LLM applications with built in evaluators for relevance and hallucination.

### 11.4 OpenAI

OpenAI publishes an Evals framework and an Evals API and recommends evaluating applications continuously when prompts or models change. It also offers dated model snapshots so teams can pin a version.

### 11.5 Ragas

Ragas is an open source library of RAG evaluation metrics such as faithfulness and context precision that teams run both before release and on production samples.

### 11.6 LMSYS Chatbot Arena research

The research team behind Chatbot Arena studied LLM as judge methods and reported that strong judge models can agree with human preferences at a level close to agreement between humans while also documenting biases such as position bias.

### 11.7 Production architecture

A typical setup has the application writing traces to an observability store and a scheduler running nightly golden set evals. A scoring worker evaluates a stratified sample of live traces. Scores feed dashboards and alerts by feature and version and low scores feed a review queue that grows the golden set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add continuous evaluation to a small RAG or support assistant so that a quality drop caused by a bad change shows up on a dashboard without any user reporting it.

### 12.2 Step-by-step implementation

1. Build a golden set of at least 30 questions with required facts or rubrics.
2. Schedule a nightly run that stores pass rate with model and prompt and index versions.
3. Log production traces with retrieved context and sample about 5 percent by trace ID hash.
4. Score samples with rule checks and an LLM judge and store the scores.
5. Plot a rolling average and an interval and set an alert for sustained drops.
6. Break retrieval on purpose by removing some documents and confirm both the nightly run and the online score catch it.

### 12.3 Production-ready approach

A production ready setup versions every part of the evaluation and calibrates judges against human labels every quarter. It reviews alerts with the owning team and adds every confirmed production failure to the golden set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include evaluating against a different prompt or model than production uses and judges that fail to return valid JSON and silently score zero. Another is sampling only successful requests so failures never get scored.

### 13.2 Debugging techniques

When a score drops split it by feature and version first. Read the lowest scoring cases and the judge reasons. Rerun the golden set against the previous prompt or model or index to confirm which change caused the drop.

### 13.3 Monitoring

Track golden set pass rate per run and online judge scores per feature over time. Also monitor the evaluator itself such as judge errors and sample counts so a broken scorer does not look like perfect quality.

### 13.4 Logging

Store each score with trace ID and versions and the judge reason. This lets you jump from a low score to the full trace and compare it with good answers.

### 13.5 Security

Production samples often contain personal and business data. Mask it before scoring and send it only to judge models your data policy allows. Limit who can read the review queue.

### 13.6 Cost optimization

Track judge spend in Cost Monitoring. Lower the sample rate for stable features and raise it after big changes. Use cheaper rule checks wherever they answer the question.

---

## 14. Summary

### 14.1 Key takeaways

- LLM quality can drop with no errors and no code changes so evaluate continuously.
- Combine a fixed golden set run on a schedule with scoring of sampled production traffic.
- Use rule checks and LLM judges and user signals and human review together.
- Treat scores as noisy and alert on sustained drops against a baseline.

### 14.2 Important points to remember

- Version the golden set and rubric and judge model.
- Calibrate judges against human labels.
- Feed production failures back into the golden set.
- The next lesson covers A/B Testing which compares two versions on live traffic.

### 14.3 Quick revision

Continuous Evaluation keeps measuring LLM answer quality after launch through scheduled golden set runs and scored samples of live traffic. Scores are tracked by version and alerted on and failures grow the golden set. The next lesson covers A/B Testing which compares two versions on live traffic.

