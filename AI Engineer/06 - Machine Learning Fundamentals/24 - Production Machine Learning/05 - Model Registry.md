# Model Registry

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-registry

The previous lesson covered experiment tracking which records every training run. The Model Registry covers what happens next. The winning run's model is stored as a numbered version with a clear label that says which version is serving production right now.

![A trained model versioned and stored centrally promoted through stages from staging to production](../images/model-registry/1785842638242-136449549.png)

*This is exactly what a model registry does: it centrally tracks model versions and their progress toward production.*

---

## 1. Introduction

### 1.1 What is it?

A model registry is a central catalogue of trained models. Each registered model (such as fraud_detector) has numbered versions. Each version points to its stored model file and links back to the training run that produced it with its metrics and data version. The registry also records which version is approved for production so there is one authoritative answer to the question of what is live.

Registries mark that status in one of two ways. The older style uses fixed stages such as Staging and Production and Archived. Newer registries use aliases and tags. An alias is a movable named pointer such as champion or challenger that points to exactly one version. Serving code loads the model by alias so promotion and rollback are just a matter of moving the pointer. MLflow deprecated its stages in version 2.9 in favour of aliases and tags.

### 1.2 Why does it exist?

Without a central record teams lose track of which model file is actually running. Was it model_final_v2.pkl or model_final_v2_fixed.pkl? A model registry removes this confusion and makes promotion and rollback controlled steps that anyone can audit.

### 1.3 Why should you learn it?

A model registry is a foundational piece of MLOps. It connects experiment tracking on one side to deployment and A/B testing and CI/CD on the other.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library catalogue records every edition of a book and which edition is on the shelf right now. When a new edition arrives the catalogue entry is updated and the old edition is kept in the archive in case someone needs it. A model registry does the same for model versions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A payments company sees a spike in blocked transactions at 2 AM. The on-call engineer needs to know which fraud model version is live and when it was deployed and which data it was trained on. Then the engineer needs to roll back to the previous version in minutes. Without a registry that means searching Slack messages and S3 folders.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a model registry teams make mistakes about which version is deployed. Debugging and audits and rollback all become slow and risky.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Registered model | A named entry in the registry such as fraud_detector that groups all its versions |
| Model version | One specific trained model under that name. Numbered 1 and 2 and 3 and so on |
| Alias | A movable named pointer such as champion that points to exactly one version |
| Stage | The older fixed status labels such as Staging and Production and Archived. Deprecated in MLflow |
| Tags | Key value labels on a version such as validation passed or approved by |
| Promotion | Pointing the production alias at a new version after it passes checks |
| Lineage | The link from a version back to the run and code and data that produced it |

### 3.2 Fundamental principles

A model registry tracks every model version through its life. A version is registered from a training run and checked and tagged. It is promoted by moving an alias to it and eventually replaced when a newer version takes the alias. Old versions are kept so rollback is always possible.

![Staging as newly registered and under review production as approved and actively serving and archived as replaced by a newer version](../images/model-registry/1785755342938-431872320.png)

*The diagram uses the classic stage names. Modern registries express the same lifecycle with aliases such as challenger and champion and with tags.*

### 3.3 Important components

- Registered models and their numbered versions.
- Aliases or stages that say which version serves production.
- Metadata and tags that link each version to its run and record approvals.
- Storage for the model artifacts that versions point to.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Register the model from a finished training run so the version links back to that run.
> - Run validation checks and tag the version with the results.
> - Promote it by moving the champion alias to the new version once it passes.
> - Keep the previous version so rollback is a single alias change.

### 4.2 Internal processing

Internally a registry stores metadata in a database (names and versions and aliases and tags and run IDs) and points to model files in artifact storage such as S3. The model files themselves are the serialized artifacts covered with pickle and joblib in Module 23. Serving code asks the registry to resolve an alias such as champion to a version and then loads that version's files.

### 4.3 Data flow

A model flows from a tracked training run into the registry as a new version. Checks add tags. Promotion moves the alias. Serving resolves the alias at startup or on reload and loads the matching artifact.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Without a registry it can be unclear which file is actually live in production. With a registry there is one authoritative answer.

![Without a registry being unclear which file is actually live with a registry having one clear authoritative answer and no more confusion about what is deployed](../images/model-registry/1785755344532-853118727.png)

*This single source of truth is exactly what a model registry is designed to provide.*

### 5.2 Component interaction

- The model registry takes the best run from experiment tracking covered in the previous lesson.
- Its artifacts are the serialized models from the pickle and joblib lessons in Module 23.
- A/B testing covered next compares a challenger version with the current champion on live traffic before promotion.

### 5.3 Scalability considerations

A registry may hold hundreds of models with dozens of versions each. Keep artifacts in object storage and keep the registry database small. Use access control so only automated pipelines or approved people can move production aliases.

### 5.4 Where it fits in production

The model registry sits between development and deployment. Training pipelines write to it and deployment pipelines and serving systems read from it.

---

## 6. Examples

### 6.1 Beginner example

The core of a registry is small. Versions are numbered and aliases point to versions. Promotion and rollback are both just a change of pointer.

```python
class ModelRegistry:
    def __init__(self):
        self.versions = {}
        self.aliases = {}

    def register(self, name, artifact_uri, run_id, metrics):
        versions = self.versions.setdefault(name, [])
        version = len(versions) + 1
        versions.append({"version": version, "uri": artifact_uri, "run_id": run_id, "metrics": metrics})
        return version

    def set_alias(self, name, alias, version):
        self.aliases[(name, alias)] = version

    def get_by_alias(self, name, alias):
        version = self.aliases[(name, alias)]
        return self.versions[name][version - 1]


registry = ModelRegistry()
v1 = registry.register("fraud_detector", "s3://models/fraud/run_a1", "a1", {"auc": 0.91})
registry.set_alias("fraud_detector", "champion", v1)

v2 = registry.register("fraud_detector", "s3://models/fraud/run_b7", "b7", {"auc": 0.93})
registry.set_alias("fraud_detector", "challenger", v2)
print("serving:", registry.get_by_alias("fraud_detector", "champion"))

registry.set_alias("fraud_detector", "champion", v2)
print("after promotion:", registry.get_by_alias("fraud_detector", "champion")["version"])

registry.set_alias("fraud_detector", "champion", v1)
print("after rollback:", registry.get_by_alias("fraud_detector", "champion")["version"])
```

```text
serving: {'version': 1, 'uri': 's3://models/fraud/run_a1', 'run_id': 'a1', 'metrics': {'auc': 0.91}}
after promotion: 2
after rollback: 1
```

### 6.2 Intermediate example

An automated promotion gate. Each new model is registered with its AUC on a fixed evaluation set and is promoted only if it beats the current champion by a minimum margin. A worse model is registered for the record but never served.

```python
import tempfile
from pathlib import Path

import joblib
from sklearn.datasets import make_classification
from sklearn.ensemble import GradientBoostingClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.model_selection import train_test_split

X, y = make_classification(n_samples=4000, n_features=20, n_informative=6, weights=[0.9], random_state=0)
X_train, X_eval, y_train, y_eval = train_test_split(X, y, test_size=0.3, random_state=0, stratify=y)

store = Path(tempfile.mkdtemp())
registry = {"versions": [], "champion": None}


def register(model, note):
    version = len(registry["versions"]) + 1
    path = store / f"fraud_v{version}.joblib"
    joblib.dump(model, path)
    auc = roc_auc_score(y_eval, model.predict_proba(X_eval)[:, 1])
    registry["versions"].append({"version": version, "path": path, "auc": round(auc, 4), "note": note})
    return version


def promote_if_better(version, min_gain=0.005):
    candidate = registry["versions"][version - 1]
    if registry["champion"] is None:
        registry["champion"] = version
        return f"v{version} becomes first champion (auc={candidate['auc']})"
    champion = registry["versions"][registry["champion"] - 1]
    if candidate["auc"] >= champion["auc"] + min_gain:
        registry["champion"] = version
        return f"v{version} promoted: {candidate['auc']} beats v{champion['version']} {champion['auc']}"
    return f"v{version} rejected: {candidate['auc']} does not beat v{champion['version']} {champion['auc']}"


v1 = register(LogisticRegression(max_iter=1000).fit(X_train, y_train), "logistic baseline")
print(promote_if_better(v1))
v2 = register(GradientBoostingClassifier(random_state=0).fit(X_train, y_train), "gradient boosting")
print(promote_if_better(v2))
v3 = register(LogisticRegression(C=0.001, max_iter=1000).fit(X_train, y_train), "over-regularised")
print(promote_if_better(v3))

serving = joblib.load(registry["versions"][registry["champion"] - 1]["path"])
print("serving model:", type(serving).__name__)
```

```text
v1 becomes first champion (auc=0.887)
v2 promoted: 0.9288 beats v1 0.887
v3 rejected: 0.8762 does not beat v2 0.9288
serving model: GradientBoostingClassifier
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank keeps every credit model version in a registry with its training data version and validation report and the name of the reviewer who approved it. Regulators can ask which model made a decision on a given date and the bank can answer from the registry. When a new version misbehaves the champion alias is moved back to the previous version and serving reloads it within minutes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using the MLflow Model Registry with its current alias-based API. The registry needs a database-backed tracking store so the example uses a local SQLite file. It trains and logs a model and registers it and tags it and moves the champion alias. Serving then loads the model through the alias URI.

```python
import mlflow
import mlflow.pyfunc
import mlflow.sklearn
from mlflow import MlflowClient
from sklearn.datasets import make_classification
from sklearn.ensemble import GradientBoostingClassifier
from sklearn.metrics import roc_auc_score
from sklearn.model_selection import train_test_split

mlflow.set_tracking_uri("sqlite:///mlflow.db")
mlflow.set_experiment("fraud-detection")

X, y = make_classification(n_samples=4000, n_features=20, n_informative=6, weights=[0.9], random_state=0)
X_train, X_eval, y_train, y_eval = train_test_split(X, y, test_size=0.3, random_state=0, stratify=y)

with mlflow.start_run() as run:
    model = GradientBoostingClassifier(random_state=0).fit(X_train, y_train)
    auc = roc_auc_score(y_eval, model.predict_proba(X_eval)[:, 1])
    mlflow.log_metric("eval_auc", auc)
    model_info = mlflow.sklearn.log_model(model, name="model")

model_version = mlflow.register_model(model_info.model_uri, "fraud_detector")

client = MlflowClient()
client.set_model_version_tag("fraud_detector", model_version.version, "validation", "passed")
client.set_registered_model_alias("fraud_detector", "champion", model_version.version)

champion = client.get_model_version_by_alias("fraud_detector", "champion")
print(f"champion is version {champion.version} from run {champion.run_id}")

serving_model = mlflow.pyfunc.load_model("models:/fraud_detector@champion")
print(serving_model.predict(X_eval[:5]))
```

### 7.2 Code explanation

- log_model returns a ModelInfo object. register_model turns its model_uri into a new numbered version of fraud_detector.
- set_model_version_tag records the validation result on that version so reviewers can see it.
- set_registered_model_alias points champion at the version. Promotion of a later version is the same call with the new version number and rollback is the same call with the old one.
- models:/fraud_detector@champion loads whatever version the alias points to. Serving code never needs to change when the model changes.
- The older transition_model_version_stage call and the Staging and Production stages are deprecated in MLflow. Use aliases and tags in new code.

### 7.3 Best coding practices

- Always register from a tracked run so every version has lineage.
- Load models in serving by alias and never by a hard coded file path or version number.
- Require validation tags before any version can receive the production alias.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MLflow Model Registry an open source registry built into MLflow with versions and aliases and tags.
- Managed registries such as Amazon SageMaker Model Registry and Vertex AI Model Registry and Azure Machine Learning model registry.
- Hugging Face Hub and Weights and Biases Registry for sharing and versioning models and their files.

### 8.2 Frameworks

Most MLOps platforms include a registry and connect it to their deployment tools so that a registered and approved version can be deployed to an endpoint directly.

### 8.3 Tools

Registry UIs list every version with its source run and metrics and tags and show which version each alias points to. This makes audits quick.

### 8.4 When to use each

A single person with one model can start with a folder of versioned files and a JSON record. Adopt a real registry once several people deploy models or once you need approvals and audit trails and fast rollback.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One authoritative answer to what is live.
- Fast and reliable rollback by moving an alias.
- Lineage from every production model back to its run and data.

### 9.2 Drawbacks

- Adds infrastructure that a one-person project may not need.
- Only works if every deployment goes through it.
- Approval steps can slow urgent fixes if they are not designed with an emergency path.

### 9.3 Trade-offs

A model registry gives clarity and control over deployment. It trades away some speed and simplicity for small projects that do not need this process yet.

### 9.4 Common mistakes

- Deploying a model file by hand without registering it so the registry no longer matches production.
- Hard coding a version number in serving code so every promotion needs a code change.
- Promoting a version without validation or without comparing it with the current champion.
- Using the deprecated MLflow stage transitions in new code.

---

## 10. Best Practices

### 10.1 Industry standards

Register every model version from a tracked run and route every promotion through the registry.

### 10.2 Optimization techniques

Automate promotion with checks in a CI/CD pipeline and record who or what approved each change.

### 10.3 Performance recommendations

Keep previous production versions and their artifacts so rollback is one alias change.

---

## 11. Real Company Usage

### 11.1 Databricks

Databricks hosts MLflow models in Unity Catalog where versions are promoted by aliases such as champion and access is controlled with the same permissions as data tables.

### 11.2 Amazon SageMaker

SageMaker Model Registry groups versions into model package groups. Each version carries an approval status such as approved or rejected that deployment pipelines check before deploying.

### 11.3 Google Cloud

Vertex AI Model Registry stores versions of each model with aliases such as default and lets teams deploy a chosen version to an endpoint.

### 11.4 Microsoft Azure

Azure Machine Learning keeps registered models with versions and tags inside each workspace and supports MLflow registry calls.

### 11.5 Hugging Face

The Hugging Face Hub stores models as Git repositories. Every change is a commit and code can load an exact revision so a model can be pinned to a known version.

### 11.6 Weights and Biases

Weights and Biases Registry links model versions to the runs that produced them and lets teams mark versions with aliases for production use.

### 11.7 Production architecture

A typical setup has training pipelines that register a version after every successful run. A CI/CD job validates the version and moves the challenger alias. After an A/B test the champion alias moves and serving reloads the model by alias.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Register and promote and roll back a model using a registry.

### 12.2 Step-by-step implementation

1. Train two models and log both as tracked runs.
2. Register each as a version of the same registered model.
3. Tag the versions with validation results and point the champion alias at the better one.
4. Load the model by alias then move the alias back to simulate a rollback and confirm serving picks up the change.

### 12.3 Production-ready approach

A production-ready approach automates registration and validation and alias changes in a CI/CD pipeline. It restricts who can move production aliases and records every change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is deploying a model file by hand and bypassing the registry. The registry then no longer reflects what is actually running.

### 13.2 Debugging techniques

If there is confusion about what is deployed check which version the production alias points to and compare its run ID with the one reported by the serving system.

### 13.3 Monitoring

Expose the loaded model version in serving logs or a health endpoint and alert if it differs from the version the production alias points to.

### 13.4 Logging

Log every alias change and tag change with who made it and when.

### 13.5 Security

Restrict permission to move production aliases. Treat model files as code and load them only from trusted storage since pickle based formats can run arbitrary code when loaded.

### 13.6 Cost optimization

Clean up artifacts of old versions that were never deployed while keeping metadata and every version that ever served production.

---

## 14. Summary

### 14.1 Key takeaways

- A model registry stores numbered versions of each model with links to their runs.
- Aliases such as champion say which version is live. Promotion and rollback move the alias.
- It connects experiment tracking to controlled deployment.

### 14.2 Important points to remember

- Route every deployment through the registry.
- Load models by alias in serving code.
- Validate before promoting and keep old versions for rollback.

### 14.3 Quick revision

A model registry is the authoritative record of every model version and of which one is live. It connects experiment tracking to controlled production promotion. The next lesson covers A/B testing which checks on live traffic whether a challenger version really beats the champion.

