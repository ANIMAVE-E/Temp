# Model Serialization

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/model-serialization

The previous module covered multimodal deep learning models that handle more than just text. This module covers production deep learning, which means deploying models reliably at scale. This lesson introduces model serialization. It is the foundational step of saving a trained model so it can be used later.

![A trained deep learning model saved to a portable file format ready to load anywhere](../images/model-serialization/1785844296833-383524085.png)

*This is exactly what model serialization does: it packages a trained model into a file that can be loaded and used elsewhere.*

---

## 1. Introduction

### 1.1 What is it?

Model serialization saves a trained model's learned weights (and sometimes its structure) into a file so it can be loaded and reused later without retraining. Deserialization is the reverse step. It reads that file back into memory so the model can make predictions again.

In PyTorch the learned weights live in a dictionary called the state_dict. Each key is a layer name such as 0.weight and each value is a tensor. Saving a model usually means saving this dictionary to disk.

### 1.2 Why does it exist?

Model serialization exists because training a model is expensive and time-consuming. A training run can use hours of GPU time. When the Python process ends every weight in memory is lost. A trained model has to persist beyond the training session to actually be useful.

### 1.3 Why should you learn it?

Model serialization is the first step in taking any trained model from a notebook into production. ONNX export, TensorRT engines, serving and batch inference later in this module all start from a saved model file. Getting it wrong causes silent bugs such as a model that loads but gives different answers. It can also cause security holes, because some formats can run code when they are loaded.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Saving a finished document to a file lets someone reopen and use it later without redoing all the work that went into writing it. Model serialization does the same thing for a trained model saving it so it can be reused without retraining.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team spends significant time and compute training a model and needs to deploy it to serve real users without retraining it every time. Model serialization solves this by saving the trained model to a file that can be loaded instantly whenever needed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without model serialization every deployment would require retraining a model from scratch an impractical and wasteful approach given how expensive training can be.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Serialization | Saving a model's weights and structure into a file |
| Deserialization | Loading a saved model file back into memory for use |
| state_dict | PyTorch dictionary mapping each parameter and buffer name to its tensor |
| Checkpoint | A saved snapshot during training. It usually holds model weights plus optimizer state and the epoch number |
| Pickle | Python's built in object serializer. torch.save uses it and loading an untrusted pickle can run arbitrary code |
| safetensors | A format that stores only raw tensors and a JSON header. Loading it cannot execute code |
| SavedModel and .keras | TensorFlow and Keras native formats that store weights together with the computation graph or layer config |

### 3.2 Fundamental principles

A trained model in memory gets serialized into a file on disk. This file can be loaded back later for inference.

![A trained model in memory being serialized into a file on disk and this file being loaded back later for inference](../images/model-serialization/1785782154420-74915224.png)

*This save-and-load cycle is exactly what allows a trained model to be reused long after the original training session ends.*

### 3.3 Important components

- The model's trained weights the actual learned numeric values.
- The model's architecture definition describing how these weights are structured and used.
- A file format determining how this information gets saved and loaded.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Finish training a model until it reaches acceptable performance.
> - Serialize the model's weights and architecture into a file using a chosen format.
> - Store this file somewhere accessible like local storage or a model registry.
> - Load the file back into memory whenever the model needs to run inference.

### 4.2 Internal processing

Internally serialization converts a model's in-memory representation into bytes that can be written to disk and later reconstructed exactly. Weights are stored bit for bit, so a correctly loaded model gives exactly the same outputs as before saving.

Formats differ in what else they store. torch.save writes a zip archive. Inside it a pickle file describes the Python objects and separate entries hold the raw tensor data. safetensors writes a small JSON header with each tensor's name, dtype, shape and byte offset, followed by one block of raw bytes. TensorFlow SavedModel stores the weights together with a serialized computation graph, so it can run without the original Python class.

### 4.3 Data flow

A trained model's state flows out to a saved file during serialization then flows back into memory during deserialization whenever the model needs to be used again.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A native framework format is simple but tied to one specific framework. A portable format covered in the next lesson works across different frameworks instead. This is a key choice when serializing a model.

![A native framework format being simple but tied to one framework and a portable format working across different frameworks as a choice when serializing a model](../images/model-serialization/1785782156024-174671282.png)

*This choice between native and portable formats is exactly what the next lesson on ONNX explores in more depth.*

### 5.2 Component interaction

- Model serialization is the first step needed before any of the deployment techniques covered later in this module.
- It applies to every model architecture covered throughout this entire course regardless of type.
- ONNX covered in the next lesson offers a portable alternative to native framework serialization.

### 5.3 Scalability considerations

Very large models produce very large files. A 7 billion parameter model in 16 bit precision needs about 14 GB just for weights (7 billion × 2 bytes). Libraries therefore split such checkpoints into several shards with an index file that maps each tensor to its shard. safetensors files can also be memory mapped. The loader reads tensors straight from disk when they are needed instead of copying the whole file into RAM first, which cuts model startup time in production.

### 5.4 Where it fits in production

Every production model deployment starts by loading a serialized model file making this step foundational to the entire deployment process.

---

## 6. Examples

### 6.1 Beginner example

Save a small model's state_dict, load it into a freshly built model of the same architecture and confirm that the predictions are identical. Note the weights_only=True argument. Since PyTorch 2.6 this is the default for torch.load, and it refuses to unpickle arbitrary Python objects.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

def build_model():
    return nn.Sequential(nn.Linear(10, 5), nn.ReLU(), nn.Linear(5, 1))

model = build_model()
x = torch.randn(4, 10)
model.eval()
with torch.no_grad():
    before = model(x)

torch.save(model.state_dict(), "model_weights.pt")

loaded_model = build_model()
state = torch.load("model_weights.pt", weights_only=True)
loaded_model.load_state_dict(state)
loaded_model.eval()

with torch.no_grad():
    after = loaded_model(x)

print(list(state.keys()))
print("Outputs match:", torch.equal(before, after))
```

```text
['0.weight', '0.bias', '2.weight', '2.bias']
Outputs match: True
```

The keys come from the layer positions inside nn.Sequential. Index 1 is the ReLU, which has no weights, so it does not appear.

### 6.2 Intermediate example

Compare three ways of saving the same model. The state_dict and safetensors files are almost the same size because both mostly hold the same raw float32 numbers. The full model pickle is slightly bigger and it also stores a reference to the Python class. That is why a plain torch.load call with the safe default rejects it.

```python
import os
import torch
import torch.nn as nn
from safetensors.torch import save_file, load_file

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(512, 256), nn.ReLU(), nn.Linear(256, 10))

torch.save(model.state_dict(), "weights.pt")
save_file(model.state_dict(), "weights.safetensors")
torch.save(model, "full_model.pt")

for path in ["weights.pt", "weights.safetensors", "full_model.pt"]:
    print(f"{path:22s} {os.path.getsize(path) / 1024:.1f} KB")

restored = nn.Sequential(nn.Linear(512, 256), nn.ReLU(), nn.Linear(256, 10))
restored.load_state_dict(load_file("weights.safetensors"))
x = torch.randn(2, 512)
print("safetensors round trip exact:", torch.equal(model(x), restored(x)))

try:
    torch.load("full_model.pt")
except Exception as e:
    print("Plain torch.load of a pickled full model fails:", type(e).__name__)
```

```text
weights.pt             525.2 KB
weights.safetensors    523.3 KB
full_model.pt          526.6 KB
safetensors round trip exact: True
Plain torch.load of a pickled full model fails: UnpicklingError
```

Loading the full model would need torch.load(path, weights_only=False). Use that only for files you created yourself, because it runs whatever the pickle contains.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team stores each trained model in a model registry such as the MLflow Model Registry. Every entry holds the serialized weights plus metadata such as the training run ID, dataset version and evaluation metrics. The serving system asks the registry for a named version, for example version 12 of fraud-detector. A rollback is then just a switch back to version 11, and the exact model used in production can always be reproduced.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a training checkpoint in PyTorch. It saves the model weights together with the optimizer state, epoch and loss so training can resume exactly where it stopped. Optimizers such as Adam keep running averages for every parameter. If you save only the model weights, those averages are lost and the resumed training behaves differently.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(10, 5), nn.ReLU(), nn.Linear(5, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)

x, y = torch.randn(64, 10), torch.randn(64, 1)
for epoch in range(3):
    optimizer.zero_grad()
    loss = nn.functional.mse_loss(model(x), y)
    loss.backward()
    optimizer.step()

checkpoint = {
    "epoch": epoch,
    "model_state": model.state_dict(),
    "optimizer_state": optimizer.state_dict(),
    "loss": loss.item(),
}
torch.save(checkpoint, "checkpoint.pt")

ckpt = torch.load("checkpoint.pt", weights_only=True)
model2 = nn.Sequential(nn.Linear(10, 5), nn.ReLU(), nn.Linear(5, 1))
optimizer2 = torch.optim.Adam(model2.parameters(), lr=1e-3)
model2.load_state_dict(ckpt["model_state"])
optimizer2.load_state_dict(ckpt["optimizer_state"])
print("Resume from epoch", ckpt["epoch"] + 1)
print("Adam step count:", optimizer2.state_dict()["state"][0]["step"].item())
```

```text
Resume from epoch 3
Adam step count: 3.0
```

### 7.2 Code explanation

- torch.save writes the checkpoint dictionary to disk. Tensors, numbers and nested dictionaries are all allowed with weights_only loading.
- torch.load with weights_only=True restores the dictionary but refuses arbitrary Python objects, which keeps loading safe.
- load_state_dict copies the saved tensors into a model and optimizer built with the same architecture and settings. A mismatched layer name or shape raises an error.
- The Adam step count of 3 shows the optimizer state came back too, so learning rate schedules and momentum continue correctly.

### 7.3 Best coding practices

- Save the state_dict rather than the whole model object. Keep the code that builds the architecture in version control next to it.
- Call model.eval() after loading for inference so dropout and batch normalisation switch to inference behaviour.
- Use safetensors for weights you share or download, because it cannot execute code on load.
- Version serialized model files clearly and track which training run and dataset produced each one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.save and torch.load for state_dicts and checkpoints.
- safetensors: safe and fast tensor storage used by default by Hugging Face transformers save_pretrained.
- TensorFlow and Keras: the SavedModel format for TF Serving and the .keras zip format for Keras models.
- joblib or pickle: common for scikit-learn models. They carry the same code execution risk as any pickle.
- ONNX: a framework neutral graph format covered in the next lesson.

### 8.2 Frameworks

Hugging Face transformers wraps serialization in save_pretrained and from_pretrained. These write the weights as model.safetensors plus a config.json describing the architecture, so a model can be rebuilt without your training code.

### 8.3 Tools

Model registry tools such as the MLflow Model Registry, Weights and Biases artifacts and the Hugging Face Hub store versioned model files with their metadata so a team can find, compare and roll back models.

### 8.4 When to use each

Use native framework serialization when staying within one framework. Use a portable format like ONNX covered in the next lesson when cross-framework compatibility matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Allows a trained model to be reused without retraining.
- Enables sharing and deploying models across different systems and environments.

### 9.2 Drawbacks

- Native serialization formats are often tied to a specific framework limiting portability.
- Very large models produce large files that need careful storage management.

### 9.3 Trade-offs

Native serialization formats are simple and fast to use but a portable format covered in the next lesson offers more flexibility across different deployment environments.

### 9.4 Common mistakes

- Losing track of which architecture version matches a specific saved weights file.
- Not versioning serialized models clearly making it hard to reproduce a specific production deployment later.
- Saving only the model weights during training and then trying to resume. The optimizer state and learning rate schedule are lost, so the resumed run behaves differently.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice stores serialized models in a versioned model registry tracking exactly which training run produced each saved file.

### 10.2 Optimization techniques

Generic compression such as gzip saves very little on trained weights because float values look almost random. Real size savings come from lower precision (float16 or bfloat16 halves the file) and from quantization, which is covered later in this module. Sharding large checkpoints also makes downloads resumable and lets loaders fetch shards in parallel.

### 10.3 Performance recommendations

Test that a deserialized model produces identical outputs to the original trained model before relying on it in production.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face created the safetensors format and transformers now saves weights as safetensors by default. Most models on the Hugging Face Hub are published in this format, so loading a downloaded model does not run untrusted pickle code.

### 11.2 Meta and PyTorch

PyTorch, which began at Meta, changed the default of torch.load to weights_only=True in version 2.6. The change was made because loading untrusted pickle files was a well known way to run malicious code on a machine.

### 11.3 Google

Google's TensorFlow Serving loads models in the SavedModel format. A SavedModel directory holds the graph and the variables, so the serving process does not need the Python code that defined the model.

### 11.4 Microsoft

Microsoft and Facebook launched the ONNX format in 2017 so that a model trained in one framework could be loaded by another. Microsoft's ONNX Runtime runs these files, as the next lesson shows.

### 11.5 Amazon

Amazon SageMaker expects trained model artifacts to be packaged as a model.tar.gz file in Amazon S3. Its hosting containers download and unpack this archive and then load the serialized model inside it.

### 11.6 OpenAI

When OpenAI released its open weight gpt-oss models in 2025 it published them on the Hugging Face Hub as sharded safetensors files with a config file, the same pattern described in this lesson.

### 11.7 Production architecture

A typical production service downloads a specific model version from the registry when a container starts, loads it once into memory (often memory mapped from safetensors) and keeps it there to serve every request. A health check only reports ready after the model has loaded and answered a test input.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a simple model serialize it and build a small script that loads and uses it for inference.

### 12.2 Step-by-step implementation

1. Train a small model on a simple dataset.
2. Serialize the trained model to a file.
3. Write a separate script that loads this file and runs inference on new data.
4. Confirm the loaded model produces the same results as the original trained model.

### 12.3 Production-ready approach

A production-ready approach stores serialized models in a versioned registry with clear metadata tracking training details for each saved model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Loading weights into an architecture that does not match the one used in training. PyTorch raises missing or unexpected key errors, or size mismatch errors.
- Keys prefixed with module. because the model was saved while wrapped in DataParallel or DistributedDataParallel. Save model.module.state_dict() instead or strip the prefix.
- Forgetting model.eval() after loading, so dropout stays active and predictions change on every call.
- Old scripts that saved a full model object fail with UnpicklingError on PyTorch 2.6 and later because torch.load now defaults to weights_only=True.

### 13.2 Debugging techniques

If a loaded model behaves unexpectedly, compare the saved keys and shapes with model.state_dict() of the freshly built model. Then run the same fixed input through the original and the loaded model and check torch.equal on the outputs, as in the beginner example.

### 13.3 Monitoring

Monitor which serialized model version is currently deployed in production ensuring it matches the intended tested version.

### 13.4 Logging

Log the exact serialized model file and version used for each deployment for traceability.

### 13.5 Security

Never load a pickle based file (a .pt, .pth, .pkl or joblib file) from an untrusted source with weights_only=False or plain pickle.load. Unpickling can execute arbitrary Python code. Prefer safetensors for shared weights and keep torch.load at its safe default.

### 13.6 Cost optimization

Store weights in 16 bit precision when the model is served in 16 bit. This halves file size and download time compared with float32. Delete old training checkpoints that are not linked to any registered model version.

---

## 14. Summary

### 14.1 Key takeaways

- Model serialization saves a trained model's weights and structure to a file for later reuse.
- It is the essential first step before deploying any trained model to production.
- Native formats are simple but framework-specific unlike the portable formats covered next.

### 14.2 Important points to remember

- Always verify a deserialized model matches the original trained model's behavior.
- Versioning serialized models carefully supports reproducibility in production.
- The next lesson covers ONNX a portable format that works across frameworks.

### 14.3 Quick revision

Model serialization saves a trained model's weights and structure into a file allowing it to be reused for inference without retraining. The next lesson covers ONNX a portable serialization format that works across different frameworks unlike the native formats covered here.

