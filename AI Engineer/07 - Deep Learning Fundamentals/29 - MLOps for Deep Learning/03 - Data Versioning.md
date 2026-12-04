# Data Versioning

*AI Engineer › Deep Learning Fundamentals › MLOps for Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/data-versioning

The previous module covered production deep learning from saving a model to serving it and retraining it. This module covers MLOps for deep learning which is the practice of managing the full model lifecycle reliably. This lesson covers data versioning. It means recording exactly which version of a dataset was used to train each model.

![A dataset progressing through version one two and three tracked and reproducible](../images/data-versioning/1785844353314-188497412.png)

*This is exactly what data versioning does: it tracks how a dataset changes over time just like code or model versions.*

---

## 1. Introduction

### 1.1 What is it?

Data versioning gives every state of a dataset a fixed ID just like a git commit gives every state of your code an ID. You can then say model v7 was trained on code commit a1b2c3d and dataset version 657cb898. Anyone can fetch that exact data again later even after the dataset has changed many times.

### 1.2 Why does it exist?

Data versioning exists because datasets keep changing. New rows arrive. Labels get corrected. Bad samples get removed. Git alone cannot handle this well because it is built for small text files and slows down badly with gigabytes of images or parquet files. Without a separate system for data you cannot reproduce an old training run or explain why a model changed.

### 1.3 Why should you learn it?

In deep learning the data often matters more than the code. When a model suddenly gets worse the first question in any review is what changed in the data. Data versioning lets you answer that in minutes. It is also needed for audits in regulated areas such as lending and healthcare where you must show exactly what data a model learned from.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A writer using version control for a document can always see exactly what the text looked like at any past point in time. Data versioning gives datasets this same kind of tracked history recording exactly how they changed over time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune based e-commerce team retrains its product review classifier every month. One month accuracy drops by 6 points. The code did not change. Without data versioning nobody can tell which reviews were added or relabelled or which version the good model used. With data versioning they compare the two dataset versions and find that a labelling vendor had flipped labels for one product category.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without data versioning it becomes very difficult to understand why a model's behavior changed between training runs since datasets often evolve alongside model code.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Data versioning | Giving each state of a dataset a fixed ID so it can be fetched again exactly |
| Dataset snapshot | A frozen copy of a dataset at a point in time |
| Content hash | An ID such as an MD5 or SHA-256 value computed from the file bytes. Same bytes always give the same ID |
| Metadata file | A small text file such as a .dvc file that stores the hash and size of a data file and is committed to git |
| Remote storage | Where the actual data files live such as S3 Google Cloud Storage or a shared drive |
| Lineage | The record linking a trained model to the exact data and code versions that produced it |
| Reproducibility | The ability to rerun a past training run and get the same model |

### 3.2 Fundamental principles

A dataset starts at version 1. It becomes version 2 after new data gets added. It becomes version 3 after cleaning fixes. Each version is tracked separately.

![A dataset version 1 becoming version 2 after new data is added then version 3 after cleaning fixes with each version tracked separately](../images/data-versioning/1785782986497-548608889.png)

*This tracked history of versions is exactly what lets a team understand and reproduce any specific point in a dataset's evolution.*

### 3.3 Important components

- Storage for the data files themselves such as an S3 bucket.
- A small pointer or metadata file per dataset version usually committed to git with the code.
- Tags or commit IDs that name important versions such as v1.0 for the data behind a released model.
- Lineage records that link each training run to its data version and code commit.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Put the dataset under version control. The tool hashes the files and uploads them to remote storage.
> - Commit the small metadata file to git so the data version is tied to a code commit.
> - Whenever data changes add the new state. A new hash and new metadata file are created and committed.
> - Log the data version with every training run alongside the code commit and hyperparameters.
> - To reproduce a run check out the old git commit and pull the matching data version from storage.

### 4.2 Internal processing

Most tools use content addressed storage. DVC computes an MD5 hash of each file and stores the file in a cache folder named after that hash. If two versions share a file it is stored only once. A changed file is stored again in full though so DVC saves space mainly when datasets are folders of many files such as images. Tools for data lakes such as lakeFS and Delta Lake work differently. They keep version metadata that points to unchanged files and only write new files for changes so creating a version is almost instant even for terabytes.

### 4.3 Data flow

Raw data lands in storage. A versioning tool records its hash and pushes it to remote storage. The metadata file goes into git. A training job reads the data version named in its config and logs that version with its metrics and model. Later anyone can follow the lineage from the model back to the exact data.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model trained on dataset version 2 has data versioning record exactly which version was used. Anyone can then reproduce this exact training run using that recorded version.

![A model trained on dataset version 2 with data versioning recording exactly which version was used allowing anyone to reproduce this exact training run](../images/data-versioning/1785782988634-719599330.png)

*This ability to reproduce an exact training run is precisely the value data versioning provides for reliable auditable machine learning.*

### 5.2 Component interaction

- Data versioning works with a model registry that tracks model versions. The Model Registry lesson in the Machine Learning Fundamentals course covers it.
- It completes experiment tracking from the same course because each run's metrics can now be tied to an exact dataset version.
- CI/CD covered in the next lesson can pull a pinned data version and run checks on it automatically.

### 5.3 Scalability considerations

For a few gigabytes DVC with an S3 remote works well. For terabytes in a data lake copying files for each version is too slow and costly so teams use table formats with built in versioning such as Delta Lake or Apache Iceberg or a tool like lakeFS that branches a whole bucket without copying data.

### 5.4 Where it fits in production

Data versioning sits at the start of the MLOps pipeline. Every training run whether manual or triggered by a retraining pipeline should read a named data version and log it so the model registry can show exactly where each model came from.

---

## 6. Examples

### 6.1 Beginner example

You can see the core idea without any tool. A content hash gives each dataset state an ID and a small record links a training run to it. The script writes version 1 then adds a row for version 2 then writes version 1 again.

```python
import hashlib
import json
from pathlib import Path

import pandas as pd


def dataset_version(path):
    digest = hashlib.md5(Path(path).read_bytes()).hexdigest()
    return digest[:8]


data_v1 = pd.DataFrame({"review": ["great phone", "battery bad"], "label": [1, 0]})
data_v1.to_csv("reviews.csv", index=False)
v1 = dataset_version("reviews.csv")

data_v2 = pd.concat([data_v1, pd.DataFrame({"review": ["camera superb"], "label": [1]})])
data_v2.to_csv("reviews.csv", index=False)
v2 = dataset_version("reviews.csv")

data_v1.to_csv("reviews.csv", index=False)
v1_again = dataset_version("reviews.csv")

print("v1:", v1)
print("v2:", v2)
print("same content gives same id:", v1 == v1_again)

run_record = {"run_id": "run-042", "dataset": "reviews.csv", "dataset_version": v2, "code_commit": "a1b2c3d"}
Path("run-042.json").write_text(json.dumps(run_record, indent=2))
print(Path("run-042.json").read_text())
```

Output:

```text
v1: b454a075
v2: 657cb898
same content gives same id: True
{
  "run_id": "run-042",
  "dataset": "reviews.csv",
  "dataset_version": "657cb898",
  "code_commit": "a1b2c3d"
}
```

Writing the same rows again gives the same ID. This is exactly how DVC and git decide whether something has changed.

### 6.2 Intermediate example

With DVC you can read any tagged data version straight from Python using dvc.api.open. This assumes a git repo where data/training_data.csv is tracked by DVC and the commits are tagged v1.0 and v2.0. It needs DVC installed with pip install dvc and access to the remote storage.

```python
import dvc.api
import pandas as pd

with dvc.api.open("data/training_data.csv", rev="v1.0") as f:
    old_df = pd.read_csv(f)

with dvc.api.open("data/training_data.csv", rev="v2.0") as f:
    new_df = pd.read_csv(f)

print("rows in v1.0:", len(old_df))
print("rows in v2.0:", len(new_df))
```

This makes it easy to compare row counts or label balance between two versions when a model's accuracy changes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Teams that fine-tune models on data from the Hugging Face Hub pin the dataset with the revision argument of load_dataset such as a commit hash. Every Hub dataset is a git repository so a pinned revision always returns the same files even if the owner updates the dataset later.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete DVC workflow in a terminal. It starts a repo tracks a dataset pushes it to S3 then adds a second version and shows how to go back to the first one.

```bash
git init
dvc init
git commit -m "Initialize DVC"

dvc remote add -d storage s3://my-ml-bucket/dvc-store
git commit .dvc/config -m "Add DVC remote"

dvc add data/training_data.csv
git add data/training_data.csv.dvc data/.gitignore
git commit -m "Add training data v1"
git tag v1.0
dvc push

dvc add data/training_data.csv
git commit data/training_data.csv.dvc -m "Add new labelled rows"
git tag v2.0
dvc push

git checkout v1.0 -- data/training_data.csv.dvc
dvc checkout data/training_data.csv.dvc
```

### 7.2 Code explanation

- dvc init creates a .dvc folder with config and cache settings that is committed to git.
- dvc remote add -d sets the default remote where data files are stored. Here it is an S3 bucket.
- dvc add hashes the file moves it into the DVC cache and writes data/training_data.csv.dvc with its MD5 and size. It also adds the CSV to data/.gitignore so git never stores the large file.
- git tag gives a readable name to each data version and dvc push uploads the data to the remote.
- The second dvc add runs after the CSV has changed and updates the hash in the .dvc file.
- git checkout of the old .dvc file followed by dvc checkout restores the exact v1.0 data into the working folder.

### 7.3 Best coding practices

- Tag the data version behind every released model so it is easy to find later.
- Write a short commit message saying what changed such as added 5000 reviews or fixed labels for category X.
- Never edit a versioned file in place without running dvc add again.
- Log the data version in your experiment tracker for every run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DVC which versions files and folders alongside git with remotes such as S3 GCS and Azure Blob.
- lakeFS which adds git style branches commits and merges to an object store bucket.
- Delta Lake and Apache Iceberg which are table formats with snapshots and time travel queries.
- Hugging Face datasets where each dataset is a git repository that can be loaded at a fixed revision.

### 8.2 Frameworks

MLOps platforms connect data versions to runs. MLflow can log datasets as run inputs and Azure Machine Learning and Vertex AI let you register versioned data assets and datasets that training jobs refer to by name and version.

### 8.3 Tools

dvc diff shows which files changed between two git revisions. dvc data status shows changes not yet tracked. For tables a simple pandas comparison of row counts label balance and summary statistics between versions often finds problems fastest.

### 8.4 When to use each

Use DVC for datasets up to a few hundred gigabytes that live next to a code repo. Use lakeFS Delta Lake or Iceberg when data lives in a large data lake and many teams read and write it. Use the revision argument when your data comes from the Hugging Face Hub.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables exact reproducibility of past training runs.
- Makes it easier to diagnose whether model changes stem from data or code changes.

### 9.2 Drawbacks

- Adds some overhead to the data management workflow.
- Versioning very large datasets requires careful efficient storage strategies.

### 9.3 Trade-offs

Data versioning adds valuable reproducibility and traceability but requires disciplined workflow habits and storage planning to manage effectively.

### 9.4 Common mistakes

- Not logging which dataset version was used for a training run.
- Overwriting a dataset in place without creating a new tracked version.
- Committing large data files directly to git which bloats the repo for everyone.
- Running dvc add but forgetting dvc push so teammates get a missing file error.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to version data with the same discipline as code. Every training run records the data version and code commit and every released model can be traced back to both.

### 10.2 Optimization techniques

Store datasets as many medium sized files such as sharded parquet files instead of one giant file. Then a small change only adds new shards and unchanged shards are reused across versions.

### 10.3 Performance recommendations

Clean up old unused versions with dvc gc or the retention settings of your table format but keep every version linked to a released model.

---

## 11. Real Company Usage

### 11.1 Google

Google's TFX uses ML Metadata which records every artifact such as datasets and models along with the runs that produced them so the lineage of a model can be traced.

### 11.2 Hugging Face

Every dataset on the Hugging Face Hub is a git repository. The datasets library accepts a revision argument so a training script can pin an exact commit of the data.

### 11.3 Databricks

Databricks created Delta Lake which keeps a transaction log for each table. Its time travel feature lets you query an older version of a table by version number or timestamp.

### 11.4 Netflix

Apache Iceberg was created at Netflix to manage very large analytic tables. Each change creates a snapshot so older versions of a table can still be queried.

### 11.5 Amazon

Amazon SageMaker ML Lineage Tracking records the datasets training jobs and models in a workflow so teams can trace which data produced a given model.

### 11.6 Microsoft

Azure Machine Learning lets teams register data assets with version numbers and refer to a specific version in training jobs.

### 11.7 Production architecture

A typical production setup stores data in object storage tracks versions with DVC lakeFS or a table format and logs the data version with each run in an experiment tracker. The model registry then shows code commit data version and metrics for every model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Set up data versioning for a small dataset and use it to reproduce a training run exactly.

### 12.2 Step-by-step implementation

1. Create a git repo and run dvc init and add a local folder or S3 bucket as the remote.
2. Track a small CSV dataset with dvc add and tag it v1.0.
3. Train a simple model and log the data version and accuracy.
4. Add or fix some rows run dvc add again and tag v2.0 then retrain.
5. Check out v1.0 run dvc checkout and confirm that retraining gives the original accuracy.

### 12.3 Production-ready approach

A production-ready approach makes the data version a required input of every training job. The pipeline refuses to run without it and writes it automatically to the experiment tracker and model registry.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is changing a dataset in place without running dvc add so the .dvc file still points to the old hash. Another is forgetting dvc push so the metadata in git points to data that exists only on one laptop.

### 13.2 Debugging techniques

If model behaviour changes unexpectedly compare the data versions of the good and bad runs. Use dvc diff to list changed files and then compare label balance and row counts.

### 13.3 Monitoring

Track which data versions current production models were trained on so you know which versions must never be deleted.

### 13.4 Logging

Log the dataset version code commit and key data statistics such as row count and label balance for every training run.

### 13.5 Security

Control access to remote storage with IAM roles since a versioning tool keeps every old copy of the data. If personal data must be deleted for privacy reasons remember it may also live in older versions and caches.

### 13.6 Cost optimization

Shard datasets so unchanged parts are reused and run garbage collection on versions that no model depends on.

---

## 14. Summary

### 14.1 Key takeaways

- Data versioning gives each state of a dataset a fixed ID usually a content hash.
- Small metadata files in git link data versions to code commits while the data lives in remote storage.
- Logging the data version with every run makes training reproducible and debuggable.

### 14.2 Important points to remember

- Data versioning works with experiment tracking and the model registry from the Machine Learning Fundamentals course.
- Use DVC for repo sized data and lakeFS Delta Lake or Iceberg for data lakes.
- The next lesson covers CI/CD which automates testing and deployment for machine learning.

### 14.3 Quick revision

Data versioning tracks every state of a dataset with a fixed ID so any past training run can be reproduced and any change in model behaviour can be traced to the data. The next lesson covers CI/CD which automates testing and deployment across the machine learning lifecycle.

