# ML Pipelines

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/ml-pipelines

The previous module got a trusted model into production and showed how to monitor it and retrain it. This module builds the larger systems that keep it running well over the long term. It starts with ML pipelines: the automated chain that connects every stage from raw data to a deployed model.

![Raw data flowing through feature engineering training evaluation and deployment as one pipeline](../images/ml-pipelines/1785842631315-118727734.png)

*This is exactly what an ML pipeline is: an automated sequence carrying data all the way from raw form to a deployed model.*

---

## 1. Introduction

### 1.1 What is it?

An ML pipeline is an automated sequence of steps that turns raw data into a validated and deployable model. Typical steps are data ingestion and data validation and feature engineering and training and evaluation and a quality gate and finally saving or registering the model. The same code runs in the same order every time a model is built or retrained.

The word pipeline is used at two levels. Inside one model a scikit-learn Pipeline chains preprocessing and the estimator into a single object so that exactly the same transformations run at training time and prediction time. Across a whole workflow an orchestrator such as Airflow or Kubeflow Pipelines runs separate steps as tasks in a graph with scheduling and retries and logs. This lesson covers both.

### 1.2 Why does it exist?

Manually repeating every training step by hand is slow and error-prone. Someone forgets to rescale a column or trains on last week's file or skips the evaluation. ML pipelines exist to turn this into one consistent workflow that anyone on the team can rerun and get the same result.

### 1.3 Why should you learn it?

ML pipelines are the backbone of production machine learning. The retraining strategies from the previous lesson only work if retraining is a single reliable command. Every topic in this module (data pipelines and feature stores and experiment tracking and model registries) plugs into the pipeline.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car assembly line moves every car through the same stations in the same order. Each station has a quality check and a faulty part stops the line before it reaches the next station. An ML pipeline works the same way. Data moves through fixed steps and a failed check stops the run before a bad model can be shipped.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A telecom team in Pune retrains its churn model every month from a notebook. The steps live in one engineer's head and take a full day. When that engineer is on leave the model is not refreshed for three months. The team wants retraining to be one command that any teammate can run with the same result.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an ML pipeline every model update means repeating a long manual sequence. Mistakes and inconsistencies become almost certain and nobody can say exactly how the current production model was built.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pipeline step | One distinct stage of the workflow such as validation or training. Also called a task or component |
| DAG | Directed acyclic graph. The map of which steps depend on which others |
| Orchestration | Scheduling and running the steps in the right order with retries and logs |
| Artifact | Any output a step produces such as a cleaned dataset or a trained model file or a metrics report |
| Quality gate | A check that stops the pipeline if a condition fails such as accuracy below a threshold |
| Reproducibility | Running the pipeline again with the same code and data and settings gives the same result |

### 3.2 Fundamental principles

An ML pipeline chains every stage of the machine learning workflow so that each step runs in the correct order with the same code every time. Each step takes artifacts from earlier steps and produces its own. Checks between steps stop bad data or a bad model from moving forward.

![Data ingestion preprocessing and feature engineering model training and validation and deployment and monitoring chained together in sequence](../images/ml-pipelines/1785755009241-310023956.png)

*This chained sequence represents the complete lifecycle that an ML pipeline automates from end to end.*

### 3.3 Important components

- Pipeline steps such as ingestion and validation and feature engineering and training and evaluation.
- An orchestrator that runs the steps in dependency order on a schedule or trigger.
- Artifacts and metadata that record what each step produced and from which inputs.
- Quality gates that stop the run when data or model quality is not good enough.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write each stage as a separate function or component with clear inputs and outputs.
> - Connect the stages so that each one's output feeds the next one.
> - Add validation checks on the data and a quality gate on the model.
> - Let an orchestrator run the pipeline on a schedule or trigger and alert on failure.

### 4.2 Internal processing

An orchestrator reads the DAG and starts a step only when all the steps it depends on have finished successfully. Independent steps can run in parallel. Failed steps can be retried a few times before the run is marked as failed. Many orchestrators also cache step outputs so an unchanged step is skipped on the next run.

### 4.3 Data flow

Raw data enters at the first step. It is validated and turned into features. The features train a model and the model is evaluated on held-out data. If the evaluation passes the gate the model artifact and its metadata are saved for deployment.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Manual steps are error-prone and hard to repeat exactly. An automated pipeline is consistent and repeatable every time. Pipelines turn a fragile manual process into a reliable one.

![Manual steps being error-prone and hard to repeat exactly an automated pipeline being consistent and repeatable every time and pipelines turning a fragile process into a reliable one](../images/ml-pipelines/1785755010584-95845606.png)

*This reliability gain is exactly why ML pipelines are considered essential infrastructure for any serious production system.*

### 5.2 Component interaction

- ML pipelines connect topics from across this course from feature engineering in Module 4 to deployment in Module 23.
- They are what the retraining strategies from the previous module actually call when a retrain is triggered.
- Data pipelines covered next take a deeper look at the data-moving part of this larger workflow.

### 5.3 Scalability considerations

Pipelines scale by running independent steps in parallel and by moving heavy steps such as feature computation or training onto larger machines or a cluster. Caching unchanged steps keeps repeated runs fast.

### 5.4 Where it fits in production

The ML pipeline is the automated backbone of a production ML system. Data pipelines feed it and the experiment tracker and model registry record what it produces.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful pipeline is a scikit-learn Pipeline. Because the scaler lives inside the pipeline cross_val_score refits it on each training fold only. Scaling the whole dataset before splitting would leak information from the test folds into training.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True)

pipeline = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
scores = cross_val_score(pipeline, X, y, cv=5)

print("Steps:", [name for name, _ in pipeline.steps])
print("Fold accuracy:", scores.round(3))
print(f"Mean accuracy: {scores.mean():.3f}")
```

```text
Steps: ['standardscaler', 'logisticregression']
Fold accuracy: [0.982 0.982 0.974 0.974 0.991]
Mean accuracy: 0.981
```

### 6.2 Intermediate example

Orchestrators run steps in order and stop at the first failure. This plain Python runner shows the idea behind tools like Airflow. Each step reads and writes a shared context. A failed validation stops the run so training never sees bad data.

```python
def ingest(ctx):
    ctx["rows"] = [
        {"amount": 120, "label": 0},
        {"amount": 9800, "label": 1},
        {"amount": 450, "label": 0},
        {"amount": ctx["bad_amount"], "label": 0},
    ]


def validate(ctx):
    bad = [r for r in ctx["rows"] if r["amount"] <= 0]
    if bad:
        raise ValueError(f"{len(bad)} rows have a non-positive amount")


def train(ctx):
    fraud = [r["amount"] for r in ctx["rows"] if r["label"] == 1]
    ctx["threshold"] = min(fraud) / 2


def evaluate(ctx):
    hits = sum((r["amount"] > ctx["threshold"]) == bool(r["label"]) for r in ctx["rows"])
    ctx["accuracy"] = hits / len(ctx["rows"])


PIPELINE = [ingest, validate, train, evaluate]


def run(steps, **params):
    ctx = dict(params)
    for step in steps:
        try:
            step(ctx)
        except Exception as error:
            print(f"FAILED at {step.__name__}: {error}. Later steps skipped.")
            return None
        print(f"ok {step.__name__}")
    return ctx


result = run(PIPELINE, bad_amount=300)
print("threshold:", result["threshold"], "accuracy:", result["accuracy"])
run(PIPELINE, bad_amount=-50)
```

```text
ok ingest
ok validate
ok train
ok evaluate
threshold: 4900.0 accuracy: 1.0
ok ingest
FAILED at validate: 1 rows have a non-positive amount. Later steps skipped.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank runs a nightly fraud pipeline in Airflow. One task pulls yesterday's transactions. The next validates the schema and row counts. Then features are built and the model is retrained and scored on the latest week. A gate compares the new model with the current one and only a passing model is registered. Any failed task alerts the on-call engineer and the old model keeps serving.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training pipeline for a churn model. It validates the data and builds features with a ColumnTransformer and trains and evaluates and saves the model only if it passes a quality gate. It also saves metadata so the run can be traced later.

```python
import hashlib
import json

import joblib
import numpy as np
import pandas as pd
import sklearn
from sklearn.compose import ColumnTransformer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler


def load_data(seed=0, n=3000):
    rng = np.random.default_rng(seed)
    df = pd.DataFrame({
        "tenure_months": rng.integers(1, 60, n),
        "monthly_bill": rng.normal(499, 150, n).round(0),
        "plan": rng.choice(["prepaid", "postpaid"], n),
        "city_tier": rng.choice(["tier1", "tier2", "tier3"], n),
    })
    logit = 1.5 - 0.06 * df["tenure_months"] + 0.8 * (df["plan"] == "prepaid") + 0.3 * (df["city_tier"] == "tier3")
    df["churned"] = (rng.random(n) < 1 / (1 + np.exp(-logit))).astype(int)
    return df


def validate_data(df):
    required = {"tenure_months", "monthly_bill", "plan", "city_tier", "churned"}
    missing = required - set(df.columns)
    if missing:
        raise ValueError(f"missing columns: {missing}")
    if df.isna().any().any():
        raise ValueError("null values found")
    return df


def build_pipeline():
    features = ColumnTransformer([
        ("num", StandardScaler(), ["tenure_months", "monthly_bill"]),
        ("cat", OneHotEncoder(handle_unknown="ignore"), ["plan", "city_tier"]),
    ])
    return Pipeline([("features", features), ("model", LogisticRegression(max_iter=1000))])


def run_pipeline(min_auc=0.70, out_path="churn_pipeline.joblib"):
    df = validate_data(load_data())
    data_hash = hashlib.sha256(pd.util.hash_pandas_object(df).values.tobytes()).hexdigest()[:12]
    X, y = df.drop(columns="churned"), df["churned"]
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42, stratify=y)

    pipeline = build_pipeline().fit(X_train, y_train)
    auc = roc_auc_score(y_test, pipeline.predict_proba(X_test)[:, 1])
    print(f"rows={len(df)} data_hash={data_hash} test_auc={auc:.3f}")

    if auc < min_auc:
        print("Gate failed. Model not saved.")
        return None
    joblib.dump(pipeline, out_path)
    meta = {"data_hash": data_hash, "test_auc": round(auc, 3), "sklearn": sklearn.__version__}
    with open(out_path + ".json", "w") as f:
        json.dump(meta, f)
    print("Gate passed. Saved", out_path)
    return pipeline


pipeline = run_pipeline()
new_customer = pd.DataFrame([{"tenure_months": 3, "monthly_bill": 399, "plan": "prepaid", "city_tier": "tier3"}])
print("churn probability:", pipeline.predict_proba(new_customer)[0, 1].round(3))
```

```text
rows=3000 data_hash=3ab92036bc87 test_auc=0.781
Gate passed. Saved churn_pipeline.joblib
churn probability: 0.914
```

### 7.2 Code explanation

- Each stage is a function: load_data and validate_data and build_pipeline and run_pipeline. Each can be tested on its own.
- ColumnTransformer scales the numeric columns and one-hot encodes the categories inside one Pipeline. The saved file therefore contains preprocessing and model together and serving cannot apply different transformations.
- The gate checks test AUC against min_auc and refuses to save a weak model.
- The metadata file records a hash of the training data and the metric and the scikit-learn version so anyone can tell exactly what produced this artifact.
- The synthetic data has a real pattern (short tenure and prepaid plans churn more) so the metric means something. Training on random labels would give a score near chance.

### 7.3 Best coding practices

- Version control the pipeline code together with its configuration and not just the trained model.
- Put data checks before training and a quality gate before saving.
- Make each step deterministic with fixed random seeds so reruns give the same result.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn Pipeline and ColumnTransformer for preprocessing and model steps inside one object.
- Apache Airflow and Prefect and Dagster for general workflow orchestration.
- Kubeflow Pipelines and TFX and ZenML and Metaflow for ML-focused pipelines with artifact tracking.

### 8.2 Frameworks

Cloud platforms offer managed pipeline services such as Vertex AI Pipelines and Amazon SageMaker Pipelines and Azure Machine Learning pipelines. They run steps in containers and record artifacts and lineage.

### 8.3 Tools

Orchestrators show each pipeline as a graph with the status of every step. A red step points straight at the failure and its logs.

### 8.4 When to use each

Use a scikit-learn Pipeline inside every model regardless of size. Add a simple scheduled script when retraining becomes regular. Move to a full orchestrator when there are many steps or many models or a team that needs retries and alerts and run history.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes the model lifecycle consistent and repeatable.
- Enables automated retraining without manual steps.
- Prevents training and serving from applying different preprocessing.

### 9.2 Drawbacks

- Requires upfront effort to design and test.
- A bug in the pipeline repeats on every future run.
- A full orchestrator adds infrastructure that a small project may not need yet.

### 9.3 Trade-offs

ML pipelines give consistency and automation. They trade away some of the quick flexibility of an exploratory notebook. Many teams explore in notebooks and move the code into pipeline steps once the approach is settled.

### 9.4 Common mistakes

- Fitting a scaler or encoder on the full dataset before splitting which leaks test information into training.
- Building a pipeline without tests so a bug silently affects every future run.
- Saving the model without its preprocessing so serving transforms inputs differently.

---

## 10. Best Practices

### 10.1 Industry standards

Move a model into an automated and tested pipeline as soon as it is retrained more than once.

### 10.2 Optimization techniques

Add validation checkpoints between major steps so problems stop where they start.

### 10.3 Performance recommendations

Design steps to be independently testable and cache steps whose inputs did not change.

---

## 11. Real Company Usage

### 11.1 Google

Google described TFX in a 2017 KDD paper as its production ML platform. It chains data validation and transformation and training and model analysis and serving into one pipeline. TFX is open source today.

### 11.2 Uber

Uber's 2017 Michelangelo blog described one platform that manages data and training and evaluation and deployment for many teams. It is one of the best known public examples of an internal ML pipeline platform.

### 11.3 Meta

Facebook introduced FBLearner Flow in 2016 as the workflow system that lets engineers build and rerun ML pipelines as graphs of reusable steps.

### 11.4 Netflix

Netflix built Metaflow to take data science workflows from a laptop to production and open sourced it in 2019.

### 11.5 Airbnb

Apache Airflow started at Airbnb in 2014 to schedule data workflows and is now one of the most widely used orchestrators for ML pipelines.

### 11.6 Spotify

Spotify engineering wrote in 2019 about standardising its ML workflows on TFX and Kubeflow Pipelines to make training pipelines repeatable.

### 11.7 Production architecture

A production setup keeps pipeline code in Git and runs it in containers through an orchestrator. Each run reads data from the data pipeline or feature store and logs metrics to an experiment tracker and registers a passing model in the model registry.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an automated ML pipeline that ingests data and validates it and trains a model and gates it on quality and saves it with metadata.

### 12.2 Step-by-step implementation

1. Write a load function and a validation function that fails on missing columns or nulls.
2. Put preprocessing and the model into one scikit-learn Pipeline with a ColumnTransformer.
3. Add a quality gate that refuses to save a model below a chosen metric.
4. Save the pipeline with joblib together with a metadata file and rerun it to confirm the result is identical.

### 12.3 Production-ready approach

A production-ready approach wraps these steps in an orchestrator with a schedule and retries and alerts. It logs every run to an experiment tracker and registers passing models.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a silent failure in an early step such as an empty extract that only surfaces as a confusing error much later during training.

### 13.2 Debugging techniques

When a pipeline gives unexpected results check each step's output in order from the first step. Compare row counts and column lists and summary statistics with the last good run.

### 13.3 Monitoring

Monitor every step's success and duration and not just the final outcome. A step that suddenly takes ten times longer is often an early sign of a data problem.

### 13.4 Logging

Log the inputs and outputs and parameters of every step and keep a run ID that ties them together.

### 13.5 Security

Give each step access only to the data and secrets it actually needs. Keep credentials in a secret manager and never in pipeline code.

### 13.6 Cost optimization

Skip steps whose inputs have not changed and process only new data where possible.

---

## 14. Summary

### 14.1 Key takeaways

- An ML pipeline automates the path from raw data to a validated model.
- A scikit-learn Pipeline keeps preprocessing and model together and prevents leakage.
- Orchestrators run steps in order with retries and logs and stop at the first failure.

### 14.2 Important points to remember

- Add validation checks between steps and a quality gate before saving.
- Test each step on its own.
- Save metadata with every model so you can trace how it was built.

### 14.3 Quick revision

An ML pipeline automates the complete journey from raw data to a validated model and turns a fragile manual process into a reliable repeatable one. The next lesson looks closely at data pipelines which move and clean the data that this larger workflow depends on.

