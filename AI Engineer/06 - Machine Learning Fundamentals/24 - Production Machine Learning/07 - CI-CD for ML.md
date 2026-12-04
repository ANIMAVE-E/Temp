# CI/CD for ML

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/ci-cd-for-ml

The previous lesson covered A/B testing proving a new model is genuinely better. CI/CD for ML covers how to automate the process of actually shipping that proven winning model safely and reliably.

![A code or model change going through automated tests and validation before being automatically deployed](../images/ci-cd-for-ml/1785842641581-525323630.png)

*This is exactly what CI/CD for ML does: it automates testing and deployment so changes ship safely and consistently.*

---

## 1. Introduction

### 1.1 What is it?

CI/CD stands for continuous integration and continuous delivery or deployment. For machine learning it means every change to code or data or the model itself is tested and validated and released by an automated pipeline instead of by hand.

Machine learning adds something normal software CI/CD does not have. A web app changes only when its code changes. A model can change when the code changes or when the training data changes or when someone retrains it. So an ML pipeline tests three things: the code (unit tests) the data (schema and quality checks) and the trained model (a quality gate on its metrics). Many teams also add continuous training (CT) where the pipeline retrains the model automatically on fresh data and sends the new model through the same checks.

### 1.2 Why does it exist?

Manually deploying model updates is slow risky and prone to human error. CI/CD exists to automate this entire process into a safe repeatable pipeline.

### 1.3 Why should you learn it?

CI/CD is standard practice in modern software engineering and applying it to machine learning is essential for any team shipping model updates regularly and safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An airport's pre-flight checklist ensures every single flight goes through the exact same safety checks before takeoff regardless of how experienced or tired the crew is. CI/CD gives model deployment this same disciplined consistent safety check every single time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants every model update to automatically pass a consistent set of tests and checks before reaching production removing the risk of a rushed error-prone manual deployment. CI/CD delivers exactly this consistent safety net.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without CI/CD every model deployment relies on a person remembering and correctly executing every necessary step manually that becomes increasingly risky as deployment frequency grows.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continuous integration (CI) | Every commit automatically runs tests on the code and checks on the data and model |
| Continuous delivery | Every change that passes the checks is packaged and ready to release. A person still clicks approve |
| Continuous deployment | Every change that passes the checks goes to production automatically with no manual approval |
| Continuous training (CT) | The pipeline retrains the model on new data and sends it through the same checks |
| Quality gate | A step that fails the pipeline if the candidate model misses a metric threshold or is worse than the production model |
| Pipeline | The automated sequence of steps a change moves through before deployment |
| Canary release | Sending a small share of traffic to the new model first and widening it only if it stays healthy |

### 3.2 Fundamental principles

CI/CD automates the entire path from a code or model change to a safely deployed production update running consistent tests and checks at every step along the way.

![A code change committed automated tests and validation automated build and packaging and automated controlled deployment](../images/ci-cd-for-ml/1785755513108-483389542.png)

*This automated chain of stages is exactly what CI/CD provides for every single change without exception.*

### 3.3 Important components

- Code tests checking that preprocessing and feature functions behave correctly.
- Data validation checking schema and missing values and value ranges before training uses the data.
- A model quality gate comparing the candidate model with a fixed minimum bar and with the current production model.
- The build stage packaging the code and model into a deployable artifact such as a Docker image or a model registry entry.
- Controlled deployment releasing the change safely through a canary or shadow rollout with a way to roll back.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer pushes a code change or new training data lands.
> - Fast unit tests run on the code and data validation runs on the data.
> - The pipeline trains or loads the candidate model and evaluates it on a fixed held out test set.
> - The quality gate compares its metrics with a minimum bar and with the production model. A failure stops the pipeline here.
> - A passing model is packaged and registered in the model registry with its version and metrics.
> - The model is rolled out to a small share of traffic first and then to everyone if monitoring stays healthy.

### 4.2 Internal processing

Internally a CI/CD system such as GitHub Actions listens for events like a push or a pull request or a schedule. Each event starts a workflow made of jobs and each job runs its steps on a runner machine. If any step exits with a non zero code the job fails and the jobs that depend on it never start. This is how a failing quality gate blocks deployment: the validation script simply exits with code 1.

### 4.3 Data flow

A change moves through stages in order: tests then data checks then training and evaluation then packaging then deployment. Each stage passes artifacts to the next one such as the trained model file and a metrics JSON file. Production only receives the artifact that survived every stage.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Manual deployment is one tired mistake away from disaster while an automated pipeline runs the same careful steps every single time. This consistency is what lets confidence replace anxiety around every deployment.

![Manual deployment being one tired mistake away from disaster an automated pipeline running the same careful steps every single time and confidence replacing anxiety](../images/ci-cd-for-ml/1785755514456-384746795.png)

*This shift from anxious manual deployment to confident automated deployment is exactly the value CI/CD provides.*

### 5.2 Component interaction

- CI/CD automates deploying the winning model identified through A/B testing covered in the previous lesson.
- It relies on the serialization and inference pipeline concepts from Module 23 because the pipeline ships a saved model plus its preprocessing.
- It registers passing models in the model registry covered earlier in this module.
- Model versioning covered next tracks which exact version moves through this automated pipeline at any given time.

### 5.3 Scalability considerations

Training a large model inside every commit check is too slow and too costly. Teams split the work. Fast checks such as unit tests and a tiny smoke training run on a small data sample run on every commit in a few minutes. Full training and evaluation run on a schedule or when new data arrives often on GPU runners or a separate training platform. Caching installed packages and datasets between runs keeps the pipeline quick.

### 5.4 Where it fits in production

CI/CD is the standard expected mechanism through which any model change actually reaches production in a mature machine learning organization.

---

## 6. Examples

### 6.1 Beginner example

Write small tests for the preprocessing code and let the pipeline run them on every commit. These tests catch bugs like a scaling function that produces NaN for a constant column.

```python
import numpy as np


def scale_features(x):
    x = np.asarray(x, dtype=float)
    std = x.std(axis=0)
    std[std == 0] = 1.0
    return (x - x.mean(axis=0)) / std


def test_output_shape_matches_input():
    x = np.random.default_rng(0).normal(size=(50, 3))
    assert scale_features(x).shape == (50, 3)


def test_constant_column_does_not_create_nan():
    x = np.ones((10, 2))
    assert not np.isnan(scale_features(x)).any()

```

Running pytest on this file reports 2 passed. If someone later breaks scale_features the CI run turns red before the change can merge.

### 6.2 Intermediate example

Add a quality gate script that trains the candidate model and compares it with a minimum bar and with the production model. It is shown in full in section 7.1. The key idea is that the script ends with sys.exit when a check fails and that non zero exit code fails the CI job.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common production setup: a pull request runs unit tests and data checks in a few minutes. Merging to main triggers full training on a GPU runner. The new model is evaluated on a frozen test set and compared with the production model. If it passes it is registered and released as a canary to 5 percent of traffic. Monitoring watches error rate and prediction drift for an hour before the rollout widens to 100 percent.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a GitHub Actions workflow with three jobs. Tests run first. Validation runs only if tests pass. Deployment runs only if validation passes and only on the main branch.

```yaml
name: ML Model CI/CD

on:
  push:
    branches: [main]
  pull_request:

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: pytest tests/

  validate:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: python validate_model.py

  deploy:
    needs: validate
    if: github.ref == 'refs/heads/main' && github.event_name == 'push'
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v5
      - run: python deploy_model.py
```

And here is validate_model.py the quality gate the validate job runs. It trains a candidate model on a built in scikit-learn dataset and compares it with the metrics of the production model stored in production_metrics.json.

```python
import json
import sys
from pathlib import Path

from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, f1_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

MIN_ACCURACY = 0.90
MAX_DROP_VS_PRODUCTION = 0.01

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, random_state=42, stratify=y
)

model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
model.fit(X_train, y_train)
pred = model.predict(X_test)
candidate = {
    "accuracy": round(accuracy_score(y_test, pred), 4),
    "f1": round(f1_score(y_test, pred), 4),
}

prod_file = Path("production_metrics.json")
production = json.loads(prod_file.read_text()) if prod_file.exists() else {"accuracy": 0.0}

print("candidate:", candidate)
print("production:", production)

if candidate["accuracy"] < MIN_ACCURACY:
    sys.exit("FAIL: accuracy is below the minimum bar")
if candidate["accuracy"] < production["accuracy"] - MAX_DROP_VS_PRODUCTION:
    sys.exit("FAIL: candidate is worse than the production model")

print("PASS: model can be deployed")

```

With no production_metrics.json file the output is:

```text
candidate: {'accuracy': 0.986, 'f1': 0.9889}
production: {'accuracy': 0.0}
PASS: model can be deployed
```

If production_metrics.json contains {"accuracy": 0.997} the candidate is more than 0.01 worse so the script prints the lines below and exits with code 1 and the deploy job never runs:

```text
candidate: {'accuracy': 0.986, 'f1': 0.9889}
production: {'accuracy': 0.997}
FAIL: candidate is worse than the production model
```

### 7.2 Code explanation

- The workflow runs on every pull request and every push to main. needs: makes validate wait for test and deploy wait for validate.
- validate_model.py is the quality gate. It exits with code 1 when the model misses the bar and GitHub Actions treats that as a failed job.
- The if: condition stops pull requests from deploying. Only a push to main can reach the deploy job.
- environment: production lets you add a required reviewer in the repository settings. That turns continuous deployment into continuous delivery with a manual approval.

### 7.3 Best coding practices

- Always include a model validation step in the pipeline not just standard code tests.
- Fix random seeds and use a frozen test set so the quality gate gives the same answer for the same model.
- Compare against the production model and not only a fixed number so slow quality loss is caught.
- Design the pipeline to halt immediately and clearly report failure at any stage rather than continuing silently.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- GitHub Actions and GitLab CI and Jenkins are general purpose CI/CD platforms that run your test and validation scripts.
- MLflow tracks experiments and holds a model registry that a pipeline can promote models through.
- DVC versions data and models alongside Git so a pipeline can pull the exact dataset for a commit.
- Kubeflow Pipelines and TFX and Amazon SageMaker Pipelines and Azure Machine Learning pipelines orchestrate training and evaluation steps at larger scale.

### 8.2 Frameworks

Managed platforms such as SageMaker and Azure Machine Learning and Vertex AI can be triggered from GitHub Actions or their own CI tools so the same pipeline idea runs on cloud training infrastructure.

### 8.3 Tools

Pipeline visualization dashboards commonly show the current status of every stage in a CI/CD run making failures easy to spot and diagnose.

### 8.4 When to use each

Start with GitHub Actions or GitLab CI plus a validation script like the one above. Add a model registry when more than one model version is live. Move to Kubeflow or a managed pipeline service when training needs GPUs or runs longer than a CI runner allows.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes deployment consistent safe and far less prone to human error.
- Enables teams to ship updates faster and more confidently.

### 9.2 Drawbacks

- Requires upfront investment to design and build the pipeline properly.
- A poorly designed pipeline can create a false sense of safety if tests are inadequate.

### 9.3 Trade-offs

CI/CD provides essential consistency and safety for deployment. But it trades away some of the quick ad hoc flexibility of manual one-off deployments.

### 9.4 Common mistakes

- Building a CI/CD pipeline without meaningful model validation tests creating a false sense of safety.
- Continuing to deploy manually alongside an automated pipeline undermining its consistency guarantee.

---

## 10. Best Practices

### 10.1 Industry standards

Route every model and code change through the CI/CD pipeline never deploying manually outside this process.

### 10.2 Optimization techniques

Include meaningful model performance validation not just standard code tests as a required pipeline stage.

### 10.3 Performance recommendations

Design deployments to roll out gradually where possible limiting the blast radius of any unexpected issue.

---

## 11. Real Company Usage

### 11.1 Google

Google engineers published The ML Test Score (Breck and others 2017) a rubric of tests for data and model and infrastructure and monitoring before ML systems go to production. Google Cloud's MLOps guidance describes levels of automation where level 2 is a full CI/CD pipeline that builds and tests and deploys the training pipeline itself.

### 11.2 OpenAI

OpenAI open sourced its Evals framework in 2023 for running repeatable evaluation suites against models. Running a fixed eval suite before every release is the same quality gate idea that an ML CI pipeline applies.

### 11.3 Meta

Meta described FBLearner Flow in a 2016 engineering blog post as the platform that lets engineers build training and evaluation workflows as reusable pipelines across the company.

### 11.4 Netflix

Netflix built and open sourced Metaflow in 2019 to take data science workflows from a laptop prototype to scheduled production runs with versioned code and data.

### 11.5 Amazon

Amazon offers SageMaker Pipelines and SageMaker Projects with templates that connect model building to CI/CD so a commit can trigger training and evaluation and approval and deployment.

### 11.6 Microsoft

Microsoft documents how Azure Machine Learning works with GitHub Actions and Azure Pipelines to train and register and deploy models from a repository.

### 11.7 Production architecture

Mature production machine learning architectures route every deployment through an automated CI/CD pipeline as standard practice.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple CI/CD pipeline that automatically tests and validates a model before allowing deployment.

### 12.2 Step-by-step implementation

1. Write a small test suite for a training script.
2. Write a model validation script checking performance against a threshold.
3. Configure a CI/CD pipeline that runs tests and validation on every commit.
4. Confirm the pipeline blocks deployment when a test or validation check fails.

### 12.3 Production-ready approach

A production-ready approach routes every single model change through a well-tested CI/CD pipeline with no manual deployment exceptions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include tests too weak to catch real problems and a quality gate that compares on a test set that keeps changing. Another frequent bug is training serving skew where the pipeline tests one version of the preprocessing code while production runs another. Unseeded training also makes the gate flaky because the same commit passes once and fails the next time.

### 13.2 Debugging techniques

If a bad deployment reaches production despite CI/CD review the pipeline's tests and validation checks to identify the gap that let it through.

### 13.3 Monitoring

Monitor the CI/CD pipeline's own success and failure rate over time alongside the health of what it deploys.

### 13.4 Logging

Log every pipeline run's stages results and the exact change that was deployed for full auditability.

### 13.5 Security

Restrict who can modify the CI/CD pipeline configuration itself since it controls what ultimately reaches production.

### 13.6 Cost optimization

Run cheap checks first so expensive training only starts when tests pass. Cache dependencies and datasets between runs. Use a small data sample for smoke training on pull requests and keep full GPU training for merges or schedules.

---

## 14. Summary

### 14.1 Key takeaways

- CI/CD automates testing validating and deploying model and code changes.
- It replaces risky error-prone manual deployment with a safe repeatable process.
- It is standard expected practice for any team shipping updates regularly.

### 14.2 Important points to remember

- Include meaningful model validation not just code tests.
- Route all deployments through the pipeline never manually.
- Roll out changes gradually to limit potential impact.

### 14.3 Quick revision

CI/CD automates the path from a validated model change to safe production deployment replacing risky manual steps with a consistent repeatable pipeline. The next lesson covers model versioning precisely tracking which exact version moves through this pipeline at any given time.

