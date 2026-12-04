# Joblib

*AI Engineer › Machine Learning Fundamentals › Model Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/joblib

The previous lesson covered Pickle a general purpose tool that works for almost any Python object. Joblib builds on pickle and adds features that matter for models with large numeric arrays: one line compression and memory mapped loading.

![A model with large numpy arrays serialized efficiently by joblib for fast saving and reloading](../images/joblib/1785842575290-737370794.png)

*This is exactly what joblib does: it serializes models efficiently especially ones with large numeric arrays.*

---

## 1. Introduction

### 1.1 What is it?

Joblib is a Python library best known for two jobs: running work in parallel and saving Python objects to disk. Its joblib.dump and joblib.load functions use pickle underneath but treat NumPy arrays specially so they can be compressed or memory mapped when loaded. It is installed automatically with scikit-learn.

### 1.2 Why does it exist?

In older Python versions plain pickle copied large NumPy arrays inefficiently and joblib was clearly faster. Pickle protocol 5 which arrived in Python 3.8 closed most of that gap. Joblib still exists for this job because it offers simple compression memory mapping and a file path based API that many scikit-learn tutorials and tools use.

### 1.3 Why should you learn it?

You will see joblib.dump and joblib.load in a large share of scikit-learn code and many deployment tools accept .joblib files. Knowing what it actually does better than pickle and what it does not helps you pick the right format instead of following habit.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Vacuum packing clothes before a long trip makes the suitcase much smaller but you have to unpack them before wearing them. Joblib compression works the same way: a smaller file on disk at the cost of a little extra time to decompress when loading.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team ships a random forest with hundreds of trees inside a Docker image and stores every version in cloud storage. The raw model file is several megabytes and grows with every retrain. Saving with joblib compression shrinks each file several times which cuts storage cost and image size.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a tool like Joblib teams would have to write their own code to compress model files or to memory map large arrays so several worker processes can share them instead of each holding a full copy in RAM.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| joblib.dump | The function that saves an object to a file path with optional compression |
| joblib.load | The function that loads a saved object back into memory |
| Compression | An optional setting such as compress=3 that shrinks the file at the cost of some speed |
| Memory mapping | Loading with mmap_mode so large arrays are read from disk on demand instead of copied fully into RAM |

### 3.2 Fundamental principles

Joblib recognizes NumPy arrays inside an object and writes their raw bytes directly into the file next to the pickled rest of the object. This is what makes compression and memory mapping possible for those arrays.

![A model containing large NumPy arrays of weights Joblib storing each array efficiently and separately and faster save and load with smaller file size](../images/joblib/1785754348350-594959573.png)

*Joblib writes the raw bytes of each NumPy array into the file which is what enables its compression and memory mapping options.*

### 3.3 Important components

- joblib.dump the function used to save an object optionally with compression.
- joblib.load the function used to load that object back optionally with mmap_mode.
- Compression levels from 0 to 9 trading file size against speed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model especially one with large internal numeric arrays.
> - Call joblib.dump to save the model to a file.
> - Store or transfer that file as needed.
> - Call joblib.load later to reconstruct the model efficiently.

### 4.2 Internal processing

Internally Joblib subclasses the pickle machinery. When it meets a NumPy array it writes the array's raw bytes straight into the file stream. With compression on the whole stream is compressed with zlib by default. With mmap_mode the arrays are not read into RAM at load time. The operating system pages them in from disk only when your code touches them. Memory mapping does not work on compressed files.

### 4.3 Data flow

A model's internal arrays and other attributes flow through Joblib's specialized saving process producing a file that loads back efficiently later.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A common belief is that Joblib is always much faster than Pickle for big models. That was true before Python 3.8. With pickle protocol 5 plain pickle and uncompressed joblib now produce files of about the same size and load in similar time. The benchmark in section 6.2 shows this on a real random forest so measure on your own model before choosing.

![A small model where Pickle and Joblib perform similarly a large model with big arrays where Joblib is noticeably faster and the choice mattering more as model size grows](../images/joblib/1785754349814-510452854.png)

*The older picture of Pickle versus Joblib. On current Python the speed gap has largely closed and compression and memory mapping are the main reasons to choose Joblib.*

### 5.2 Component interaction

- Joblib builds on Pickle covered in the previous lesson for the same general serialization goal.
- scikit-learn's model persistence guide lists joblib next to pickle skops and ONNX and many scikit-learn examples use it.
- The inference pipeline covered next typically loads a model using whichever of these tools was used to save it.

### 5.3 Scalability considerations

For large arrays memory mapping lets several worker processes on the same machine share one copy of the model's arrays through the operating system page cache. This can save a lot of RAM when a prediction server runs many workers.

### 5.4 Where it fits in production

Joblib is a common choice for saving scikit-learn models in production pipelines especially when compressed artifacts or memory mapped arrays are useful.

---

## 6. Examples

### 6.1 Beginner example

Saving a dictionary of embeddings and labels with joblib and loading it back with memory mapping. The array comes back as a numpy memmap that reads from disk on demand.

```python
import joblib
import numpy as np

embeddings = np.arange(12, dtype=np.float32).reshape(4, 3)
joblib.dump({"embeddings": embeddings, "labels": ["a", "b", "c", "d"]}, "store.joblib")

store = joblib.load("store.joblib", mmap_mode="r")
print("Array type:", type(store["embeddings"]).__name__)
print("Row 2:", store["embeddings"][2])
print("Labels:", store["labels"])

```

Expected output:

```text
Array type: memmap
Row 2: [6. 7. 8.]
Labels: ['a', 'b', 'c', 'd']
```

### 6.2 Intermediate example

Comparing file size and loading speed between Pickle Joblib and compressed Joblib for a random forest with 200 trees.

```python
import os
import pickle
import time

import joblib
import numpy as np
from sklearn.ensemble import RandomForestClassifier

rng = np.random.default_rng(0)
X = rng.random((5000, 20))
y = (X[:, 0] + X[:, 1] > 1).astype(int)
model = RandomForestClassifier(n_estimators=200, random_state=0).fit(X, y)

with open("model.pkl", "wb") as file:
    pickle.dump(model, file, protocol=5)
joblib.dump(model, "model.joblib")
joblib.dump(model, "model_compressed.joblib", compress=3)


def load_time(load):
    start = time.perf_counter()
    load()
    return time.perf_counter() - start


def load_pickle():
    with open("model.pkl", "rb") as file:
        return pickle.load(file)


timings = {
    "pickle": load_time(load_pickle),
    "joblib": load_time(lambda: joblib.load("model.joblib")),
    "joblib compress=3": load_time(lambda: joblib.load("model_compressed.joblib")),
}
files = {"pickle": "model.pkl", "joblib": "model.joblib", "joblib compress=3": "model_compressed.joblib"}
for name, path in files.items():
    size_mb = os.path.getsize(path) / 1_000_000
    print(f"{name:<18} {size_mb:6.1f} MB  loaded in {timings[name]:.3f} s")

```

Example output on one laptop. File sizes should match closely while timings will differ on your machine.

```text
pickle                8.8 MB  loaded in 0.005 s
joblib                8.8 MB  loaded in 0.016 s
joblib compress=3     2.1 MB  loaded in 0.021 s
```

Pickle with protocol 5 and uncompressed joblib give the same file size and pickle even loads slightly faster here. Compression is the real win: the file shrinks about four times for a small cost in load time.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many scikit-learn deployments save their trained pipeline with joblib.dump at the end of a training job upload the .joblib file to object storage and call joblib.load once when the prediction service starts. Teams that keep many model versions often turn on compression to save storage.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example saving a random forest with Joblib with and without compression and checking that the loaded model matches the original.

```python
import joblib
import numpy as np
from sklearn.ensemble import RandomForestClassifier

rng = np.random.default_rng(42)
X = rng.random((100, 10))
y = (X[:, 0] > 0.5).astype(int)

model = RandomForestClassifier(n_estimators=200, random_state=42).fit(X, y)

joblib.dump(model, "random_forest_model.joblib")
joblib.dump(model, "random_forest_model_small.joblib", compress=3)

loaded_model = joblib.load("random_forest_model.joblib")
print("Trees restored:", len(loaded_model.estimators_))
print("Same predictions:", np.array_equal(model.predict(X), loaded_model.predict(X)))

```

Expected output:

```text
Trees restored: 200
Same predictions: True
```

### 7.2 Code explanation

- A seeded random generator makes the data and therefore the model repeatable so the output is the same every run.
- joblib.dump takes the object and a file path directly so there is no need to open the file yourself as with pickle.
- compress=3 writes a smaller compressed file. Levels go from 0 to 9 and values around 3 are a good balance.
- joblib.load reconstructs the model and the checks confirm all 200 trees came back and every prediction matches.

### 7.3 Best coding practices

- Use the .joblib file extension by convention to make the serialization tool used clear at a glance.
- Try compression when storage or download size matters and measure the extra load time.
- Import joblib directly. The old import path sklearn.externals.joblib was removed from scikit-learn years ago.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- joblib the library providing dump load compression and memory mapping.
- scikit-learn which installs joblib as a dependency and uses it for parallel work.
- skops.io an alternative for scikit-learn models that lets you check the types inside a file before loading.

### 8.2 Frameworks

Joblib integrates smoothly with scikit-learn and most other NumPy-based Python machine learning tools.

### 8.3 Tools

Model deployment platforms commonly accept joblib files as a standard well-supported model format.

### 8.4 When to use each

Use Joblib when you want compressed model files or memory mapped arrays. Use Pickle with protocol 5 when you want zero extra dependencies or need to pickle to bytes in memory. Neither is safe for untrusted files.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One argument compression that can shrink model files several times.
- Memory mapped loading so large arrays can be shared across processes.
- A simple file path API widely used in scikit-learn code.

### 9.2 Drawbacks

- Uncompressed joblib is not faster than modern pickle so it gives little benefit for small models.
- Shares the same security risks as Pickle when loading files from untrusted sources.
- Files are tied to the Python and library versions that created them.

### 9.3 Trade-offs

Joblib offers compression and memory mapping that pickle does not. But it adds a dependency and compressed files take a little longer to load.

### 9.4 Common mistakes

- Assuming joblib is always faster than pickle without measuring.
- Using compression together with mmap_mode which does not work because compressed files cannot be memory mapped.
- Loading a joblib file from an untrusted source carrying the same security risk as Pickle.

---

## 10. Best Practices

### 10.1 Industry standards

Save scikit-learn models with joblib or pickle together with a record of library versions and test the loaded model before deploying it.

### 10.2 Optimization techniques

Use compression levels around 3 for a good balance of file size and speed. Use mmap_mode when many processes need the same large arrays.

### 10.3 Performance recommendations

Benchmark both Pickle and Joblib on your specific model to confirm which one performs better for your exact use case.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn depends on joblib and its model persistence guide shows joblib.dump and joblib.load next to pickle skops and ONNX.

### 11.2 Deployment tools

Model serving tools such as MLflow BentoML and cloud platforms that host scikit-learn models commonly accept or produce pickle or joblib files for scikit-learn models.

### 11.3 Parallel computing

Joblib is also the engine behind n_jobs in scikit-learn. When you pass n_jobs=-1 to a random forest or GridSearchCV joblib spreads the work across CPU cores and uses memory mapping to share large arrays with worker processes.

### 11.4 Production architecture

Production scikit-learn pipelines commonly save a .joblib artifact at the end of training store it in versioned object storage and load it once per serving process.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a large random forest model and compare Pickle and Joblib on file size and loading speed.

### 12.2 Step-by-step implementation

1. Train a random forest model with many trees on a moderately sized dataset.
2. Save the model using both Pickle and Joblib.
3. Compare the resulting file sizes.
4. Compare the loading speed of both saved files.

### 12.3 Production-ready approach

A production-ready approach uses Joblib as the default serialization tool for scikit-learn models especially larger array-heavy ones.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a scikit-learn version mismatch between the saving and loading environments causing a joblib file to fail or behave unexpectedly.

### 13.2 Debugging techniques

If a joblib file fails to load check for library version mismatches between the saving and loading environments first.

### 13.3 Monitoring

Track which joblib file version is currently deployed in production for easy rollback if a problem is discovered.

### 13.4 Logging

Log the library versions used when a joblib file was created alongside the file itself for future troubleshooting.

### 13.5 Security

Never load a joblib file from an untrusted source since it carries the same deserialization security risks as Pickle.

### 13.6 Cost optimization

Use Joblib's compression option to reduce storage and download costs for large models accepting a small trade off in loading speed.

---

## 14. Summary

### 14.1 Key takeaways

- Joblib builds on pickle and adds compression and memory mapping for large NumPy arrays.
- On modern Python uncompressed joblib and pickle protocol 5 give similar size and speed.
- It is widely used with scikit-learn and carries the same security risk as pickle.

### 14.2 Important points to remember

- Measure pickle and joblib on your own model before choosing.
- Never load joblib files from untrusted sources.
- Use compression to shrink files and mmap_mode to share arrays but not both together.

### 14.3 Quick revision

Joblib saves Python objects like pickle but adds compression and memory mapping for large numeric arrays which makes it a popular choice for scikit-learn models. The next lesson covers the inference pipeline building the full system around a loaded model to actually serve predictions.

