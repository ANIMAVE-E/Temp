# Experiment Tracking

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/experiment-tracking

The previous lesson covered feature stores which keep features consistent and reusable. Experiment Tracking covers the habit of recording exactly which code and data and features and hyperparameters produced every result during model development.

![A training run with its parameters logged along with its metrics letting runs be compared side by side](../images/experiment-tracking/1785842636631-390560699.png)

*This is exactly what experiment tracking does: it records every run so different attempts can be compared fairly.*

---

## 1. Introduction

### 1.1 What is it?

Experiment tracking is the practice of recording every training run's inputs and outputs in one searchable place. Inputs are the hyperparameters and the code version (usually a Git commit) and the data version and the features used. Outputs are the metrics and artifacts such as the trained model file and plots. Each recorded training attempt is called a run and related runs are grouped into an experiment.

### 1.2 Why does it exist?

Data scientists often run dozens or hundreds of training attempts while developing a model. Two weeks later nobody remembers which notebook cell produced the best score or which version of the data it used. Experiment tracking exists so that every result can be compared fairly and reproduced exactly.

### 1.3 Why should you learn it?

Experiment tracking turns model development from a hard-to-reproduce process into an evidence-based one. It is also the input for the model registry in the next lesson because a model can only be promoted with confidence when you know exactly how it was built.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A scientist keeps a lab notebook that records the exact conditions of every experiment so a promising result can be reproduced later. Experiment tracking is that lab notebook for machine learning. The difference is that the code writes it automatically so nothing is forgotten.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team tried 50 hyperparameter combinations over three weeks. The best score in their chat messages was 0.94 but nobody can reproduce it. The data was refreshed in between and the winning run used an uncommitted change to the feature code. The team wants every run recorded with its settings and data version and code version so the best one can be found and rebuilt in minutes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without experiment tracking teams lose the settings behind their best results. They repeat work they already did and cannot explain to reviewers or auditors how the production model was produced.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Experiment | A named group of related runs such as all attempts at the churn model |
| Run | One execution of training with its own settings and results |
| Parameters | The hyperparameters and configuration used for a run |
| Metrics | Numeric results such as accuracy or loss. Can be logged once or at every step or epoch |
| Artifacts | Files produced by a run such as the model and plots and the exact training config |
| Tags | Free-form labels such as the dataset name or the Git commit or the person who ran it |
| Lineage | The full chain of code and data and parameters that produced a given model |

### 3.2 Fundamental principles

Experiment tracking logs every run's inputs (parameters and code version and data version) next to its outputs (metrics and artifacts). Because all runs share the same format they can be sorted and filtered and compared side by side. Comparing runs is only fair when they use the same evaluation data and the same metric so log those too.

![Hyperparameters used resulting metrics and code and data version all being logged with every run fully documented](../images/experiment-tracking/1785755261088-583073191.png)

*This comprehensive logging is what makes every past experiment fully reproducible and comparable later.*

### 3.3 Important components

- Run metadata such as parameters and tags and the code version and data version.
- Metrics recording how well the run performed. Training curves can be logged step by step.
- Artifacts such as the saved model and plots and the environment file.
- A tracking server or store that keeps all runs and a UI to compare them.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose an experiment name and start a run before training begins.
> - Log the hyperparameters and the Git commit and a data version or hash.
> - Train and log metrics on the same validation data as other runs and save the model as an artifact.
> - Sort and compare runs and pick the best one with its full lineage.

### 4.2 Internal processing

A tracking tool stores run metadata (parameters and metrics and tags) in a database and stores artifacts in file or object storage such as a local folder or S3. MLflow for example writes to a local folder or a database by default and can also send everything to a shared tracking server that the whole team uses. Many libraries offer autologging which captures parameters and metrics from popular frameworks automatically.

### 4.3 Data flow

Parameters and tags flow into the tracking store when a run starts. Metrics flow in during and after training and artifacts are uploaded at the end. Later the UI or an API query reads all runs back for comparison.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Without tracking finding the best of 50 runs means digging through scattered notes. With tracking results can be sorted and compared instantly and decisions rest on evidence instead of memory.

![Without tracking struggling to know which of 50 runs was actually the best with tracking sorting and comparing instantly and confident evidence-based decisions replacing guesswork](../images/experiment-tracking/1785755262514-811352430.png)

*This ability to instantly compare many experiments is the core value experiment tracking provides.*

### 5.2 Component interaction

- Experiment tracking records which features and feature versions from the feature store in the previous lesson each run used.
- It pairs naturally with the hyperparameter tuning in Module 19. Every Optuna trial or grid search candidate can be a logged run.
- The model registry covered next promotes the best run identified here into a managed production model.

### 5.3 Scalability considerations

Hyperparameter searches can produce thousands of runs. Tracking tools handle this with nested runs and search queries and by keeping large artifacts in object storage rather than in the metadata database.

### 5.4 Where it fits in production

Experiment tracking is mostly used during development. Automated retraining pipelines also log every run so each production model version links back to its training run.

---

## 6. Examples

### 6.1 Beginner example

The core idea fits in a few lines of Python. Each run is appended as one JSON line with its parameters and metrics. Finding the best run is then a query instead of a memory test.

```python
import json
import time
import uuid
from pathlib import Path


class RunLog:
    def __init__(self, path="runs.jsonl"):
        self.path = Path(path)

    def log_run(self, params, metrics, tags=None):
        record = {"run_id": uuid.uuid4().hex[:8], "time": time.time(),
                  "params": params, "metrics": metrics, "tags": tags or {}}
        with self.path.open("a") as f:
            f.write(json.dumps(record) + "\n")

    def runs(self):
        return [json.loads(line) for line in self.path.read_text().splitlines()]

    def best(self, metric):
        return max(self.runs(), key=lambda r: r["metrics"][metric])


log = RunLog()
log.path.unlink(missing_ok=True)
log.log_run({"model": "logreg", "C": 1.0}, {"accuracy": 0.912})
log.log_run({"model": "logreg", "C": 0.1}, {"accuracy": 0.897})
log.log_run({"model": "random_forest", "n_estimators": 200}, {"accuracy": 0.931})

best = log.best("accuracy")
print("runs logged:", len(log.runs()))
print("best params:", best["params"], "accuracy:", best["metrics"]["accuracy"])
```

```text
runs logged: 3
best params: {'model': 'random_forest', 'n_estimators': 200} accuracy: 0.931
```

Real tools add a UI and a shared server and artifact storage. But the data model of runs with parameters and metrics and tags is the same.

### 6.2 Intermediate example

Track a small hyperparameter search on a real dataset. Each run records its settings and a hash of the data and the mean and spread of the cross validation scores. Logging the standard deviation shows whether a winner is really better or just within noise.

```python
import hashlib
import itertools

import numpy as np
import pandas as pd
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import cross_val_score

X, y = load_breast_cancer(return_X_y=True)
data_version = hashlib.sha256(np.ascontiguousarray(X).tobytes()).hexdigest()[:10]

runs = []
for n_estimators, max_depth in itertools.product([50, 200], [3, None]):
    model = RandomForestClassifier(n_estimators=n_estimators, max_depth=max_depth, random_state=0)
    scores = cross_val_score(model, X, y, cv=5)
    runs.append({
        "n_estimators": n_estimators,
        "max_depth": str(max_depth),
        "data_version": data_version,
        "cv_mean": round(scores.mean(), 4),
        "cv_std": round(scores.std(), 4),
    })

table = pd.DataFrame(runs).sort_values("cv_mean", ascending=False)
print(table.to_string(index=False))
```

```text
 n_estimators max_depth data_version  cv_mean  cv_std
           50      None   6b202a2072   0.9631  0.0170
          200      None   6b202a2072   0.9596  0.0189
           50         3   6b202a2072   0.9543  0.0210
          200         3   6b202a2072   0.9543  0.0217
```

The top two runs differ by 0.0035 while their standard deviations are about 0.02. They are effectively tied. Without logged spread a team might pick one for no real reason.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An LLM fine-tuning team logs every run with the base model name and the dataset version and the learning rate and the LoRA rank. Loss curves are logged at every step so a diverging run can be stopped early. When a run wins on the evaluation set its config and adapter weights are already stored as artifacts and can be reproduced or registered without hunting through laptops.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using MLflow which is one of the most widely used open source trackers. It groups runs into a named experiment and logs parameters and tags and two metrics and the trained model for four configurations. Then it queries the best run. Install it with pip install mlflow and open the UI with the mlflow ui command.

```python
import mlflow
import mlflow.sklearn
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import cross_val_score, train_test_split

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)

mlflow.set_experiment("breast-cancer-rf")

for n_estimators in [50, 200]:
    for max_depth in [3, None]:
        params = {"n_estimators": n_estimators, "max_depth": max_depth, "random_state": 0}
        with mlflow.start_run(run_name=f"rf-{n_estimators}-{max_depth}"):
            mlflow.set_tag("dataset", "sklearn breast_cancer v1")
            mlflow.log_params(params)

            model = RandomForestClassifier(**params)
            cv_accuracy = cross_val_score(model, X_train, y_train, cv=5).mean()
            model.fit(X_train, y_train)

            mlflow.log_metric("cv_accuracy", cv_accuracy)
            mlflow.log_metric("test_accuracy", model.score(X_test, y_test))
            mlflow.sklearn.log_model(model, name="model")

best = mlflow.search_runs(order_by=["metrics.cv_accuracy DESC"], max_results=1)
print(best[["run_id", "params.n_estimators", "params.max_depth", "metrics.cv_accuracy"]])
```

### 7.2 Code explanation

- set_experiment groups the runs under one name. start_run opens a run with a readable run_name and gives it a unique run ID.
- log_params records all hyperparameters at once and set_tag records the dataset name. In a real project also tag the Git commit.
- cv_accuracy is used to choose between runs and test_accuracy is logged for reference only. Choosing by the test score would leak the test set into model selection.
- mlflow.sklearn.log_model stores the fitted model as an artifact of the run. Recent MLflow versions take name for the model's name and older ones used artifact_path.
- search_runs returns a pandas DataFrame of runs so the best one can be found in code as well as in the UI.

### 7.3 Best coding practices

- Log every run including failed and bad ones so the record has no gaps.
- Always log the code version and a data version or hash and not just hyperparameters.
- Compare runs only on the same validation data and metric.
- Use autologging where available and add the tags autologging cannot know such as the business goal of the experiment.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MLflow an open source tracker with a UI and model registry. Created by Databricks in 2018.
- Weights and Biases a hosted tracker with rich charts and team dashboards. Popular for deep learning and LLM training.
- TensorBoard for training curves especially with TensorFlow and PyTorch.
- Open source alternatives such as Aim and ClearML and DVC experiments.

### 8.2 Frameworks

Training frameworks plug into trackers directly. Hugging Face Trainer has a report_to setting for MLflow and Weights and Biases and TensorBoard. PyTorch Lightning has logger classes for each. Optuna has integrations that log every trial.

### 8.3 Tools

Tracking UIs show parallel coordinate plots and metric charts and side by side run diffs so you can see which parameter actually moved the metric.

### 8.4 When to use each

MLflow is a good default when you want an open source and self-hosted tracker with a registry. Weights and Biases suits teams that want a hosted service with strong visual comparison. TensorBoard is enough for watching training curves on one machine.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes comparing and reproducing past runs easy.
- Turns model development into an evidence-based process.
- Gives every production model a traceable lineage.

### 9.2 Drawbacks

- Needs discipline to log every relevant detail.
- Adds a little setup and a tracking server to maintain for teams.
- Large artifacts such as model checkpoints can grow storage costs quickly.

### 9.3 Trade-offs

Experiment tracking costs a few lines of code and some storage. In return a result found once can always be found and rebuilt again.

### 9.4 Common mistakes

- Logging only the runs that went well and leaving gaps in the record.
- Forgetting the data version so a run cannot be reproduced after the data changes.
- Picking a winner by the test score instead of the validation score.
- Declaring a winner from a difference smaller than the run-to-run noise.

---

## 10. Best Practices

### 10.1 Industry standards

Log every training run with parameters and metrics and the Git commit and the data version and the environment.

### 10.2 Optimization techniques

Name experiments by project and goal and tag runs consistently so they are easy to search later.

### 10.3 Performance recommendations

Archive old unsuccessful runs and clean up large artifacts you will never need again while keeping the metadata.

---

## 11. Real Company Usage

### 11.1 Databricks

Databricks created MLflow and released it as open source in 2018. It offers MLflow as a managed service inside its platform.

### 11.2 Netflix

Netflix's Metaflow automatically versions every run with its code and data and artifacts so any past result can be inspected and resumed.

### 11.3 Google Cloud

Google created TensorBoard for visualising training runs. Vertex AI Experiments on Google Cloud tracks parameters and metrics across runs.

### 11.4 Amazon SageMaker

Amazon SageMaker offers managed MLflow tracking servers so teams can log and compare runs without hosting MLflow themselves.

### 11.5 Microsoft Azure

Azure Machine Learning workspaces accept MLflow tracking calls directly so standard MLflow code logs runs into Azure.

### 11.6 Hugging Face

The Hugging Face Trainer can send logs to MLflow and Weights and Biases and TensorBoard through its report_to argument so every fine-tuning run is tracked.

### 11.7 Production architecture

A typical team setup runs a shared tracking server with a database for metadata and object storage for artifacts. Training scripts and automated pipelines log to it and the model registry links each production version back to its run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run several training experiments with different hyperparameters and track them so you can find and reproduce the best one.

### 12.2 Step-by-step implementation

1. Add tracking to a training script and log parameters and a data hash and the Git commit.
2. Run it with at least four hyperparameter combinations using cross validation.
3. Log the mean and standard deviation of the scores and save each model as an artifact.
4. Compare the runs and decide whether the best one is really better than the runner-up.

### 12.3 Production-ready approach

A production-ready approach logs every run from notebooks and pipelines alike to a shared tracking server and links registered models to their runs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting to log a critical setting such as the data version or a preprocessing flag. The run then cannot be fully reproduced later.

### 13.2 Debugging techniques

If a past result cannot be reproduced compare the logged parameters and Git commit and data hash with your current setup. Check random seeds and library versions next.

### 13.3 Monitoring

Review tracking records regularly to make sure every pipeline and teammate is logging the same minimum set of fields.

### 13.4 Logging

Treat the tracker as the system of record for training. Log parameters and metrics and code and data versions and the environment for every run.

### 13.5 Security

Trackers can hold data samples and business metrics and API keys hidden in logged configs. Restrict access and never log secrets as parameters.

### 13.6 Cost optimization

Keep metadata forever since it is small. Expire large artifacts such as intermediate checkpoints from runs you will never use.

---

## 14. Summary

### 14.1 Key takeaways

- Experiment tracking records every run's parameters and metrics and artifacts and lineage.
- It makes comparing and reproducing runs easy and reliable.
- Logging code and data versions matters as much as logging hyperparameters.

### 14.2 Important points to remember

- Log every run consistently.
- Choose winners by validation scores and consider the noise between runs.
- Tag runs with the Git commit and data version.

### 14.3 Quick revision

Experiment tracking records every training run's settings and results and turns model development into an organised evidence-based process. The next lesson covers the model registry which takes the best run identified here and manages it as a versioned production model.

