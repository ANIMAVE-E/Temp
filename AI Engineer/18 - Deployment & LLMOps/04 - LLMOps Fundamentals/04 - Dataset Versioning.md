# Dataset Versioning

*AI Engineer › Deployment & LLMOps › LLMOps Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/dataset-versioning

The previous lesson covered synthetic data generation: using a model to write new training examples. This final lesson of the Dataset Fundamentals module covers dataset versioning. It is the practice of saving every state of a dataset so any model can be traced back to the exact data it was trained on.

![A dataset progressing through version one two and three with every change tracked](../images/dataset-versioning/1785860191673-6926864.png)

*This is exactly what dataset versioning does: it tracks a dataset's evolution over time the same way code versioning tracks changes to a codebase.*

---

## 1. Introduction

### 1.1 What is it?

Dataset versioning is the practice of saving each meaningful state of a dataset as an immutable snapshot with a tag such as v1 or v2 a content hash and a note on what changed. Training runs then record which version they used. In practice this is done with tools such as DVC Git LFS or the revision history of a Hugging Face Hub dataset.

### 1.2 Why does it exist?

Datasets change all the time in this module's workflow: new collection cleaning rule changes new annotations deduplication and synthetic additions. If a dataset file is simply overwritten nobody can later say which examples taught the model a bad habit or rebuild the model that is in production.

### 1.3 Why should you learn it?

Versioning gives reproducibility and fast debugging. When a new fine tuned model gets worse you can compare v2 with v1 example by example and find what changed. Many audits and enterprise customers also ask which data a model was trained on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Software version control lets a team see exactly what code produced a specific release and roll back if needed. Dataset versioning gives fine-tuning data this same kind of traceable history.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team that cannot explain why a model's behavior changed between two releases often cannot even tell whether the underlying data changed dataset versioning solves this by keeping an exact traceable record.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every step in this module from collection through validation produces a dataset that will eventually change again versioning is what keeps that evolving history actually manageable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dataset version | An immutable snapshot of a dataset at a point in time |
| Version tag | A human friendly name for a version such as v2 or 2026-11-cod-added |
| Content hash | A fingerprint such as SHA-256 of the data file. If one byte changes the hash changes |
| Manifest | A small file listing each version with its file hash row count and change note |
| Lineage | The record linking a model to the dataset version and code that produced it |
| Reproducibility | The ability to rebuild the exact data behind a given model |

### 3.2 Fundamental principles

Untracked changes leave no way to reproduce past results. Versioned data keeps every past state available. Two rules matter most: a saved version is never edited and every training run records the version and hash of the data it used.

![Untracked dataset changes leaving no way to reproduce results compared with a versioned dataset staying always reproducible](../images/dataset-versioning/1785860193644-467414608.png)

*This comparison is exactly why versioning matters: it is the difference between being able to explain a model's behavior and being completely unable to.*

### 3.3 Important components

- Snapshots: data files that are never changed after saving.
- A manifest or metadata store: version tags hashes row counts and change notes.
- Storage: Git for small files and object storage such as S3 through DVC or Git LFS for large ones.
- Lineage records: the experiment tracker or model registry entry that stores the dataset version for each run.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Change the dataset through collection cleaning annotation deduplication or synthetic generation.
> - Write the new data to a new file never over the old one.
> - Compute its hash and add an entry to the manifest with the tag row count and a short note.
> - Commit the manifest so the version history lives next to the code.
> - Record the tag and hash in every training run that uses it.

### 4.2 Internal processing

Each change produces a new snapshot and a manifest entry. When a version is loaded its hash is checked again so a file that was edited by mistake is caught before training.

![Dataset changes triggering a new version snapshot tagged and stored separately restorable later](../images/dataset-versioning/1785860195266-166276498.png)

*This flow is exactly the standard dataset versioning pattern keeping every past state genuinely recoverable.*

### 4.3 Data flow

A model trained on dataset v2 stores v2 and its hash in its training record. Anyone can later load v2 verify the hash and see exactly which examples the model learned from.

![A model trained on dataset version two linked to that version tracing exactly which data produced it later](../images/dataset-versioning/1785860196814-588543629.png)

*This is exactly what makes versioning so valuable in practice: it connects a model directly back to the specific data that shaped it.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Data changes flow into a versioned store such as DVC on S3 or a Hugging Face dataset repository. Training jobs read a specific version and log it to the experiment tracker so each model links back to its data.

![Dataset changes over time flowing through a version control system storing retrievable snapshots for training or audit](../images/dataset-versioning/1785860198411-949535049.png)

*This end-to-end view is exactly how dataset versioning fits within the broader dataset fundamentals covered throughout this module closing it out.*

### 5.2 Component interaction

- The next module covers dataset preparation for LLMs starting with instruction datasets.
- Model versioning and experiment tracking were covered in the Production Machine Learning module of Machine Learning Fundamentals. Dataset versions should be logged in the same runs.
- MLflow comes up again in the Production Fine-Tuning module where dataset versions are logged with each fine tuning run.

### 5.3 Scalability considerations

Storing many full copies of a large dataset wastes space. Tools such as DVC store files by content hash so identical files are stored once. Splitting data into shards means a change to one shard does not duplicate the rest.

### 5.4 Where it fits in production

Production teams store data in object storage track versions with DVC or a dataset hub and log the dataset version in every training run and model registry entry.

---

## 6. Examples

### 6.1 Beginner example

Tagging the first cleaned dataset as v1 before the first fine tuning run and writing its hash into the run log.

### 6.2 Intermediate example

Saving v2 after adding synthetic cash on delivery examples while keeping v1 unchanged so both models can be compared on the same evaluation set.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fine tuned support model starts giving wrong refund timelines after a new release. The training log says it used dataset v4. Comparing v4 with v3 shows that a batch of new synthetic examples used an old 15 day refund policy. The team removes them saves v5 and retrains. Without versioning they would have had to guess.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small versioning system with immutable JSONL snapshots a manifest with SHA-256 hashes and a check that catches edits to a saved version.

```python
import hashlib
import json
import tempfile
from datetime import date
from pathlib import Path

def write_jsonl(path, rows):
    with open(path, "w", encoding="utf-8") as f:
        for row in rows:
            f.write(json.dumps(row, ensure_ascii=False, sort_keys=True) + "\n")

def file_hash(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()[:12]

def save_version(store, tag, rows, note):
    path = store / f"train-{tag}.jsonl"
    write_jsonl(path, rows)
    manifest_path = store / "manifest.json"
    manifest = json.loads(manifest_path.read_text()) if manifest_path.exists() else {}
    if tag in manifest:
        raise ValueError(f"{tag} already exists. Versions are never overwritten")
    manifest[tag] = {"file": path.name, "sha256": file_hash(path), "rows": len(rows),
                     "note": note, "created": date.today().isoformat()}
    manifest_path.write_text(json.dumps(manifest, indent=2))
    return manifest[tag]

def load_version(store, tag):
    manifest = json.loads((store / "manifest.json").read_text())
    entry = manifest[tag]
    path = store / entry["file"]
    if file_hash(path) != entry["sha256"]:
        raise ValueError(f"{tag} was modified after it was saved")
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines()]

if __name__ == "__main__":
    store = Path(tempfile.mkdtemp())
    v1 = [{"prompt": "What is your refund policy?", "response": "Refunds are allowed within 30 days."}]
    v2 = v1 + [{"prompt": "Is cash on delivery available?", "response": "Yes. For orders up to Rs 5000.", "source": "synthetic"}]

    for tag, rows, note in [("v1", v1, "first cleaned set"), ("v2", v2, "added synthetic COD examples")]:
        entry = save_version(store, tag, rows, note)
        print(tag, entry["sha256"], entry["rows"], "rows:", entry["note"])

    run = {"model": "support-bot-lora-003", "dataset": "v2",
           "dataset_sha256": json.loads((store / "manifest.json").read_text())["v2"]["sha256"]}
    print("training run:", run)

    print("v1 rows:", len(load_version(store, "v1")))
    with open(store / "train-v1.jsonl", "a") as f:
        f.write('{"prompt": "sneaky edit", "response": "oops"}\n')
    try:
        load_version(store, "v1")
    except ValueError as e:
        print("Error:", e)

```

Running the file prints:

```text
v1 bdab9f8e3ad8 1 rows: first cleaned set
v2 8075bb9639cc 2 rows: added synthetic COD examples
training run: {'model': 'support-bot-lora-003', 'dataset': 'v2', 'dataset_sha256': '8075bb9639cc'}
v1 rows: 1
Error: v1 was modified after it was saved
```

### 7.2 Code explanation

- write_jsonl writes rows with sorted keys so the same data always produces the same bytes and the same hash.
- save_version writes a new file adds a manifest entry and refuses to overwrite an existing tag.
- The training run dictionary shows the lineage record: model name dataset tag and hash.
- load_version recomputes the hash before returning data.
- The last part appends a line to v1 and load_version catches it because the hash no longer matches.

### 7.3 Best coding practices

- Never overwrite a saved version. Create a new one.
- Store a content hash with every version and check it on load.
- Write a short note for every version explaining what changed.
- Log the dataset tag and hash in every training run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DVC: Git style versioning for large data files stored in S3 GCS or Azure.
- Git LFS: large files in Git repositories including Hugging Face Hub repos.
- Hugging Face datasets: load_dataset(name, revision=...) loads a specific commit or tag of a Hub dataset.
- lakeFS and Delta Lake: versioned data lakes for very large tabular data.

### 8.2 Frameworks

MLflow and Weights & Biases record dataset versions with each run. W&B Artifacts and MLflow dataset logging link a model directly to the data it was trained on.

### 8.3 Tools

dvc diff and the Hub's commit history show what changed between versions. A small script that prints added and removed examples is often enough for fine tuning sets.

### 8.4 When to use each

A manifest in Git like the code above is enough for small datasets. Use DVC or a Hub dataset repository once files grow beyond what Git handles well or several people edit the data. Use lakeFS or Delta Lake for large data lakes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every model can be traced to its exact training data.
- Teams can compare versions to explain changes in model behaviour.
- Hash checks catch accidental edits before training.

### 9.2 Drawbacks

- Keeping many versions of large datasets uses storage.
- Versioning adds a small step to every data change.

### 9.3 Trade-offs

Dataset versioning trades some storage and process overhead for reproducibility and much faster debugging.

### 9.4 Common mistakes

- Overwriting the training file in place.
- Training without logging which data version was used.
- Versioning the data but not the cleaning and formatting code that produced it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice versions data code and models together and logs the dataset version in every training run and model registry entry.

### 10.2 Optimization techniques

Use content addressed storage such as DVC so unchanged files are not stored twice.

### 10.3 Performance recommendations

Record the dataset version for every training run without exception including quick experiments.

---

## 11. Real Company Usage

### 11.1 Google

Google's TensorFlow Datasets gives every dataset a version number such as mnist:3.0.1 so code can pin the exact version it loads. Google's TFX ML Metadata records which data version each training run used.

### 11.2 OpenAI

OpenAI's fine tuning API gives every uploaded training file an id and each fine tuning job records the training file id it used.

### 11.3 Meta

Meta's open source Llama models are published on the Hugging Face Hub where model and dataset repositories keep a full Git commit history.

### 11.4 Hugging Face

Hugging Face Hub dataset repositories are Git repositories so every change is a commit and load_dataset can pin an exact revision.

### 11.5 Amazon

Amazon SageMaker can track lineage between datasets training jobs and models through SageMaker ML Lineage Tracking.

### 11.6 Microsoft

Azure Machine Learning supports versioned data assets that training jobs reference by name and version.

### 11.7 Production architecture

A typical production system stores immutable dataset versions in object storage tracks them with DVC or a dataset hub and logs the version in every training run and model registry entry.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small dataset versioning tool with immutable snapshots hashes and a manifest.

### 12.2 Step-by-step implementation

1. Write a function that saves rows to a new JSONL file and records its hash in a manifest.
2. Refuse to overwrite an existing version tag.
3. Verify the hash every time a version is loaded.
4. Log the dataset tag and hash in a training run record and try reproducing it from the manifest.

### 12.3 Production-ready approach

A production version uses DVC or a Hub dataset repository stores data in object storage and logs dataset versions in MLflow or W&B.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a supposedly fixed version that points to a file someone later edited in place so the recorded version no longer matches what the model was trained on.

### 13.2 Debugging techniques

When a model's behaviour does not match its recorded data check the stored hash against the file. A mismatch means the version was changed after training.

### 13.3 Monitoring

Track dataset version history alongside model version history keeping both records aligned.

### 13.4 Logging

Log the exact dataset version used for every single training run without exception.

### 13.5 Security

Apply the same access controls to historical dataset versions as to the current one especially for sensitive data.

### 13.6 Cost optimization

Use content addressed storage and shard large datasets so unchanged parts are not copied for every new version.

---

## 14. Summary

### 14.1 Key takeaways

- Dataset versioning tracks how a dataset changes over time keeping every version recoverable.
- It makes models fully traceable back to their exact training data.
- Versions should be stored as true immutable snapshots not mutable references.

### 14.2 Important points to remember

- Always link a trained model back to its exact dataset version.
- Store true snapshots never references that could change later.
- The next module covers dataset preparation for LLMs starting with instruction datasets.

### 14.3 Quick revision

Dataset versioning saves every state of a dataset as an immutable snapshot with a hash and a note so every model can be traced back to its exact training data. This closes the Dataset Fundamentals module. The next module covers dataset preparation for LLMs starting with instruction datasets.

