# Model Versioning

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-versioning

The previous lesson covered CI/CD for ML automating how a model gets shipped. Model Versioning covers a detail that quietly underlies everything in this module: precisely tracking exactly which code data and model artifact combination makes up any given version.

![A model progressing through version one version two and version three over time](../images/model-versioning/1785842643244-851952431.png)

*This is exactly what model versioning tracks: how a model changes and improves across successive versions.*

---

## 1. Introduction

### 1.1 What is it?

Model versioning is the practice of precisely tracking the exact combination of code data and resulting model artifact that together define one specific reproducible model version.

### 1.2 Why does it exist?

A model's behaviour depends on more than its saved weights. It depends on the exact code and data and settings that produced them. Model versioning exists to track all of these together and not just the final artifact.

Think of a fraud model that suddenly flags twice as many UPI payments as last week. The first question is what changed. Was it the training code or the data snapshot or a library upgrade or a different threshold? If every model version carries a record of its code commit and data hash and parameters the answer takes minutes. Without that record the team guesses.

### 1.3 Why should you learn it?

Without careful versioning even a well built model registry or CI/CD pipeline cannot guarantee reproducibility. A registry can tell you that version 7 is in production. Only versioning tells you how to rebuild version 7 exactly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A recipe's final dish depends on both the exact ingredients used and the exact steps followed not just a photo of the finished plate. Model versioning tracks this same complete picture not just the final trained model file.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team investigating an unexpected model behavior wants to know exactly which training code and which specific dataset produced that particular model not just which file is currently deployed. Thorough model versioning provides exactly this complete picture.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without tracking code and data versions alongside the model artifact a team could never be fully certain they could reproduce a specific past model exactly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Code version | The exact Git commit of the training script and its config files |
| Data version | The exact snapshot of the dataset used for training usually identified by a content hash |
| Artifact version | The specific saved model file produced by that code and data combination |
| Environment | The Python and library versions used for training such as scikit-learn or torch |
| Hyperparameters and seed | The settings and random seed passed to training which change the result even with the same code and data |
| Content hash | A fingerprint such as SHA-256 computed from a file's bytes. Any change to the file gives a different hash |
| Lineage | The recorded chain from raw data through code to the trained model and its deployments |

### 3.2 Fundamental principles

Model versioning tracks three core things together: the exact code and the exact data and the resulting artifact. Changing any one of them produces a different model. In practice the code version is widened to include the library versions and hyperparameters and random seed because a scikit-learn upgrade or a new seed can also change the trained weights.

![Code version being which training script ran data version being which dataset was used model artifact version being the resulting trained weights and all three together defining one exact model version](../images/model-versioning/1785755605991-876676042.png)

*This three-part tracking is what makes a model version genuinely complete and reproducible.*

### 3.3 Important components

- Code versioning handled with Git where each training run records its commit hash.
- Data versioning with a content hash or a tool like DVC that stores the hash in a small file committed to Git.
- Artifact versioning in the model registry covered earlier with an incrementing version number and a hash of the model file.
- A metadata record or manifest that links all of these plus metrics and environment for one version.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Commit the training code and config to Git before training so the run has a clean commit hash.
> - Snapshot the dataset and record its content hash or DVC version.
> - Train with fixed hyperparameters and a fixed seed and record them.
> - Save the model and compute a hash of the saved file.
> - Write one manifest that links code and data and params and environment and metrics and artifact hash. Register it in the model registry.

### 4.2 Internal processing

Internally versioning tools rely on content hashes. Git identifies every commit by a hash of its contents. DVC computes a hash of each data file and stores the real file in a cache or remote storage such as S3 while Git only keeps a tiny .dvc pointer file. A model registry gives each registered model an incrementing version number and stores links to the run that produced it. Because the same bytes always give the same hash two people can confirm they have exactly the same data without comparing gigabytes.

### 4.3 Data flow

A specific code version and data version flow through training to produce a model artifact with all three pieces recorded together as one complete versioned unit.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If a new version causes an unexpected problem thorough versioning lets a team instantly identify the prior good version and roll back confidently in minutes rather than scrambling to reconstruct what was previously running.

![A new version causing an unexpected problem versioning letting you instantly identify the prior good version and rolling back confidently in minutes](../images/model-versioning/1785755607458-55505471.png)

*This fast confident rollback capability is one of the most immediately valuable benefits of thorough model versioning.*

### 5.2 Component interaction

- Model versioning underlies the model registry covered earlier giving each registered version its full precise definition.
- It works together with the CI/CD pipeline covered in the previous lesson tagging every deployment with its exact version.
- MLOps fundamentals covered next ties this and every other practice in this module together into one coherent whole.

### 5.3 Scalability considerations

Copying a 50 GB dataset for every version is impractical. Tools like DVC and lakeFS and Delta Lake avoid this. DVC stores each unique file once in a content addressed cache so unchanged files are shared between versions. Delta Lake and Apache Iceberg tables keep a log of changes so you can query the table as it was at an older version or timestamp.

### 5.4 Where it fits in production

Thorough model versioning underlies every other production ML practice covered in this module from the model registry to CI/CD to safe rollback.

---

## 6. Examples

### 6.1 Beginner example

Record a manifest next to every saved model. The full script is in section 7.1. The smallest useful version is just a JSON file with the Git commit and the dataset hash and the metrics saved beside model_v1.joblib.

### 6.2 Intermediate example

Use DVC so data versions live in Git history without storing the data in Git. The commands below track a dataset and tag the commit that trained version 2 of the model. Later anyone can check out that tag and get the matching data back.

```bash
dvc init
dvc add data/train.csv
git add data/train.csv.dvc data/.gitignore
git commit -m "Training data snapshot for model v2"
git tag model-v2
dvc push

git checkout model-v1
dvc checkout
```

dvc add hashes the file and writes data/train.csv.dvc which holds that hash. dvc push uploads the real file to the configured remote storage. git checkout model-v1 followed by dvc checkout restores both the code and the exact data used for version 1.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Banks and insurers often must explain a past automated decision months later. Model risk guidance such as the US Federal Reserve SR 11-7 expects documented and reproducible models. Full lineage lets the team load the exact model version and data snapshot that scored a customer on a given date and rerun the prediction.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable script. It trains a model and saves it and writes a manifest that links the code commit and data hash and model file hash and parameters and metrics and environment. It then shows two checks that versioning makes possible.

```python
import hashlib
import json
import platform
import subprocess
from datetime import datetime, timezone
from pathlib import Path

import joblib
import pandas as pd
import sklearn
from sklearn.datasets import load_iris
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split


def file_sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def git_commit():
    try:
        out = subprocess.check_output(["git", "rev-parse", "HEAD"], stderr=subprocess.DEVNULL)
        return out.decode().strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "not-a-git-repo"


data_path = Path("training_data.csv")
load_iris(as_frame=True).frame.to_csv(data_path, index=False)

df = pd.read_csv(data_path)
X, y = df.drop(columns="target"), df["target"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)

params = {"C": 1.0, "max_iter": 500, "random_state": 42}
model = LogisticRegression(**params).fit(X_train, y_train)
accuracy = accuracy_score(y_test, model.predict(X_test))

model_path = Path("model_v1.joblib")
joblib.dump(model, model_path)

manifest = {
    "model_version": "1",
    "created_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
    "code_version": git_commit(),
    "data_version": file_sha256(data_path),
    "artifact_sha256": file_sha256(model_path),
    "params": params,
    "metrics": {"accuracy": round(accuracy, 4)},
    "environment": {"python": platform.python_version(), "scikit-learn": sklearn.__version__},
}
Path("model_v1.json").write_text(json.dumps(manifest, indent=2))
print("accuracy:", manifest["metrics"]["accuracy"])

saved = json.loads(Path("model_v1.json").read_text())
print("artifact matches manifest:", file_sha256(model_path) == saved["artifact_sha256"])

edited = df.copy()
edited.iloc[0, 0] += 0.1
edited.to_csv("training_data_edited.csv", index=False)
print("data hash changed after editing one value:", file_sha256("training_data_edited.csv") != saved["data_version"])

```

Output:

```text
accuracy: 0.9667
artifact matches manifest: True
data hash changed after editing one value: True
```

model_v1.json also contains code_version which is your current commit hash or not-a-git-repo when the script runs outside a Git repository.

### 7.2 Code explanation

- git_commit captures the code version and falls back to not-a-git-repo instead of crashing outside Git.
- file_sha256 reads the file in 1 MB chunks so it also works for datasets larger than memory. Changing even one value changes the hash as the last line shows.
- artifact_sha256 lets a serving system check that the model file it loads is exactly the registered version and has not been swapped or corrupted.
- params and environment record the settings and library versions so the run can be repeated with the same scikit-learn version.
- The manifest is plain JSON so people and tools can read it. The old version saved metadata with joblib which only Python can open.

### 7.3 Best coding practices

- Always record code and data versions alongside the model artifact not just the artifact alone.
- Refuse to train from a dirty Git working tree in CI so the recorded commit really matches the code that ran.
- Pin library versions in requirements.txt or a lock file so the environment can be rebuilt.
- Use a dedicated data versioning tool for large or frequently changing datasets rather than manual hashing alone.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Git the standard tool for versioning training code and configs.
- DVC (Data Version Control) for versioning large datasets and model files alongside Git.
- MLflow which logs parameters and metrics and models per run and keeps a model registry with numbered versions.
- lakeFS and Delta Lake for versioning data lakes and tables with time travel.

### 8.2 Frameworks

Platforms such as MLflow and Weights & Biases and Amazon SageMaker and Vertex AI link each registered model version to the run that produced it including its parameters and metrics and source commit.

### 8.3 Tools

Model registries and experiment tracking tools commonly store links to the exact code and data versions used for each recorded model.

### 8.4 When to use each

Use Git for code a dedicated data versioning tool for datasets and a model registry to tie all three together for every trained model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Guarantees true reproducibility of any past model version.
- Enables fast confident rollback when a new version causes problems.

### 9.2 Drawbacks

- Versioning very large datasets can require significant additional storage and tooling.
- Requires discipline to consistently track all three components for every model.

### 9.3 Trade-offs

Thorough model versioning guarantees true reproducibility and safe rollback. But it trades away some simplicity requiring careful tracking of code data and artifacts together.

### 9.4 Common mistakes

- Versioning only the model artifact while ignoring the exact code and data that produced it.
- Allowing training data to change without recording a new distinct data version.

---

## 10. Best Practices

### 10.1 Industry standards

Track code data and model artifact versions together as one linked complete unit for every trained model.

### 10.2 Optimization techniques

Use dedicated data versioning tools for large datasets rather than manually duplicating entire files for every version.

### 10.3 Performance recommendations

Regularly audit that every production model version has complete linked code data and artifact records available.

---

## 11. Real Company Usage

### 11.1 Google

Google published Data Validation for Machine Learning (Breck and others 2019) describing how TFX checks each new data version against a schema before training. TFX records lineage between data and models and runs in its ML Metadata store.

### 11.2 OpenAI

OpenAI exposes dated model snapshots in its API such as gpt-4o-2024-08-06 alongside moving aliases like gpt-4o. Pinning a dated snapshot is model versioning from the user's side because the alias can point to a newer model later.

### 11.3 Meta

Meta's FBLearner Flow platform described in 2016 tracks the inputs and outputs of each training workflow so experiments and models can be traced and reused.

### 11.4 Netflix

Netflix's open source Metaflow automatically versions the code and data artifacts and parameters of every run so any past run can be inspected or resumed.

### 11.5 Amazon

Amazon SageMaker Model Registry groups model versions into model package groups where each version stores its artifacts and metrics and approval status.

### 11.6 Microsoft

Microsoft's Azure Machine Learning registers models and datasets as versioned assets so a model version can point to the exact data asset version it was trained on.

### 11.7 Production architecture

Mature production machine learning architectures link code data and artifact versions together as a foundational non-negotiable practice.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a training script that records its exact code and data version alongside the resulting model artifact.

### 12.2 Step-by-step implementation

1. Write a training script that trains and saves a model.
2. Capture the current Git commit hash as the code version.
3. Calculate a hash of the training dataset as the data version.
4. Save all three code version data version and model artifact together as one linked record.

### 12.3 Production-ready approach

A production-ready approach integrates code data and artifact versioning directly into the CI/CD pipeline covered in the previous lesson so every deployment is automatically fully versioned.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common gap is versioning only the model artifact and leaving the training code and data untracked. Another is training from uncommitted code so the recorded commit hash does not match what actually ran. A third is a data file that is overwritten in place under the same name so the old version is lost.

### 13.2 Debugging techniques

If a past model cannot be reproduced compare manifests field by field. Different data hashes point to a data change. Same data but different library versions point to an environment change. Same everything but different results usually means an unseeded random step.

### 13.3 Monitoring

Periodically audit production model versions to confirm complete linked code data and artifact records exist for each one.

### 13.4 Logging

Log the complete version triplet code data and artifact for every single training run and deployment.

### 13.5 Security

Protect data version snapshots with the same access controls as the original sensitive data they represent.

### 13.6 Cost optimization

Use efficient incremental data versioning tools rather than duplicating entire large datasets for every version.

---

## 14. Summary

### 14.1 Key takeaways

- Model versioning tracks code data and model artifact together as one complete unit.
- It guarantees true reproducibility of any past model version.
- It enables fast confident rollback when problems arise.

### 14.2 Important points to remember

- Never version the model artifact alone without code and data.
- Use dedicated tools for versioning large datasets.
- Audit version completeness regularly.

### 14.3 Quick revision

Model versioning precisely tracks code data and model artifact together guaranteeing true reproducibility and enabling confident rollback. The next lesson covers MLOps fundamentals tying every practice covered in this module together into one coherent whole.

