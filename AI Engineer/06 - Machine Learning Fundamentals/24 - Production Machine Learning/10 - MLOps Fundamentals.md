# MLOps Fundamentals

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/mlops-fundamentals

The previous lesson covered model versioning precisely tracking every individual piece of a model. This final lesson of the module and of classical machine learning as a whole ties every piece covered so far into one coherent practice: MLOps.

![Machine learning combined with DevOps practices to produce reliable production ML systems](../images/mlops-fundamentals/1785842644822-663100715.png)

*This is exactly what MLOps is: applying proven DevOps discipline to the specific challenges of running machine learning in production.*

---

## 1. Introduction

### 1.1 What is it?

MLOps short for machine learning operations is the discipline of applying reliable engineering practices like automation and testing and monitoring and versioning to the whole machine learning lifecycle. That lifecycle runs from data collection and training through deployment and monitoring and back to retraining.

MLOps borrows from DevOps but has extra problems DevOps never had. A normal service only breaks when its code changes. A model can get worse while its code stays exactly the same because the world it predicts keeps changing. Customer behaviour shifts after a price change or a festival sale or a new competitor. So MLOps must watch data and predictions in production and not only uptime and errors.

### 1.2 Why does it exist?

Building a good model is only part of the challenge. MLOps exists to ensure that model can be reliably developed deployed and maintained in production over time.

### 1.3 Why should you learn it?

MLOps is what separates a one-off impressive model demo from a genuinely reliable long-running production system that a business can actually depend on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-run hospital does not just have skilled doctors it has reliable processes for scheduling record-keeping and quality control that make good care consistently possible. MLOps provides this same kind of essential unglamorous but critical operational backbone for machine learning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company wants its machine learning systems to be as reliable and well-managed as its other critical software rather than fragile one-off projects held together by a single expert's manual effort. MLOps is exactly the set of practices that achieves this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without MLOps even an excellent model can fail in production due to poor deployment practices lack of monitoring or an inability to safely update it over time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Automation | Removing manual error prone steps from the ML lifecycle such as hand run training and copying model files |
| Reproducibility | The ability to recreate any past model version exactly from its code and data and settings |
| Continuous training (CT) | Retraining the model automatically on new data when a schedule or a monitoring alert fires |
| Data drift | The distribution of input features in production moves away from the training data |
| Concept drift | The relationship between inputs and the correct label changes so the same inputs now need different predictions |
| Quality gate | An automatic check that blocks a model from release if it misses a metric bar |
| Continuous improvement | An ongoing cycle of monitoring retraining and redeployment |

### 3.2 Fundamental principles

MLOps unites every practice covered in Modules 23 and 24 into one operational discipline: ML pipelines and data pipelines and feature stores and experiment tracking and the model registry and A/B testing and CI/CD and model versioning plus the monitoring and drift detection and retraining strategies from Model Deployment.

![Pipelines and feature stores experiment tracking and registry A/B testing and CI/CD monitoring and retraining with MLOps uniting every piece covered in this module](../images/mlops-fundamentals/1785755695648-771541230.png)

*This unification is exactly what MLOps means in practice: not a single tool but a coherent way of combining every practice covered in this module.*

### 3.3 Important components

- Automation of data pipelines and training and evaluation and deployment so no step depends on one person remembering it.
- Reproducibility through versioned code and data and models so any past model can be rebuilt.
- Quality gates and tests that block bad data and weak models before they reach users.
- Monitoring of data drift and prediction quality and latency in production.
- Continuous improvement where monitoring alerts trigger retraining that flows back through the same gates.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Develop and validate a model using well-tracked experiments.
> - Deploy it safely and automatically through a CI/CD pipeline.
> - Monitor its performance continuously in production.
> - Retrain and redeploy when monitoring signals it is needed restarting the cycle.

### 4.2 Internal processing

Internally a mature MLOps system is a set of connected services. An orchestrator such as Airflow or Kubeflow Pipelines runs the training pipeline. An experiment tracker records each run. A model registry stores approved versions. A CI/CD system deploys a registered version to a serving endpoint. A monitoring job compares live inputs and predictions against the training data and raises an alert that can start the training pipeline again.

### 4.3 Data flow

Training data and code flow into the training pipeline. A trained model flows into the registry and then to serving. Live requests and predictions flow into logs. Monitoring reads those logs and once ground truth labels arrive it computes live accuracy. Alerts flow back to the start and trigger a new training run.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

MLOps forms a continuous loop: developing and validating a model deploying it through CI/CD monitoring it in production and retraining when needed before the cycle begins again.

![Developing and validating deploying through CI/CD monitoring in production retraining when needed and looping back to develop and validate again](../images/mlops-fundamentals/1785755697234-636776910.png)

*This continuous loop is the complete lifecycle that MLOps is designed to manage reliably indefinitely.*

### 5.2 Component interaction

- MLOps is the overarching discipline connecting every single topic covered throughout this entire module.
- It builds on the model evaluation techniques from Modules 16 and 17 and the explainability tools from Module 22 to make confident deployment decisions.
- This closes out classical machine learning entirely. Deep learning covered next applies these same production lessons to neural networks.

### 5.3 Scalability considerations

With one model a person can watch a dashboard. With hundreds of models that is impossible. Teams then standardise: one shared pipeline template and one registry and one monitoring service with automatic alerts and clear ownership per model. Google Cloud's MLOps guide describes this growth as levels: level 0 is manual and level 1 automates training with a pipeline and level 2 adds CI/CD for the pipeline itself.

### 5.4 Where it fits in production

MLOps is not one single stage in production it is the overarching discipline that makes every stage of production machine learning reliable and sustainable.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful MLOps workflow for one model is experiment tracking plus a quality gate plus a registry. Section 7.1 shows this with MLflow. Every training run is logged and only a model that passes the bar gets a new version in the registry.

### 6.2 Intermediate example

Close the loop with monitoring. The script below trains and registers a model and then watches three weeks of simulated live data. It measures drift with the Population Stability Index (PSI) which compares how a feature is spread in training data and in live data. A common rule of thumb treats PSI above 0.2 as significant drift. When that happens the script retrains on recent data and sends the new model through the same quality gate.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score

rng = np.random.default_rng(0)


def make_data(n, shift=0.0):
    X = rng.normal(loc=shift, size=(n, 3))
    noise = rng.normal(scale=0.3, size=n)
    y = (X[:, 0] + X[:, 1] + noise > 2 * shift).astype(int)
    return X, y


def psi(expected, actual, bins=10):
    edges = np.quantile(expected, np.linspace(0, 1, bins + 1))
    edges[0], edges[-1] = -np.inf, np.inf
    e = np.histogram(expected, edges)[0] / len(expected)
    a = np.histogram(actual, edges)[0] / len(actual)
    e, a = np.clip(e, 1e-6, None), np.clip(a, 1e-6, None)
    return float(np.sum((a - e) * np.log(a / e)))


registry = []


def train_and_gate(X, y, X_eval, y_eval, min_accuracy=0.85):
    model = LogisticRegression().fit(X, y)
    acc = accuracy_score(y_eval, model.predict(X_eval))
    if acc >= min_accuracy:
        registry.append({"version": len(registry) + 1, "model": model, "accuracy": round(acc, 3)})
        print(f"registered v{len(registry)} with accuracy {acc:.3f}")
    else:
        print(f"rejected candidate with accuracy {acc:.3f}")
    return registry[-1]


X_train, y_train = make_data(2000)
X_val, y_val = make_data(500)
prod = train_and_gate(X_train, y_train, X_val, y_val)

for week, shift in [(1, 0.0), (2, 0.1), (3, 1.0)]:
    X_live, y_live = make_data(1000, shift)
    drift = psi(X_train[:, 0], X_live[:, 0])
    acc = accuracy_score(y_live, prod["model"].predict(X_live))
    print(f"week {week}: PSI {drift:.2f} live accuracy {acc:.3f}")
    if drift > 0.2:
        print("drift alert: retraining on recent data")
        X_new, y_new = make_data(2000, shift)
        X_new_val, y_new_val = make_data(500, shift)
        prod = train_and_gate(X_new, y_new, X_new_val, y_new_val)
        X_train = X_new

```

Output:

```text
registered v1 with accuracy 0.942
week 1: PSI 0.02 live accuracy 0.927
week 2: PSI 0.04 live accuracy 0.891
week 3: PSI 0.95 live accuracy 0.569
drift alert: retraining on recent data
registered v2 with accuracy 0.932
```

In week 3 the inputs shifted and accuracy fell to about 57 percent. PSI caught it without waiting for labels and the retrained v2 recovered. In real systems labels often arrive days later so drift metrics like PSI are the early warning and live accuracy confirms it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Organizations with mature MLOps practices can reliably manage hundreds of production models simultaneously something that would be practically impossible without the automation and discipline MLOps provides.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is experiment tracking and a quality gate and model registration with MLflow 3. It needs pip install mlflow. By default it stores runs in a local SQLite file mlflow.db in the working folder.

```python
import mlflow
import mlflow.sklearn
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

QUALITY_BAR = 0.80

X, y = make_classification(n_samples=2000, n_features=10, n_informative=6, random_state=42)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

mlflow.set_experiment("churn-model")
with mlflow.start_run():
    params = {"C": 1.0, "max_iter": 1000}
    model = make_pipeline(StandardScaler(), LogisticRegression(**params)).fit(X_train, y_train)
    accuracy = accuracy_score(y_test, model.predict(X_test))

    mlflow.log_params(params)
    mlflow.log_metric("accuracy", accuracy)

    if accuracy >= QUALITY_BAR:
        mlflow.sklearn.log_model(model, name="model", registered_model_name="churn-model")
        print(f"accuracy {accuracy:.3f}: passed the quality bar and was registered")
    else:
        print(f"accuracy {accuracy:.3f}: below the quality bar and not registered")

```

Output on the first run (MLflow also prints its own log lines such as Created version '1' of model 'churn-model'):

```text
accuracy 0.828: passed the quality bar and was registered
```

### 7.2 Code explanation

- mlflow.set_experiment groups runs and start_run opens one tracked run. log_params and log_metric record what was tried and how it scored.
- The if check is the quality gate. Only a model at or above QUALITY_BAR is logged and registered.
- registered_model_name makes MLflow create a new numbered version of churn-model in the model registry each time the gate passes. Without it log_model only saves the model inside the run.
- name="model" is the MLflow 3 argument. Older MLflow 2 code passed the same value as artifact_path.
- The data and split use fixed random_state values so the gate gives the same answer on every run.

### 7.3 Best coding practices

- Start with a small working end-to-end MLOps loop then gradually add sophistication as needs grow.
- Prioritize automation and monitoring early since retrofitting them onto a mature system is much harder.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MLflow for experiment tracking and the model registry and model packaging.
- DVC for data and model versioning alongside Git.
- Airflow and Kubeflow Pipelines and Prefect for orchestrating training and data pipelines.
- Evidently and whylogs for data drift and model quality monitoring.
- Feast as an open source feature store.

### 8.2 Frameworks

Cloud platforms such as Amazon SageMaker and Google Vertex AI and Azure Machine Learning bundle pipelines and tracking and registry and deployment and monitoring into one managed service.

### 8.3 Tools

Google Cloud's MLOps maturity levels and Microsoft's MLOps maturity model are two public frameworks teams use to check how automated their ML lifecycle is.

### 8.4 When to use each

A single model run by a small team does well with MLflow plus GitHub Actions plus a scheduled monitoring script. Add an orchestrator when pipelines have many dependent steps. Move to a managed cloud platform when you run many models and want fewer servers to maintain.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes machine learning systems reliable maintainable and trustworthy over the long term.
- Enables organizations to manage many models efficiently and confidently.

### 9.2 Drawbacks

- Requires significant upfront investment in tooling and process design.
- Can feel like overkill for very small single-model single-person projects.

### 9.3 Trade-offs

MLOps provides essential reliability and scalability for serious production systems. But it trades away some of the speed and simplicity of quick one-off experimentation.

### 9.4 Common mistakes

- Treating MLOps as a single tool to buy rather than a discipline combining many practices together.
- Skipping foundational practices like versioning and monitoring undermining the reliability MLOps is meant to provide.

---

## 10. Best Practices

### 10.1 Industry standards

Adopt MLOps practices incrementally starting with the highest-value pieces like versioning and monitoring then expanding over time.

### 10.2 Optimization techniques

Automate the most error-prone repetitive manual steps first since these offer the fastest return on investment.

### 10.3 Performance recommendations

Regularly review the full MLOps loop end to end ensuring monitoring signals genuinely and reliably trigger appropriate retraining and redeployment.

---

## 11. Real Company Usage

### 11.1 Google

Google engineers wrote Hidden Technical Debt in Machine Learning Systems (Sculley and others NeurIPS 2015) which showed that model code is a small part of a real ML system. Google Cloud later published its MLOps guide with maturity levels 0 to 2 and built TFX for production pipelines.

### 11.2 OpenAI

OpenAI publishes system cards for major model releases describing the evaluations run before deployment. That pre release evaluation step is the quality gate part of MLOps applied to large language models.

### 11.3 Meta

Meta described FBLearner Flow in 2016 as the internal platform used to train and evaluate models as reusable workflows across many product teams.

### 11.4 Netflix

Netflix built Metaflow and open sourced it in 2019 so data scientists could move workflows from prototype to scheduled production runs with versioning built in.

### 11.5 Uber and Amazon

Uber described its Michelangelo platform in 2017 covering data management and training and evaluation and deployment and monitoring of models in one system. Amazon offers SageMaker as a managed MLOps platform for its cloud customers.

### 11.6 Microsoft

Microsoft publishes an MLOps maturity model and offers Azure Machine Learning with pipelines and a registry and managed endpoints and integration with GitHub Actions.

### 11.7 Production architecture

Every mature production machine learning architecture is fundamentally an implementation of MLOps principles combining every practice covered in this module.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small but complete MLOps loop combining experiment tracking a quality gate versioning and a simple monitoring check.

### 12.2 Step-by-step implementation

1. Train a model while logging experiments with MLflow.
2. Only register models that pass a defined quality threshold.
3. Record the code and data version alongside the model.
4. Write a simple monitoring check that would flag a future performance drop.

### 12.3 Production-ready approach

A production-ready approach treats MLOps as an ongoing investment continuously strengthening automation monitoring and versioning as a system matures.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is building each practice in isolation. The team has a registry and a monitoring dashboard but no alert ever starts retraining so the loop never closes. Another is retraining automatically without a quality gate so a model trained on a bad data batch goes straight to production.

### 13.2 Debugging techniques

When a production model misbehaves walk the loop backwards. Check monitoring for drift in inputs. Check the registry for which version is live and when it changed. Check the training run of that version for its data hash and metrics. The first place the trail breaks is the piece of MLOps to strengthen.

### 13.3 Monitoring

Periodically assess the maturity of the full MLOps loop checking whether monitoring genuinely connects to retraining and redeployment.

### 13.4 Logging

Maintain comprehensive logs across every stage tracking deployment and monitoring tying them together for full lifecycle visibility.

### 13.5 Security

Apply consistent security and access control practices across every MLOps tool and stage not just the final production system.

### 13.6 Cost optimization

Invest in automation strategically prioritizing the most error-prone or expensive manual processes first for the best return.

---

## 14. Summary

### 14.1 Key takeaways

- MLOps unites pipelines tracking registries testing CI/CD monitoring and versioning into one coherent discipline.
- It is what makes machine learning systems reliable and maintainable long-term.
- It should be adopted incrementally starting with the highest-value practices.

### 14.2 Important points to remember

- MLOps is a discipline combining practices not a single tool.
- Connect individual practices into one coherent automated loop.
- Prioritize versioning and monitoring as foundational first steps.

### 14.3 Quick revision

MLOps ties together every practice covered in this module pipelines tracking registries testing CI/CD monitoring and versioning into one reliable continuous production discipline. This closes out classical machine learning entirely from first principles through to full production practice. Deep learning covered next applies these same hard-won production lessons to neural networks.

