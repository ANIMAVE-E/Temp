# Pickle

*AI Engineer › Machine Learning Fundamentals › Model Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/pickle

The previous lesson covered the general concept of serialization. Pickle is Python's most common built-in tool for actually doing it capable of saving almost any Python object including a trained model.

![A trained model object serialized to binary by pickle into a reloadable file](../images/pickle/1785842573593-332637714.png)

*This is exactly what pickle does: it serializes a Python object like a trained model into a binary file.*

---

## 1. Introduction

### 1.1 What is it?

Pickle is Python's built-in module for serializing and deserializing almost any Python object including trained machine learning models into and from a binary file.

### 1.2 Why does it exist?

Python needed a simple general-purpose way to save and restore objects without requiring developers to write custom saving logic for every object type. Pickle exists to fill exactly this need.

### 1.3 Why should you learn it?

Pickle is built directly into Python and works with almost any object making it the most immediately accessible serialization tool for beginners and experts alike.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Vacuum-sealing a meal for the freezer lets you preserve it exactly as it was ready to be thawed and eaten later. Pickle does this same preservation for a Python object freezing its exact state for later reuse.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A data scientist wants a quick simple way to save a trained model without learning a whole new library or writing custom saving code. Pickle offers exactly this simplicity being built directly into Python.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Pickle developers would need to write custom error-prone saving and loading logic for every different type of Python object they wanted to persist.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| pickle.dump | The function that writes a Python object to an open binary file |
| pickle.load | The function that reads a serialized file back into a Python object |
| pickle.dumps and pickle.loads | The same operations but working with a bytes object in memory instead of a file |
| Protocol | The version of the pickle byte format. Protocol 5 is the newest and supports efficient handling of large buffers |
| Binary format | The compact non human readable format Pickle uses to store objects |

### 3.2 Fundamental principles

Pickle converts a Python object's internal structure into a binary byte stream that can be written to a file and later read back to exactly reconstruct the original object.

![pickle.dump writing the object to a file the file storing the object in binary form and pickle.load reconstructing the object](../images/pickle/1785754268232-223717951.png)

*This dump-and-load cycle is the entire mechanism behind how Pickle preserves and restores Python objects.*

### 3.3 Important components

- pickle.dump the function used to save an object to a file.
- pickle.load the function used to load that object back.
- The binary file format storing the object's exact internal state.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Open a file in write-binary mode.
> - Call pickle.dump to save the trained model into that file.
> - Later open the file in read-binary mode.
> - Call pickle.load to reconstruct the model ready to make predictions.

### 4.2 Internal processing

Internally Pickle recursively walks through an object's attributes converting each piece into a byte representation that captures the object's structure and values.

For an object of a class such as LogisticRegression pickle does not store the class's code. It stores the import path of the class plus the instance's attribute dictionary which includes learned values like coef_ and intercept_. When you call pickle.load Python imports the class again and fills in those attributes. This is why the loading machine must have scikit-learn installed and why a very different version can break loading.

Objects that have no importable name cannot be pickled by the standard module. Lambda functions functions defined inside other functions open files database connections and thread locks are the common failures. cloudpickle can handle lambdas and local functions by storing their code as well.

### 4.3 Data flow

A Python object's internal state flows through pickle.dump into a binary file and later flows back through pickle.load into a fully reconstructed object.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Loading a pickle file from an untrusted source can execute arbitrary malicious code since deserialization is a powerful and potentially dangerous operation. Only ever load pickle files you trust completely.

![Loading a pickle file from an untrusted source being able to execute arbitrary malicious code and only loading pickle files you trust](../images/pickle/1785754269850-460940405.png)

*This security consideration is one of the most important things to understand before using Pickle in any real system.*

The danger is easy to see with a harmless demo. Any class can define a __reduce__ method that tells pickle which function to call while loading. An attacker can make that function os.system instead of print.

```python
import pickle


class NotAModel:
    def __reduce__(self):
        return (print, ("This line ran during pickle.loads",))


payload = pickle.dumps(NotAModel())
pickle.loads(payload)

```

Expected output:

```text
This line ran during pickle.loads
```

Nothing in the file looked like a model and yet loading it ran code. Scanning tools such as picklescan and modelscan exist because shared model files on the internet have contained exactly this kind of payload.

### 5.2 Component interaction

- Pickle is one specific implementation of the general serialization concept covered in the previous lesson.
- It is commonly used to save the scikit-learn regression and classification models from Modules 10 and 11.
- Joblib covered next builds on pickle and adds compression and memory mapping for models with large numeric arrays.

### 5.3 Scalability considerations

Pickle copies every array into the file and reads it back fully into memory. For models holding very large NumPy arrays Joblib covered next adds compression and memory mapping which can cut file size and loading time. With protocol 5 plain pickle handles NumPy arrays far better than older protocols did so always measure before assuming one tool is faster.

### 5.4 Where it fits in production

Pickle remains a common choice in production for smaller models or general Python objects that do not contain especially large numeric arrays.

---

## 6. Examples

### 6.1 Beginner example

Saving a trained model to bytes in memory with pickle.dumps then rebuilding it with pickle.loads. The example also shows the protocol marker at the start of the bytes and what happens when you try to pickle a lambda.

```python
import pickle
import numpy as np
from sklearn.linear_model import LogisticRegression

X = np.array([[1.0], [2.0], [3.0], [4.0]])
y = np.array([0, 0, 1, 1])
model = LogisticRegression().fit(X, y)

data = pickle.dumps(model, protocol=5)
print("Type:", type(data).__name__)
print("Starts with protocol byte:", data[:2])

copy = pickle.loads(data)
print("Same coefficient:", np.array_equal(model.coef_, copy.coef_))

try:
    pickle.dumps(lambda value: value * 2)
except (pickle.PicklingError, AttributeError) as error:
    print("Lambda failed:", type(error).__name__)

```

Expected output:

```text
Type: bytes
Starts with protocol byte: b'\x80\x05'
Same coefficient: True
Lambda failed: PicklingError
```

### 6.2 Intermediate example

Saving an entire preprocessing and model pipeline together with Pickle rather than the model alone. Section 7.1 shows the full code. Because the scaler's learned mean and standard deviation travel inside the same file the loaded pipeline scales new input exactly the way training data was scaled.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many small and medium production systems save scikit-learn pipelines with pickle or joblib and load them once when a prediction service starts. The file is produced by the team's own training job and stored in a private bucket so only trusted code ever reaches pickle.load.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example saving and loading a full pipeline with Pickle.

```python
import pickle
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler

X = np.array([[1.0], [2.0], [3.0], [4.0]])
y = np.array([0, 0, 1, 1])

pipeline = Pipeline([
    ("scaler", StandardScaler()),
    ("model", LogisticRegression())
])
pipeline.fit(X, y)

with open("pipeline.pkl", "wb") as file:
    pickle.dump(pipeline, file, protocol=pickle.HIGHEST_PROTOCOL)

with open("pipeline.pkl", "rb") as file:
    loaded_pipeline = pickle.load(file)

print("Prediction:", loaded_pipeline.predict([[1.5], [3.5]]))
print("Scaler mean restored:", loaded_pipeline.named_steps["scaler"].mean_)

```

Expected output:

```text
Prediction: [0 1]
Scaler mean restored: [2.5]
```

### 7.2 Code explanation

- The entire Pipeline object including both the scaler and model is saved together with a single pickle.dump call.
- protocol=pickle.HIGHEST_PROTOCOL asks for the newest byte format which is usually the fastest. Files written with a new protocol cannot be read by much older Python versions.
- Loading the pipeline back reconstructs both the scaling step and the model exactly as they were. The printed scaler mean of 2.5 proves the learned scaling values were restored.
- The test points 1.5 and 3.5 sit clearly on either side of the decision boundary so the predictions are easy to check by eye.

### 7.3 Best coding practices

- Always save the complete pipeline not just the raw model to avoid preprocessing inconsistencies later.
- Never load a pickle file from an untrusted or unknown source.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pickle Python's standard built in serialization module.
- cloudpickle an extended version of pickle that can also serialize lambda functions and functions defined inside other functions.
- pickletools a standard library module that can disassemble a pickle file so you can inspect which imports it will trigger.
- skops.io a scikit-learn focused alternative that checks the types inside a file before loading it.

### 8.2 Frameworks

Scikit-learn and many other Python machine learning libraries are fully compatible with Pickle out of the box.

### 8.3 Tools

Model registries and deployment tools commonly accept pickle files as one of their standard supported model formats.

### 8.4 When to use each

Use Pickle for general Python objects or smaller models. Use Joblib covered next specifically for models with large numeric arrays.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Built directly into Python requiring no additional installation.
- Works with almost any Python object not just machine learning models.

### 9.2 Drawbacks

- Files can be large and slow to load for objects with big numeric arrays compared to Joblib with compression or memory mapping.
- Poses a serious security risk if used to load files from untrusted sources.
- Cannot pickle lambdas local functions open files or network connections.
- Files are tied to the Python classes that created them so library upgrades can break loading.

### 9.3 Trade-offs

Pickle offers unmatched simplicity and universal compatibility. But it trades away the speed and efficiency that Joblib covered next provides for large numeric models.

### 9.4 Common mistakes

- Loading a pickle file received from an untrusted or unknown source.
- Using plain Pickle for very large models where Joblib would perform significantly better.

---

## 10. Best Practices

### 10.1 Industry standards

Use Pickle for general-purpose serialization needs switching to Joblib specifically when large numeric arrays are involved.

### 10.2 Optimization techniques

Save the entire preprocessing and prediction pipeline together to ensure consistent behavior at prediction time.

### 10.3 Performance recommendations

Benchmark Pickle against Joblib for your specific model to decide which tool better fits your performance needs.

---

## 11. Real Company Usage

### 11.1 scikit-learn documentation

The scikit-learn model persistence guide shows pickle as the basic way to save an estimator. It also warns that loading is only supported with the same scikit-learn version and that pickle files must never be loaded from untrusted sources.

### 11.2 Python documentation

The official pickle documentation opens with a warning that the module is not secure and that unpickling data from an untrusted source can execute arbitrary code.

### 11.3 PyTorch

torch.save is built on pickle. Recent PyTorch versions changed torch.load to use weights_only=True by default so it refuses to rebuild arbitrary objects unless you opt in.

### 11.4 Hugging Face

Hugging Face scans uploaded pickle files for dangerous imports and promotes the safetensors format which stores only numbers and cannot run code.

### 11.5 Production architecture

Production Python machine learning systems often use pickle or joblib for scikit-learn models but only for files produced by their own pipelines and stored in access controlled storage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Save a complete preprocessing and model pipeline using Pickle then load it in a separate script to make predictions.

### 12.2 Step-by-step implementation

1. Build a pipeline with a scaler and a classification model.
2. Train the pipeline on sample data.
3. Save the entire pipeline using pickle.dump.
4. Load the pipeline in a new script and confirm predictions match.

### 12.3 Production-ready approach

A production-ready approach tests pickle-serialized pipelines thoroughly across environments before relying on them for live predictions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a version mismatch between scikit-learn versions used for saving and loading causing a pickle file to fail or behave unexpectedly.

### 13.2 Debugging techniques

If loading a pickle file fails check for library version mismatches between the saving and loading environments first.

### 13.3 Monitoring

Track which pickle file version is currently deployed in production for easy rollback if a problem is discovered.

### 13.4 Logging

Log the library versions used when a pickle file was created alongside the file itself for future troubleshooting.

### 13.5 Security

Never load a pickle file from an untrusted source since deserialization can execute arbitrary code embedded in the file. Restrict who can write to the bucket or folder where model files live and consider signing files or recording their SHA256 hash so the serving code can verify the file before loading it.

### 13.6 Cost optimization

For very large models consider Joblib instead of Pickle to reduce both file size and loading time.

---

## 14. Summary

### 14.1 Key takeaways

- Pickle is Python's built-in tool for serializing and deserializing almost any object.
- It is simple and universally compatible requiring no extra installation.
- It poses a security risk when loading files from untrusted sources.

### 14.2 Important points to remember

- Save the entire pipeline not just the raw model.
- Never load pickle files from untrusted sources.
- Consider Joblib for models with large numeric arrays.

### 14.3 Quick revision

Pickle is Python's go-to built-in tool for saving and loading almost any Python object including trained models. The next lesson covers Joblib a specialized alternative that performs faster specifically for large numeric arrays.

