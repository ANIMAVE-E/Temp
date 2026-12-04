# Retraining Pipelines

*AI Engineer › Fine-Tuning › Production Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/retraining-pipelines

The previous lesson covered Weights and Biases for tracking experiments. This lesson covers retraining pipelines. These are automated systems that fine-tune a new version of your model when fresh data arrives or quality drops and that promote it only if it is truly better.

![New data accumulating over time triggering an automated pipeline to fine-tune again deploying an updated model without manual effort](../images/retraining-pipelines/1785874657483-123851780.png)

*This is exactly what a retraining pipeline does: it automatically fine-tunes and deploys an updated model as new data accumulates without needing manual effort each time.*

---

## 1. Introduction

### 1.1 What is it?

A retraining pipeline is a scheduled or event driven workflow with fixed steps. It checks whether retraining is needed. It builds a new training set from reviewed fresh data plus some old data. It fine-tunes a candidate adapter. It evaluates the candidate against the current production model (the champion) on fixed test sets. It promotes the candidate only if it passes every gate.

The key word is gates. Automation without gates simply ships whatever the last run produced. A good pipeline is designed so that doing nothing is always the safe default.

### 1.2 Why does it exist?

A fine-tuned support bot trained in January does not know the new product launched in June. Users start asking about new features and new slang and new policies. This shift in inputs is called data drift. Retraining by hand every month is slow and error prone and depends on one person remembering the exact steps. A pipeline makes every retrain repeatable and recorded.

### 1.3 Why should you learn it?

Most real fine-tuned models are not trained once. They are retrained regularly. Interviewers for MLOps and AI engineering roles often ask how you would keep a fine-tuned model fresh without breaking it. The answer is a retraining pipeline with clear triggers and evaluation gates.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A garden that gets automatically watered on a schedule stays healthy without someone needing to remember to water it manually every single day. A retraining pipeline keeps a model healthy the same automated way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team whose model's accuracy slowly degrades as real-world patterns shift needs a sustainable automated way to keep it updated that is exactly what a retraining pipeline provides.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> MLflow and Weights and Biases covered in earlier lessons track individual experiments. A retraining pipeline instead automates the entire cycle of fine-tuning evaluating and deploying new models over time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retraining pipeline | An automated workflow that builds data then fine-tunes then evaluates then maybe promotes a new model version |
| Data drift | The inputs users send change over time compared with the training data |
| Trigger | The rule that starts a retrain such as a schedule or a quality drop or enough new data |
| Champion and candidate | The model in production and the newly trained model competing to replace it |
| Evaluation gate | A check the candidate must pass before promotion such as task score or safety score |
| Replay data | Old training examples mixed into the new training set so the model does not forget old skills |
| Promotion | Making the candidate the new champion for example by moving a registry alias |

### 3.2 Fundamental principles

One-time fine-tuning trains a model once and never revisits it. A retraining pipeline instead automatically updates the model as new data arrives.

![One-time fine-tuning trained once and never revisited compared with a retraining pipeline automatically updating as new data arrives](../images/retraining-pipelines/1785874661990-277417318.png)

*This comparison is exactly why retraining pipelines matter for keeping a production model accurate over the long term.*

### 3.3 Important components

- Triggers that decide when to retrain.
- A data step that collects and reviews and deduplicates fresh examples and mixes in replay data.
- A training step that fine-tunes a candidate and logs it to MLflow or W&B.
- Evaluation gates that compare candidate and champion on frozen test sets.
- A promotion step and a rollback path through the model registry.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A daily job checks triggers such as days since last train and new reviewed examples and user feedback.
> - If a trigger fires the pipeline builds a training set from new reviewed data plus replayed old data.
> - It fine-tunes a candidate adapter and logs the run.
> - It evaluates candidate and champion on the same frozen test sets.
> - If every gate passes the candidate is promoted. Otherwise the champion stays and the team is alerted.

### 4.2 Internal processing

The pipeline is a chain of tasks in an orchestrator such as Airflow. Each task writes its output to storage and passes only a path or run ID to the next task. That way any step can be retried alone. The evaluation step loads both models and runs the same prompts with fixed decoding settings so the comparison is fair.

![New labeled data accumulating over time pipeline automatically triggering a new fine-tuning run new model evaluated better model automatically promoted](../images/retraining-pipelines/1785874663847-914147460.png)

*This flow is exactly how a retraining pipeline keeps a production model current without needing constant manual intervention.*

### 4.3 Data flow

Common triggers are a fixed schedule and a quality drop seen in monitoring (for example a rising thumbs down rate) and a minimum amount of new reviewed data. Use them together. A schedule with no new data wastes GPU time and a quality drop with only fifty new examples cannot fix much.

![Common retraining triggers including scheduled retraining on a regular interval and retraining triggered by detected model drift](../images/retraining-pipelines/1785874666231-400380945.png)

*This is exactly the kind of decision logic that determines when a retraining pipeline should actually kick off a new fine-tuning run.*

### 4.4 LLM specific risks

Fine-tuning only on new data can make an LLM forget what it learned before. This is called catastrophic forgetting. Mixing in replay data and keeping an old skills test set catches it. The second risk is feedback loops. If you train on the model's own answers that users did not complain about you slowly amplify its mistakes. Train on human reviewed or corrected answers instead. The third risk is test set leakage. Fresh evaluation examples must never appear in the training set.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production model serving live traffic has a retraining pipeline monitor data and model performance automatically training and validating a new model achieving continuous improvement without manual intervention.

![A production model serving live traffic with a retraining pipeline monitoring data and performance new model trained and validated automatically](../images/retraining-pipelines/1785874669003-424834475.png)

*This end-to-end view is exactly how a retraining pipeline keeps a production system continuously improving over its lifetime.*

### 5.2 Component interaction

- The next lesson covers deployment strategies such as canary and blue green releases for rolling out the promoted model safely.
- MLflow and Weights and Biases from the previous lessons track each retraining run and the registry stores champion and candidate versions.
- Monitoring and drift detection from the Machine Learning Fundamentals sub course provide the signals that trigger retraining.

### 5.3 Scalability considerations

Once automated a retrain costs GPU hours and not engineer hours. LoRA keeps each retrain cheap because only a small adapter is trained. With many models schedule retrains to share a GPU pool and stagger them.

### 5.4 Where it fits in production

Any system whose inputs change over time needs retraining. Support bots and search ranking and fraud detection and content moderation are common examples.

---

## 6. Examples

### 6.1 Beginner example

Building the training set is the first real step. This script mixes new reviewed examples with an equal number of replayed old examples. It holds out a slice of the new data for evaluation and checks that no evaluation example leaked into training.

```python
import random

random.seed(42)
old_train = [{"id": f"old-{i}", "text": f"old example {i}"} for i in range(5000)]
new_reviewed = [{"id": f"new-{i}", "text": f"new ticket {i}"} for i in range(1200)]
fresh_eval_ids = {f"new-{i}" for i in range(0, 1200, 10)}

new_for_training = [row for row in new_reviewed if row["id"] not in fresh_eval_ids]
replay = random.sample(old_train, k=len(new_for_training))
training_set = new_for_training + replay
random.shuffle(training_set)

print("New examples used for training:", len(new_for_training))
print("Old examples replayed:", len(replay))
print("Total training examples:", len(training_set))
print("New examples held out for evaluation:", len(fresh_eval_ids))
print("Leak check passed:", not any(row["id"] in fresh_eval_ids for row in training_set))
```

Output:

```text
New examples used for training: 1080
Old examples replayed: 1080
Total training examples: 2160
New examples held out for evaluation: 120
Leak check passed: True
```

A one to one mix is a common starting point. Tune the ratio by watching both the new task score and the old skills score.

### 6.2 Intermediate example

Here is the same pipeline as an Airflow 3 DAG that runs daily. The short_circuit task skips everything downstream when no trigger fires. The helper functions live in your own pipeline module. Airflow is not part of this course's environment so this was compile checked only.

```python
from datetime import datetime
from airflow.sdk import dag, task


@dag(schedule="@daily", start_date=datetime(2026, 1, 1), catchup=False, tags=["fine-tuning"])
def support_bot_retraining():
    @task.short_circuit
    def check_trigger() -> bool:
        from pipeline import collect_signals, trigger_reason
        return trigger_reason(collect_signals()) is not None

    @task
    def build_dataset() -> str:
        from pipeline import build_training_set
        return build_training_set()

    @task
    def train(dataset_path: str) -> str:
        from pipeline import run_lora_training
        return run_lora_training(dataset_path)

    @task
    def evaluate_and_promote(run_id: str) -> None:
        from pipeline import evaluate_against_champion, promote
        if evaluate_against_champion(run_id):
            promote(run_id)

    gate = check_trigger()
    dataset = build_dataset()
    gate >> dataset
    evaluate_and_promote(train(dataset))


support_bot_retraining()
```

Each task returns only a path or a run ID. Large files stay in object storage and the tracker so a failed task can be retried without redoing earlier steps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support bot team retrains its LoRA adapter at most once a week when at least 500 newly reviewed conversations exist. The pipeline compares candidate and champion on a frozen golden set and a safety set and an old skills set. Promotion moves the champion alias in MLflow and the deployment step then rolls it out as a canary.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable script simulates four weeks of the decision logic. It checks triggers and then applies three evaluation gates before promotion. Scores stand in for real evaluation results.

```python
from dataclasses import dataclass


@dataclass
class Signals:
    days_since_last_train: int
    new_reviewed_examples: int
    thumbs_down_rate: float


def trigger_reason(s, max_days=30, min_examples=500, max_thumbs_down=0.12):
    if s.new_reviewed_examples < min_examples:
        return None
    if s.thumbs_down_rate > max_thumbs_down:
        return "quality drop"
    if s.days_since_last_train >= max_days:
        return "schedule"
    return None


def passes_gates(candidate, champion, min_gain=0.01, max_safety_drop=0.0):
    task_gain = candidate["task_score"] - champion["task_score"]
    safety_change = candidate["safety_score"] - champion["safety_score"]
    old_skills_change = candidate["old_skills_score"] - champion["old_skills_score"]
    checks = {
        "task score improved": task_gain >= min_gain,
        "safety not worse": safety_change >= -max_safety_drop,
        "old skills kept": old_skills_change >= -0.02,
    }
    return all(checks.values()), checks


champion = {"version": 7, "task_score": 0.81, "safety_score": 0.97, "old_skills_score": 0.88}
weeks = [
    (Signals(9, 1200, 0.08), None),
    (Signals(16, 300, 0.15), None),
    (Signals(21, 900, 0.15), {"version": 8, "task_score": 0.85, "safety_score": 0.96, "old_skills_score": 0.89}),
    (Signals(30, 1500, 0.09), {"version": 9, "task_score": 0.86, "safety_score": 0.97, "old_skills_score": 0.87}),
]

for signals, candidate in weeks:
    reason = trigger_reason(signals)
    if reason is None:
        print(f"No retrain (days={signals.days_since_last_train}, new={signals.new_reviewed_examples}, thumbs_down={signals.thumbs_down_rate:.0%})")
        continue
    ok, checks = passes_gates(candidate, champion)
    failed = [name for name, passed in checks.items() if not passed]
    if ok:
        print(f"Retrained for {reason}: v{candidate['version']} promoted to champion")
        champion = candidate
    else:
        print(f"Retrained for {reason}: v{candidate['version']} rejected ({', '.join(failed)}), v{champion['version']} stays")
```

Output:

```text
No retrain (days=9, new=1200, thumbs_down=8%)
No retrain (days=16, new=300, thumbs_down=15%)
Retrained for quality drop: v8 rejected (safety not worse), v7 stays
Retrained for schedule: v9 promoted to champion
```

### 7.2 Code explanation

- trigger_reason returns None when there is too little reviewed data so the schedule alone never starts a pointless retrain.
- A quality drop (thumbs down rate above 12 percent) triggers early. A schedule of 30 days triggers routinely.
- passes_gates requires a real gain on the task and no safety drop and no big loss on old skills.
- In week three the candidate scores better on the task but slightly worse on safety so it is rejected and the champion stays. In week four every gate passes and version 9 is promoted.

### 7.3 Best coding practices

- Run the pipeline in an orchestrator such as Airflow or Kubeflow Pipelines or Prefect instead of a cron job on one machine.
- Freeze evaluation sets and version them. Never let them change silently between champion and candidate.
- Make promotion a registry operation such as moving an alias so rollback is one step.
- Alert a human when a candidate is rejected or the pipeline fails.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Apache Airflow and Prefect and Dagster for orchestrating the steps.
- Kubeflow Pipelines and managed options such as Vertex AI Pipelines and SageMaker Pipelines on cloud platforms.
- MLflow or W&B for tracking runs and the model registry for promotion.

### 8.2 Frameworks

Training steps usually call the same Trainer or TRL or Axolotl scripts from Module 16 with a config file so manual and automated runs behave the same.

### 8.3 Tools

Monitoring dashboards supply trigger signals. Data validation tools such as Great Expectations or simple custom checks catch empty or malformed batches before training.

### 8.4 When to use each

Use a retraining pipeline whenever a model faces evolving real-world data and needs to stay accurate over time without constant manual effort.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Retraining pipelines keep a model accurate and useful as real-world data evolves.
- They remove the need for constant manual re-fine-tuning effort.

### 9.2 Drawbacks

- Building reliable gates and data checks takes real engineering effort.
- Weak gates can ship a worse model automatically.
- Each retrain costs GPU time and reviewer time for new labels.

### 9.3 Trade-offs

Retraining pipelines trade upfront engineering investment for sustained low-effort model accuracy over the long term.

### 9.4 Common mistakes

- Promoting on one metric and missing a safety or old skills regression.
- Training only on new data and causing catastrophic forgetting.
- Training on unreviewed model outputs and creating a feedback loop.
- Not monitoring the pipeline itself so it silently stops running.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is champion versus candidate evaluation on frozen test sets with promotion through a model registry followed by a gradual rollout.

### 10.2 Optimization techniques

Combine scheduled and drift-triggered retraining for a robust pipeline that responds to both routine and unexpected data shifts.

### 10.3 Performance recommendations

Monitor the retraining pipeline itself not just the deployed model to catch silent failures in the automated process.

---

## 11. Real Company Usage

### 11.1 Google

Google's TFX paper and its MLOps guidance on Google Cloud describe continuous training pipelines with automated triggers and validation before a model is pushed to serving.

### 11.2 Uber

Uber has written publicly about Michelangelo its ML platform which supports scheduled retraining and model comparison before deployment.

### 11.3 Amazon and Microsoft

SageMaker Pipelines and Azure Machine Learning pipelines are managed services built for exactly this pattern including model registry steps with approval.

### 11.4 General industry pattern

Teams that fine-tune LLMs usually retrain on a schedule of weeks rather than days because human review of new examples is the slowest step.

### 11.5 Production architecture

A typical production system facing evolving data includes an automated retraining pipeline to maintain model accuracy over time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Combine the three code examples. Use the data builder to create a training set. Use the decision script with scores from a real small evaluation (for example exact match on 100 held out questions). Wrap both in the Airflow DAG or a simple Python script you can run daily.

### 12.2 Step-by-step implementation

1. Write collect_signals that reads counts of new reviewed examples and feedback rates from a file or database.
2. Write build_training_set with replay data and the leakage check.
3. Fake the training step at first and return a run ID. Replace it with a real LoRA run later.
4. Implement the three gates and print the promotion decision with reasons.

### 12.3 Production-ready approach

A production-ready approach uses an orchestration tool for scheduling validates every retrained model before promotion and monitors the pipeline itself for failures.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a silent pipeline failure that leaves the model stale and an evaluation set that leaked into training so the candidate looks better than it is. Another is an empty or tiny data batch after a source system change that still trains a model.

### 13.2 Debugging techniques

When a model seems outdated despite an expected retraining pipeline check whether the pipeline itself is actually running successfully.

### 13.3 Monitoring

Monitor the retraining pipeline's own health and execution history not just the resulting model's performance.

### 13.4 Logging

Log every retraining run's trigger reason results and promotion decision for full traceability.

### 13.5 Security

Validate and review new training data because the pipeline will learn whatever it receives. Attackers or spam can poison feedback data. Keep personal data out of training sets unless you have consent and a clear retention policy.

### 13.6 Cost optimization

Trigger retraining based on genuine need like detected drift rather than an unnecessarily frequent fixed schedule to control compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- A retraining pipeline automates trigger then data then training then evaluation then promotion.
- Gates on task score and safety and old skills keep automation from shipping a worse model.
- Replay data and frozen eval sets protect against forgetting and leakage.

### 14.2 Important points to remember

- Doing nothing should be the safe default when a gate fails.
- Monitor the pipeline itself and not only the deployed model.
- The next lesson covers deployment strategies for rolling out a promoted model safely.

### 14.3 Quick revision

A retraining pipeline keeps a fine-tuned model fresh by retraining on reviewed new data mixed with old data and promoting only a candidate that beats the champion on every gate. The next lesson covers deployment strategies.

