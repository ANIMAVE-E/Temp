# CI-CD

*AI Engineer › Deep Learning Fundamentals › MLOps for Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/ci-cd

The previous lesson covered data versioning which records exactly which version of data trained each model. This lesson covers CI/CD. It automates the testing and deployment steps needed to ship machine learning changes safely.

![A code or model change going through automated build test and deploy shipped safely and consistently](../images/ci-cd/1785844355142-37892677.png)

*This is exactly what CI/CD does: it automates building testing and deploying changes so they ship safely and consistently.*

---

## 1. Introduction

### 1.1 What is it?

CI/CD stands for continuous integration and continuous delivery or deployment. Continuous integration means every change pushed to the repository is built and tested automatically. Continuous delivery means every change that passes is packaged and ready to release with one approval. Continuous deployment goes one step further and releases it automatically. In machine learning the pipeline tests not only code but also data and the trained model's quality.

### 1.2 Why does it exist?

CI/CD exists because manual releases are slow and easy to get wrong. Someone forgets to run the tests or deploys the wrong checkpoint or skips the accuracy check on a Friday evening. Machine learning adds more ways to fail because a change in data or hyperparameters can silently make a model worse even when all the code works. An automated pipeline runs the same checks every time.

### 1.3 Why should you learn it?

Every ML engineering team uses some form of CI/CD and interviewers expect you to explain how you would stop a worse model from reaching production. Knowing how to write tests for models and a quality gate is a practical skill you will use from your first week in a job.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An assembly line automatically checks each product for defects before it ships rather than relying on someone manually inspecting every single item. CI-CD works the same way for software and models automatically checking changes before they get deployed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Hyderabad edtech team retrains its answer grading model whenever the data team adds new labelled answers. One engineer copies the new checkpoint to the server by hand. One day a checkpoint trained with a bad learning rate gets copied and grading accuracy drops for two days before anyone notices. A CI/CD pipeline would have trained and evaluated the model automatically and refused to deploy it because it scored below the live model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without CI-CD teams would rely on manual inconsistent processes for testing and deploying changes increasing the risk of errors reaching production.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continuous integration (CI) | Automatically building and testing every change pushed to the repository |
| Continuous delivery | Every passing change is packaged and ready to release with a manual approval |
| Continuous deployment | Every passing change is released automatically with no manual step |
| Continuous training (CT) | Automatically retraining a model in a pipeline when code data or a schedule says so |
| Pipeline | The ordered set of automated jobs a change goes through |
| Quality gate | A check that blocks deployment if the model misses a metric threshold |
| Runner | The machine that executes pipeline jobs. GPU training needs a GPU runner |
| Artifact | A file produced by a job such as model.pt or metrics.json that later jobs use |

### 3.2 Fundamental principles

A change is pushed. Fast tests check the code. The model is trained on a pinned data version and evaluated. A quality gate compares it with thresholds and with the live model. Only a passing model is packaged and deployed.

![A code change being committed automated tests running automatically the model being trained and validated and a passing model being deployed automatically](../images/ci-cd/1785783075268-649953402.png)

*This automated sequence of stages is exactly what a CI-CD pipeline handles replacing manual error-prone processes.*

### 3.3 Important components

- Unit tests for code such as data loaders and preprocessing functions.
- Model tests such as output shape checks and an overfit one batch test that prove the training loop can learn.
- Data checks such as schema row count and label balance on the pinned data version.
- A quality gate that compares the new model's metrics with fixed thresholds and with the production model.
- A deployment step usually with a manual approval or a canary rollout and a rollback plan.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer opens a pull request with a code config or data version change.
> - CI runs fast tests on code and model within a few minutes.
> - After merge the pipeline pulls the pinned data version trains the model and writes metrics.
> - The quality gate compares metrics with thresholds and with the live model and fails the run if any check fails.
> - A passing model is stored as an artifact or in the model registry and deployed after approval often as a canary first.

### 4.2 Internal processing

Each job runs on a fresh runner machine. It checks out the code installs dependencies and runs its steps. If any command exits with a non zero code the job fails and every job that depends on it is skipped. That is why a validation script only needs to call sys.exit(1) to block a deployment. Jobs pass files to each other as artifacts because each runner starts empty.

### 4.3 Data flow

Code and the small data metadata files flow from git into the pipeline. The pipeline pulls the actual data from remote storage using the versioning tool from the previous lesson. Training produces a model file and a metrics file. The gate reads the metrics. The deploy job takes the model file to the serving system or model registry.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A manual process is slow error-prone and inconsistent. An automated pipeline is fast consistent and reliable. CI-CD replaces manual processes with this kind of automation.

![A manual process being slow error-prone and inconsistent and an automated pipeline being fast consistent and reliable with CI-CD replacing manual processes with automation](../images/ci-cd/1785783076871-115602594.png)

*This shift from manual to automated processes is exactly the value CI-CD brings to machine learning teams.*

### 5.2 Component interaction

- CI/CD pipelines pull data with the data versioning tools from the previous lesson and can register models in a model registry as covered in the Machine Learning Fundamentals course.
- They automate the model serialization serving and retraining steps from the Production Deep Learning module.
- Training jobs in the pipeline can scale up using distributed and multi-GPU training covered in the next lessons.

### 5.3 Scalability considerations

Standard CI runners such as the default GitHub hosted machines have no GPU. Fast tests and small training runs fit there. Full deep learning training usually runs on a self hosted GPU runner or the pipeline triggers a training job on a cloud platform and waits for its metrics. Caching pip packages and datasets keeps each run fast.

### 5.4 Where it fits in production

CI/CD sits between development and production. Google's MLOps guide describes maturity levels from manual training to fully automated pipelines with continuous training and most teams move up those levels step by step.

---

## 6. Examples

### 6.1 Beginner example

Start with tests that run on every pull request. Save the model definition in model.py and these tests in tests/test_model.py. The overfit one batch test is a classic deep learning check. If a model cannot drive the loss close to zero on 8 examples something in the training loop is broken.

```python
import torch.nn as nn


def build_model(num_features=8, num_classes=3):
    return nn.Sequential(nn.Linear(num_features, 32), nn.ReLU(), nn.Linear(32, num_classes))
```

```python
import torch
import torch.nn as nn

from model import build_model


def test_output_shape():
    model = build_model()
    out = model(torch.randn(4, 8))
    assert out.shape == (4, 3)


def test_no_nan_in_output():
    model = build_model()
    out = model(torch.randn(16, 8))
    assert not torch.isnan(out).any()


def test_can_overfit_one_batch():
    torch.manual_seed(0)
    model = build_model()
    x, y = torch.randn(8, 8), torch.randint(0, 3, (8,))
    opt = torch.optim.Adam(model.parameters(), lr=0.01)
    loss_fn = nn.CrossEntropyLoss()
    for _ in range(200):
        opt.zero_grad()
        loss = loss_fn(model(x), y)
        loss.backward()
        opt.step()
    assert loss.item() < 0.05
```

Running pytest prints 3 passed. The first two tests catch shape and NaN bugs and the third catches broken loss functions wrong labels or a missing optimizer step.

### 6.2 Intermediate example

Next add a quality gate. Training writes metrics.json and validate_model.py fails the pipeline if accuracy is below a threshold or worse than production or if latency is too high.

```python
import json
import sys

THRESHOLDS = {"accuracy": 0.90, "p95_latency_ms": 50.0}

with open("metrics.json") as f:
    metrics = json.load(f)

failures = []
if metrics["accuracy"] < THRESHOLDS["accuracy"]:
    failures.append(f"accuracy {metrics['accuracy']:.3f} is below {THRESHOLDS['accuracy']}")
if metrics["accuracy"] < metrics["production_accuracy"]:
    failures.append(f"accuracy {metrics['accuracy']:.3f} is worse than production {metrics['production_accuracy']:.3f}")
if metrics["p95_latency_ms"] > THRESHOLDS["p95_latency_ms"]:
    failures.append(f"p95 latency {metrics['p95_latency_ms']} ms is above {THRESHOLDS['p95_latency_ms']} ms")

if failures:
    for message in failures:
        print("FAIL:", message)
    sys.exit(1)
print("PASS: model can be deployed")
```

With metrics.json set to {"accuracy": 0.934, "production_accuracy": 0.921, "p95_latency_ms": 31.5} it prints:

```text
PASS: model can be deployed
```

With {"accuracy": 0.912, "production_accuracy": 0.921, "p95_latency_ms": 64.0} it prints the lines below and exits with code 1 so the deploy job never runs:

```text
FAIL: accuracy 0.912 is worse than production 0.921
FAIL: p95 latency 64.0 ms is above 50.0 ms
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common setup runs unit and model tests on every pull request in a few minutes. After merge to main the pipeline retrains on the pinned data version on a GPU runner. If the quality gate passes the model is registered and released to 5 percent of traffic as a canary. A human approves the full rollout after checking live metrics.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete GitHub Actions workflow saved as .github/workflows/ml-pipeline.yml. It tests every pull request and on pushes to main it trains validates and deploys the model. The train.py and deploy_model.py scripts are your own project scripts.

```yaml
name: ml-pipeline

on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: pytest tests/

  train-and-validate:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements.txt
      - run: dvc pull data/training_data.csv.dvc
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
      - run: python train.py --data data/training_data.csv --out model.pt --metrics metrics.json
      - run: python validate_model.py
      - uses: actions/upload-artifact@v4
        with:
          name: model
          path: |
            model.pt
            metrics.json

  deploy:
    needs: train-and-validate
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: actions/download-artifact@v4
        with:
          name: model
      - run: python deploy_model.py --model model.pt
```

### 7.2 Code explanation

- The on block runs the pipeline for every pull request and for pushes to main.
- The test job sets up Python with pip caching installs requirements and runs pytest. The earlier version used actions/checkout@v3 which is outdated so this uses v4.
- train-and-validate starts only if tests pass because of needs: test. It pulls the pinned data version with dvc pull using AWS keys stored as repository secrets and never written in the file.
- validate_model.py exits with code 1 when the gate fails which stops the workflow before deploy.
- upload-artifact and download-artifact pass model.pt and metrics.json between jobs because each job runs on a fresh machine.
- The deploy job runs only for pushes to main and uses a production environment where you can require a manual approval in the repository settings.

### 7.3 Best coding practices

- Keep pull request tests fast so developers get feedback in minutes.
- Pin the data version and random seeds so pipeline runs are reproducible.
- Compare the new model with the production model not just with a fixed threshold.
- Store secrets in the CI secret store and never in the repository.
- Pin library versions in requirements.txt so a new release cannot break the pipeline silently.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- GitHub Actions GitLab CI and Jenkins for running pipelines.
- pytest for code and model tests.
- DVC and CML from Iterative for pulling versioned data and posting metric reports on pull requests.
- MLflow for logging metrics and registering models from the pipeline.

### 8.2 Frameworks

Kubeflow Pipelines SageMaker Pipelines Vertex AI Pipelines and Azure ML pipelines run multi step training workflows on cloud GPUs. A CI tool often triggers these and waits for the result.

### 8.3 Tools

Great Expectations and Pandera check data against a schema before training. Docker images make the training and serving environment the same in CI and production.

### 8.4 When to use each

Use a general CI tool such as GitHub Actions for tests gates and deployment. Use a managed ML pipeline service when training needs large GPUs or many steps and let the CI tool trigger it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches issues early through automated testing and validation.
- Makes deployment fast consistent and less error-prone than manual processes.

### 9.2 Drawbacks

- Setting up a robust CI-CD pipeline requires upfront investment and maintenance.
- Poorly designed validation checks can either miss real issues or block valid changes unnecessarily.

### 9.3 Trade-offs

CI-CD requires upfront setup effort but it pays off through faster more reliable deployments over the life of a project.

### 9.4 Common mistakes

- Having no model quality gate so a worse model is deployed automatically.
- Running full GPU training on every pull request which makes feedback slow and costly.
- Not pinning data versions so the same commit trains different models on different days.
- Comparing the new model only with a fixed threshold and never with the live model.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to run code and model tests on every pull request and to train evaluate and gate on merge. Deployment to production usually needs either a manual approval or a canary with automatic rollback.

### 10.2 Optimization techniques

Cache dependencies and datasets between runs. Run independent jobs in parallel. Use a tiny dataset sample for pull request training checks and save full training for merges or schedules.

### 10.3 Performance recommendations

Review thresholds after each release. If production accuracy improves the gate should rise with it or it will allow small regressions to slip through.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's guide MLOps Continuous delivery and automation pipelines in machine learning describes three levels from manual process to CI/CD with automated pipelines and continuous training.

### 11.2 GitHub

GitHub Actions is used by many open source ML projects. Repositories such as Hugging Face Transformers run large test suites on every pull request using GitHub Actions and other CI services.

### 11.3 Iterative

Iterative the company behind DVC created CML which posts model metrics and plots as comments on pull requests so reviewers can see the effect of a change before merging.

### 11.4 Uber

Uber's engineering blog describes its Michelangelo platform where models are trained in managed pipelines evaluated and then deployed through a controlled release process.

### 11.5 Amazon

Amazon SageMaker Projects provide CI/CD templates that connect a git repository with SageMaker Pipelines and the SageMaker Model Registry including a manual approval step before deployment.

### 11.6 Microsoft

Azure Machine Learning integrates with GitHub Actions and Azure DevOps so pipelines can train register and deploy models from a git workflow.

### 11.7 Production architecture

A typical production design has a CI tool that runs tests on pull requests and triggers training on merge. A pipeline service trains on GPUs and writes metrics. A gate decides promotion. A registry stores approved models and the serving layer rolls them out as a canary.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple CI-CD pipeline that tests and validates a model before automatically deploying it.

### 12.2 Step-by-step implementation

1. Create a repo with model.py and the three tests from section 6 and confirm pytest passes locally.
2. Add the GitHub Actions workflow and push a pull request to see the test job run.
3. Write a tiny train.py that trains on a small CSV and writes model.pt and metrics.json.
4. Add validate_model.py and make one run fail on purpose by raising the threshold.
5. Add the deploy job with a production environment that needs your approval.

### 12.3 Production-ready approach

A production-ready approach adds data checks before training registers every passing model with its data version and code commit and deploys through a canary with automatic rollback if live metrics drop.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include tests that pass on a developer laptop but fail in CI because of unpinned library versions or a missing data file. Another is a gate that reads an old metrics.json left over from a previous run so a failed training job looks like a pass.

### 13.2 Debugging techniques

Read the log of the first failed step since later steps are skipped. Rerun the same command locally with the same pinned versions. For flaky model tests fix random seeds and loosen tolerances that are too tight.

### 13.3 Monitoring

Track pipeline duration failure rate and how often the quality gate blocks a model. A gate that never fails may be too loose and one that always fails may be too strict.

### 13.4 Logging

Log the code commit data version metrics and gate decision for every run so any deployed model can be traced back to the run that produced it.

### 13.5 Security

Store cloud keys as CI secrets or better use short lived credentials through OIDC. Protect the main branch and require approval for the production environment so nobody can deploy by pushing directly.

### 13.6 Cost optimization

Run full GPU training only on merges or on a schedule. Use small data samples for pull request checks and shut down self hosted GPU runners when they are idle.

---

## 14. Summary

### 14.1 Key takeaways

- CI/CD automatically tests packages and deploys changes and in ML it also tests data and model quality.
- A quality gate compares the new model with thresholds and the live model and blocks deployment if it fails.
- Pinned data versions and seeds make pipeline runs reproducible.

### 14.2 Important points to remember

- Always include a model quality gate in a machine learning pipeline.
- Keep pull request checks fast and run heavy training on merge or schedule.
- The next lesson covers distributed training which spreads training across many GPUs or machines.

### 14.3 Quick revision

CI/CD automates testing validation and deployment of machine learning changes so only models that pass a quality gate reach users. The next lesson covers distributed training which lets a pipeline train large models faster by using many GPUs or machines.

