# Retraining

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/retraining

The previous lesson covered real-time inference where a deployed model answers live requests within a strict latency budget. Once a model is live its accuracy slowly decays because the world it learned from keeps changing. This lesson covers retraining. It is the process of updating a deployed model with fresh data so that it stays accurate. It closes the production deep learning module.

![Fresh production data collected and used to retrain a model periodically keeping it accurate as the world changes](../images/retraining/1785844310866-209213389.png)

*This is exactly what retraining does: it keeps a deployed model accurate by periodically updating it with fresh data.*

---

## 1. Introduction

### 1.1 What is it?

Retraining means training a deployed model again on newer data and replacing the live version only if the new one is measurably better. The new version is often called the candidate or challenger. The live version is called the champion. Retraining can start from scratch or warm start from the champion's saved weights and continue training on fresh data.

### 1.2 Why does it exist?

Retraining exists because a model is a snapshot of the data it was trained on. Two kinds of change break that snapshot. Data drift (also called covariate shift) means the inputs change. A loan model trained on salaried applicants now sees many gig workers. Concept drift means the relationship between inputs and the label changes. A fraud pattern that was rare last year is common now. Either way the old weights no longer match reality and only new training data can fix that.

### 1.3 Why should you learn it?

Almost every production model needs a retraining plan. Interviewers for ML engineer roles regularly ask how you would decide when to retrain and how you would avoid shipping a worse model. Knowing the answer turns a one time project into a system that keeps working. It also connects the monitoring and drift detection ideas from the Machine Learning Fundamentals course to the deep learning tools in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A weather forecaster in Mumbai does not predict this year's monsoon using only data from ten years ago. Every season they update their models with the latest observations because rainfall patterns shift. A deployed model works the same way. Retraining feeds it recent data so its predictions match how the world looks today.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech app in Bengaluru uses a fraud model trained on last year's transactions. After UPI usage jumps during a festival season the model starts flagging many genuine payments and missing a new scam pattern. Monitoring shows precision falling week after week. Retraining on the last few months of labelled transactions fixes both problems. A validation gate makes sure the new model is better before it replaces the old one.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without retraining a model keeps degrading as real-world data drifts further from its training distribution. The decay is often silent. The model still returns confident predictions so nothing crashes. Only the business metrics quietly get worse until someone notices weeks later.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retraining | Training a deployed model again on newer data and replacing it only if the new version is better |
| Scheduled retraining | Retraining on a fixed timeline such as every night or every week |
| Triggered retraining | Retraining that starts when monitoring detects drift or a drop in a quality metric |
| Data drift | The distribution of inputs changes over time |
| Concept drift | The relationship between inputs and labels changes over time |
| Warm start | Starting retraining from the deployed model's weights instead of random weights |
| Catastrophic forgetting | A network losing what it learned on old data when trained only on new data |
| Champion and challenger | The live model and the newly retrained candidate that must beat it |

### 3.2 Fundamental principles

Something signals that the model is out of date. That signal is a calendar date for scheduled retraining or a monitoring alert for triggered retraining. A training job then builds a candidate from a fresh dataset. The candidate is evaluated against the champion on the same recent held-out data. It is promoted only if it wins by a clear margin and passes every other check such as latency and fairness slices.

![Drift detected in production triggering a retraining process fresh data updating the model and the updated model being deployed to production](../images/retraining/1785782889264-916931635.png)

*This full cycle from detecting drift to deploying an updated model is exactly how retraining closes the loop on maintaining production model performance.*

### 3.3 Important components

- A trigger that says retraining is needed. It can be a schedule or an alert from drift and quality monitoring as covered in the Drift Detection lesson of the Machine Learning Fundamentals course.
- A fresh labelled dataset that represents current conditions. Labels often arrive late. A loan default label may take months so the usable window is always behind real time.
- A training job that is fully reproducible with versioned code and data and fixed hyperparameters.
- An evaluation gate that compares champion and challenger on the same recent data and blocks a worse model.
- A rollout process such as shadow or canary deployment that can be rolled back quickly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Detect that the deployed model needs updating. Either the schedule fires or monitoring shows drift or a quality drop.
> - Build a fresh training set from a recent time window. Mix in a slice of older data so the model does not forget patterns that still matter.
> - Train the candidate. Warm start from the champion's weights with a lower learning rate or train from scratch when the change is large.
> - Evaluate champion and challenger on the same recent held-out data and on important slices.
> - Promote the candidate with a canary or shadow rollout. Keep the old version ready for rollback.

### 4.2 Internal processing

Internally retraining reuses the same training loop covered throughout this course. The main choices are what data to use and where to start. Warm starting from the champion is cheaper and converges in fewer epochs. Its risk is catastrophic forgetting where the network overwrites patterns that only appear in older data. Mixing a replay slice of older examples into the new training set is a simple and effective guard. Training from scratch on a larger combined window costs more but avoids carrying old mistakes forward.

### 4.3 Data flow

Production logs and freshly arrived labels flow into a feature and data store. A time-windowed snapshot of that store is versioned and fed to the training job. The job writes a candidate checkpoint and its metrics to a model registry. The evaluation gate reads both models from the registry. Only an approved candidate flows to the serving system and replaces the champion.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Scheduled retraining happens on a regular fixed timeline. Triggered retraining happens when drift or a performance drop is detected instead. These are two ways to decide when to retrain.

![Scheduled retraining happening on a regular fixed timeline and triggered retraining happening when drift or performance drop is detected as two ways to decide when to retrain](../images/retraining/1785782890734-494334156.png)

*Choosing between these two approaches or combining both is a key decision in designing a reliable retraining strategy.*

### 5.2 Component interaction

- Retraining responds to the monitoring and drift detection ideas from the Machine Learning Fundamentals course.
- It reuses the model serialization and serving techniques covered earlier in this module to ship the updated model.
- It closes the loop on the production lifecycle covered in this module from saving a model to serving it in batch and real time.

### 5.3 Scalability considerations

Retraining large deep learning models is expensive so frequency must match how fast the data really changes. Retraining a big recommender every hour is wasteful if user tastes change over weeks. Teams often fine-tune only the top layers or use incremental warm start runs to keep each cycle cheap. They save full retraining for larger shifts.

### 5.4 Where it fits in production

Retraining sits between monitoring and serving. It is usually an automated pipeline run by an orchestrator. Its output goes to a model registry rather than straight to production so that every promotion is reviewed by an evaluation gate and can be rolled back.

### 5.5 Shadow and canary rollout

A shadow deployment sends a copy of live traffic to the candidate but users only see the champion's answers. That lets you compare both on real requests with zero risk. A canary deployment then sends a small share of traffic such as five percent to the candidate. If its metrics stay healthy the share grows until it replaces the champion. If anything breaks traffic goes back to the champion at once.

---

## 6. Examples

### 6.1 Beginner example

Train a small network on old data. Shift the input distribution to simulate drift. Then measure how much accuracy the deployed model loses on the new data. The full runnable code is in section 7. Its first output line shows the drift: the deployed model scores only 0.875 on the shifted inputs.

### 6.2 Intermediate example

Wrap the same steps in a function that runs whenever a drift alert fires. It builds a training window from the last thirty days plus a sample of older data. It warm starts from the champion and promotes the candidate only if it beats the champion by at least one percentage point.

```python
def should_retrain(days_since_last, drift_score, accuracy_drop,
                   max_days=30, drift_limit=0.2, drop_limit=0.03):
    if days_since_last >= max_days:
        return "scheduled"
    if drift_score > drift_limit or accuracy_drop > drop_limit:
        return "triggered"
    return None

print(should_retrain(days_since_last=31, drift_score=0.05, accuracy_drop=0.0))
print(should_retrain(days_since_last=4, drift_score=0.31, accuracy_drop=0.01))
print(should_retrain(days_since_last=4, drift_score=0.05, accuracy_drop=0.01))
```

Output:

```text
scheduled
triggered
None
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Recommendation and ads ranking systems are the classic case. User interests change daily so these models are retrained very frequently. Meta's 2014 paper on predicting ad clicks reported that prediction accuracy dropped as the gap between training and serving days grew. That finding is why such systems retrain at least daily.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example in PyTorch. It trains a deployed model on old data. Then the input distribution shifts. It retrains a candidate by warm starting from the deployed weights on fresh data plus a replay slice of old data. Finally it promotes the candidate only if it wins on fresh validation data.

```python
import copy
import torch
import torch.nn as nn

torch.manual_seed(0)

def make_data(n, shift):
    x = torch.randn(n, 2) + torch.tensor([shift, 0.0])
    y = (x[:, 1] > torch.sin(2 * x[:, 0])).long()
    return x, y

def train(model, x, y, epochs, lr):
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    loss_fn = nn.CrossEntropyLoss()
    for _ in range(epochs):
        opt.zero_grad()
        loss = loss_fn(model(x), y)
        loss.backward()
        opt.step()
    return model

def accuracy(model, x, y):
    with torch.no_grad():
        return (model(x).argmax(dim=1) == y).float().mean().item()

old_x, old_y = make_data(2000, shift=0.0)
deployed = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 2))
train(deployed, old_x, old_y, epochs=300, lr=0.01)

new_x, new_y = make_data(2000, shift=2.5)
val_x, val_y = make_data(1000, shift=2.5)
old_val_x, old_val_y = make_data(1000, shift=0.0)

candidate = copy.deepcopy(deployed)
mix_x = torch.cat([new_x, old_x[:500]])
mix_y = torch.cat([new_y, old_y[:500]])
train(candidate, mix_x, mix_y, epochs=150, lr=0.005)

deployed_acc = accuracy(deployed, val_x, val_y)
candidate_acc = accuracy(candidate, val_x, val_y)
print(f"deployed on fresh data : {deployed_acc:.3f}")
print(f"candidate on fresh data: {candidate_acc:.3f}")
print(f"candidate on old data  : {accuracy(candidate, old_val_x, old_val_y):.3f}")

if candidate_acc >= deployed_acc + 0.01:
    torch.save(candidate.state_dict(), "candidate.pt")
    print("promote candidate")
else:
    print("keep deployed model")
```

Running it prints the following.

```text
deployed on fresh data : 0.875
candidate on fresh data: 0.944
candidate on old data  : 0.989
promote candidate
```

### 7.2 Code explanation

- make_data draws inputs around a centre that moves with shift. The labelling rule stays the same so this is data drift. The model now sees inputs it never saw during training.
- The deployed model is trained once on old data with shift 0.
- copy.deepcopy creates the candidate from the deployed weights. This is a warm start so it needs fewer epochs and a lower learning rate.
- mix_x adds 500 old examples to the fresh data. This replay slice protects against catastrophic forgetting. The candidate still scores 0.989 on old data.
- Both models are scored on the same fresh validation set. The candidate is promoted only if it wins by at least one percentage point.

### 7.3 Best coding practices

- Validate a retrained model on recent held-out data before it replaces the deployed version and never on its own training data.
- Version the data window and code used for each run so any model can be rebuilt.
- Keep a replay slice of older data when warm starting to avoid forgetting.
- Automate the pipeline but keep a promotion gate with clear numeric thresholds.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and Hugging Face Transformers for loading a saved checkpoint and continuing training on new data.
- Apache Airflow and Kubeflow Pipelines for scheduling retraining jobs or starting them from an alert.
- MLflow for tracking each run and holding champion and challenger versions in a model registry.
- Evidently AI for drift reports that can act as retraining triggers.

### 8.2 Frameworks

MLOps platforms such as Amazon SageMaker Pipelines and Vertex AI Pipelines package scheduling and training and model registration into one managed workflow. The MLOps for Deep Learning module that comes next covers the building blocks behind them.

### 8.3 Tools

Experiment tracking tools such as MLflow and Weights and Biases log metrics for every run. That makes the champion versus challenger comparison a simple query instead of a manual spreadsheet.

### 8.4 When to use each

Use scheduled retraining when data changes steadily and labels arrive on a predictable cycle. Use triggered retraining when changes are sudden such as a new product launch or a festival season. Many teams combine both with a regular schedule and an emergency trigger from drift monitoring.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Restores model accuracy as real-world data evolves over time.
- Keeps a production model relevant and useful long after its initial deployment.

### 9.2 Drawbacks

- Requires ongoing compute and a steady supply of fresh labelled data.
- Warm start runs can forget older patterns if no replay data is mixed in.
- A poorly validated retrain can ship a worse model or learn from corrupted fresh data.

### 9.3 Trade-offs

More frequent retraining keeps a model current but costs more compute and gives each run less new data to learn from. Warm starting is cheap but can carry old mistakes forward. Training from scratch is clean but slow. The right balance depends on how fast your data changes and how long labels take to arrive.

### 9.4 Common mistakes

- Not validating a retrained model before deploying it and shipping a regression.
- Evaluating the candidate on a random split that mixes old and new data instead of the most recent time window.
- Training only on the newest data and forgetting rare but important older patterns.
- Waiting too long to retrain after drift has already hurt users.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to combine a regular schedule with drift-triggered runs. Each candidate is compared with the champion on the same recent data. Promotion happens through a staged rollout such as shadow or canary so that it can be rolled back in minutes.

### 10.2 Optimization techniques

Warm start from the champion with a lower learning rate to cut training time. Retrain only the head of the network when the shift is small. Cache preprocessed features so each cycle does not repeat expensive data preparation.

### 10.3 Performance recommendations

Compare the retrained model with the previous version on a held-out set drawn from the most recent time window. Also check latency and memory because a retrain with a different architecture can quietly slow down serving.

---

## 11. Real Company Usage

### 11.1 Google

Google's TFX paper (Baylor et al. KDD 2017) describes continuous training pipelines that retrain models as new data arrives. It notes warm starting from previous model state to save compute and a validation step that blocks bad models from being pushed to serving.

### 11.2 OpenAI

OpenAI publishes dated model snapshots such as gpt-4o-2024-08-06. Each snapshot is a separately trained and evaluated version. Developers can pin an older snapshot while testing a newer one. This is the same champion and challenger idea applied at very large scale.

### 11.3 Meta

Meta's paper Practical Lessons from Predicting Clicks on Ads at Facebook (He et al. 2014) measured how ad click prediction quality falls as the training data gets older. It concluded that models should be retrained frequently and ideally daily.

### 11.4 Uber

Uber's Michelangelo platform blog posts describe models being retrained on a schedule and new versions being compared with the deployed one before they are promoted.

### 11.5 Amazon

Amazon SageMaker offers Model Monitor for detecting drift and SageMaker Pipelines for running a retraining workflow with a model registry and an approval step. These are the same building blocks described in this lesson.

### 11.6 Microsoft

Azure Machine Learning supports scheduled pipeline jobs and a model registry. Teams use these features to automate recurring retraining and to keep earlier model versions available for rollback.

### 11.7 Production architecture

A typical setup has an orchestrator that runs the retraining pipeline on a schedule or on a drift alert. The pipeline pulls a versioned data window and trains a candidate. It logs metrics and registers the model. An evaluation gate decides promotion and the serving layer swaps the champion with a canary rollout.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small retraining pipeline that simulates drift and warm starts a candidate on fresh data. It should validate the candidate against the deployed model and promote it only when it wins.

### 12.2 Step-by-step implementation

1. Train and save a model on an initial dataset. Treat it as the deployed champion.
2. Simulate drift by shifting the input distribution or changing the label rule.
3. Measure the champion on fresh validation data to see the drop.
4. Warm start a candidate from the champion and train on fresh data plus a replay slice of old data.
5. Compare both models on fresh validation data and on old data. Promote only if the candidate wins clearly.

### 12.3 Production-ready approach

Turn the steps into a pipeline job in Airflow or Kubeflow. Store each data window and model version. Register candidates in MLflow and add an automatic gate with numeric thresholds. Roll out through a canary and keep the champion ready for rollback.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating the candidate on data it was trained on. That makes it look far better than it is. Another is a label leak where the fresh window contains labels that were not available at prediction time.

### 13.2 Debugging techniques

If a retrained model underperforms check the fresh data first. Look at label quality and class balance and whether the window is long enough. Then compare learning curves with the original training run to spot a learning rate that is too high for a warm start.

### 13.3 Monitoring

Keep monitoring after deployment. Confirm that the drift metric that triggered retraining has settled and that business metrics have recovered.

### 13.4 Logging

Log the data window and dataset version and the code commit. Also log the trigger reason and the champion and challenger metrics for every run so any promotion can be audited later.

### 13.5 Security

Treat fresh training data as untrusted. Attackers can poison an automatically retrained model by feeding it crafted inputs or fake labels such as fraudsters marking their own scam payments as genuine. Check label sources and outlier rates before each run and remove sensitive personal data that the model does not need.

### 13.6 Cost optimization

Warm start runs and head-only fine-tuning from the Transfer Learning module cut compute per cycle. Retrain only as often as monitoring shows it is needed. Run jobs on spot or preemptible GPUs with checkpointing.

---

## 14. Summary

### 14.1 Key takeaways

- Retraining updates a deployed model with fresh data and replaces it only if the candidate is measurably better.
- It can run on a schedule or be triggered by drift and quality monitoring.
- Warm starting saves compute but needs replay data to avoid catastrophic forgetting.
- Always evaluate champion and challenger on the same recent held-out data.

### 14.2 Important points to remember

- This wraps up the production deep learning module which ran from model serialization to retraining.
- Drift detection and monitoring from the Machine Learning Fundamentals course decide when retraining should run.
- The next module covers MLOps for deep learning starting with data versioning.

### 14.3 Quick revision

Retraining refreshes a deployed model with recent data so it keeps up with data drift and concept drift. Warm start from the champion and mix in old data. Then promote only after the candidate beats the champion on recent held-out data. This wraps up the production deep learning module. The next module covers MLOps for deep learning starting with data versioning.

