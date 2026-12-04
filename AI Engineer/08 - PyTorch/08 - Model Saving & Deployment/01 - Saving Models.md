# Saving Models

*AI Engineer › PyTorch › Model Saving & Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/saving-models

The previous module covered ways to make training faster and larger. This lesson starts the Model Saving & Deployment module. It covers saving models. That means writing a trained model to disk so it can be reused or deployed without training it again.

![A fully trained model living only in memory saving the model writing it permanently to disk resulting in model reusable later without ever retraining again](../images/saving-models/1785936138703-226510967.png)

*This is exactly what saving a model does: turning something that only exists in memory into something permanent reusable anytime later.*

---

## 1. Introduction

### 1.1 What is it?

Saving a model writes what it has learned to a file. In PyTorch that is usually the state dict. It is an ordered dictionary that maps every parameter and buffer name to its tensor. Buffers include values that are not trained by the optimizer but still matter such as BatchNorm running mean and variance. The model's Python class is not part of the state dict. So the code that defines the architecture must be available when the file is loaded.

### 1.2 Why does it exist?

Saving models exists because a trained model living only in a program's memory disappears the moment that program stops running. Writing it to disk preserves the significant time and compute investment training required.

### 1.3 Why should you learn it?

This starts the Model Saving & Deployment module building on the entire training pipeline covered earlier turning a trained model into something genuinely usable beyond the training session itself.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Printing and filing an important document rather than leaving it open only in an unsaved browser tab protects it from being lost the moment the computer restarts. Saving a model gives that same permanent protection to a trained model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team accidentally closed their training notebook after a long expensive training run without ever saving the final model losing the entire result and needing to retrain from scratch. Adding a simple save step at the end of training would have prevented that costly mistake entirely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The entire training pipeline covered in earlier modules produces a trained model living in memory. Saving that model is the essential final step turning it into something that survives beyond the current program useful for any real deployment or later reuse.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| State dict | A dictionary holding just a model's learned weights without its architecture code |
| Full model save | Saving both a model's architecture and its weights together in one file |
| Serialization | The general process of converting an in-memory object into a storable file format |

### 3.2 Fundamental principles

A training checkpoint covered earlier is meant for resuming training. Saving a finished model instead is meant for deployment and reuse not resuming.

There are several ways to save a PyTorch model. Each one suits a different purpose.

| Method | What is stored | Needs the model class to load | Typical use |
|---|---|---|---|
| torch.save(model.state_dict()) | Weights and buffers only | Yes | The standard PyTorch way. Recommended by the PyTorch docs |
| torch.save(model) | The whole object via Python pickle | Yes and the same module path | Quick experiments only. Breaks when code moves and is unsafe to load from strangers |
| safetensors save_file | Tensors only in a simple safe format | Yes | Sharing weights. Default format on the Hugging Face Hub |
| TorchScript or ONNX export | Weights plus the computation graph | No | Serving without the Python class. Covered later in this module |

Safety matters when you load files. A pickle file can run arbitrary code while it is being loaded. Since PyTorch 2.6 torch.load uses weights_only=True by default. It refuses anything other than tensors and plain Python types. A state dict loads fine under this rule. A whole pickled model does not. The safetensors format cannot hold code at all. It also loads fast with memory mapping.

![A training checkpoint covered earlier meant for resuming training compared with saving a finished model meant for deployment and reuse not resuming](../images/saving-models/1785936141212-578647628.png)

*This comparison shows exactly how saving a finished model differs in purpose from a mid-training checkpoint even though the underlying mechanics look similar.*

### 3.3 Important components

- The state dict holding a model's learned weights the most common and recommended thing to save.
- The model architecture needed alongside a state dict to correctly reconstruct the model later.
- The saved file itself stored on disk or a remote storage system for later access.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Finish training a model to a satisfactory result.
> - Choose what to save full model or just weights state dict.
> - Write the chosen data to a file on disk.
> - The model is ready to be loaded and reused anytime later.

### 4.2 Internal processing

When you call torch.save on a state dict PyTorch writes a zip archive. Each tensor's raw bytes are stored separately and a small pickle describes the dictionary structure. Tensors keep their device and dtype. So a model saved on a GPU loads on a GPU unless you pass map_location="cpu" while loading. A good habit is to save the config used to build the model (layer sizes and so on) next to the weights. Then the loading code can rebuild the right architecture before loading the weights into it.

![Finishing training a model to a satisfactory result choosing what to save full model or just weights state dict writing the chosen data to a file on disk model ready to be loaded and reused anytime later](../images/saving-models/1785936143200-238588997.png)

*This flow is exactly the practical process behind saving a finished trained model.*

### 4.3 Data flow

Reasons to save a finished model are simple. You never train the same model twice. You can share it and deploy it and compare it with later versions. And the time and money spent on training are protected.

![Why save a finished model instead of leaving it in memory including avoiding ever retraining the same model from scratch letting a model be shared deployed or reused anywhere later and protecting the real investment made training the model](../images/saving-models/1785936146402-52916961.png)

*Recognizing these benefits together is exactly what a developer needs to see why saving a model is a non-negotiable final step after training completes.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A finished trained model needing to survive beyond the current session has its weights or full architecture saved to a file on disk. That saved file stores safely ready for later use or sharing letting the model be deployed or reused without ever retraining again.

![A finished trained model needing to survive beyond the current session model weights or full architecture saved to a file on disk saved file stored safely ready for later use or sharing model deployed or reused without ever retraining again](../images/saving-models/1785936149166-900102239.png)

*This end-to-end view is exactly how saving a model fits into a real project as the essential bridge between training and any later use.*

### 5.2 Component interaction

- The next lesson covers loading models bringing a saved model back for reuse or deployment.
- This starts the Model Saving & Deployment module building on the entire training pipeline covered earlier.
- It also connects to saving checkpoints covered in the Training Pipeline module that uses similar tools but serves a different mid-training purpose.

### 5.3 Scalability considerations

A saved model's size is roughly the number of parameters times the bytes per value. That is 4 bytes in float32 and 2 bytes in float16 or bfloat16. A 125 million parameter model is about 500 MB in float32. A 7 billion parameter model is about 14 GB in bfloat16. Large models are usually saved in several shard files of a few gigabytes each with an index file listing which tensor is in which shard.

### 5.4 Where it fits in production

In production a saved model is usually stored in a model registry or object storage with a version number. The registry records the training data version and the metrics so anyone can trace exactly which file is running.

---

## 6. Examples

### 6.1 Beginner example

The first example trains a small model with BatchNorm. It saves the state dict and reloads it into a fresh model to prove nothing was lost.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(4, 8), nn.BatchNorm1d(8), nn.ReLU(), nn.Linear(8, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
x, y = torch.randn(64, 4), torch.randn(64, 1)
for _ in range(20):
    optimizer.zero_grad()
    nn.functional.mse_loss(model(x), y).backward()
    optimizer.step()

torch.save(model.state_dict(), "model_weights.pt")
print("saved keys:", list(model.state_dict().keys()))

restored = nn.Sequential(nn.Linear(4, 8), nn.BatchNorm1d(8), nn.ReLU(), nn.Linear(8, 1))
restored.load_state_dict(torch.load("model_weights.pt", weights_only=True))
model.eval()
restored.eval()
with torch.no_grad():
    print("same predictions after reload:", torch.equal(model(x), restored(x)))
```

Output:

```text
saved keys: ['0.weight', '0.bias', '1.weight', '1.bias', '1.running_mean', '1.running_var', '1.num_batches_tracked', '3.weight', '3.bias']
same predictions after reload: True
```

The keys include BatchNorm's running_mean running_var and num_batches_tracked buffers. These are not trained by the optimizer but are needed for correct predictions in eval mode. The reloaded model gives exactly the same output. Index 2 is missing since ReLU has nothing to save.

### 6.2 Intermediate example

The second example saves weights with safetensors and the model's config as JSON. It then rebuilds the model from those two files. It also shows what happens when you pickle the whole model object.

```python
import json
import torch
import torch.nn as nn
from safetensors.torch import save_file, load_file


class TinyNet(nn.Module):
    def __init__(self, in_features, hidden):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(in_features, hidden), nn.ReLU(), nn.Linear(hidden, 1))

    def forward(self, x):
        return self.net(x)


config = {"in_features": 4, "hidden": 16}
model = TinyNet(**config)

save_file(model.state_dict(), "model.safetensors")
with open("config.json", "w") as f:
    json.dump(config, f)

with open("config.json") as f:
    rebuilt = TinyNet(**json.load(f))
rebuilt.load_state_dict(load_file("model.safetensors"))
print("safetensors round trip ok:", all(torch.equal(a, b) for a, b in zip(model.state_dict().values(), rebuilt.state_dict().values())))

torch.save(model, "full_model.pt")
try:
    torch.load("full_model.pt")
except Exception as error:
    print("loading a pickled full model with the default settings fails:", type(error).__name__)
```

Output:

```text
safetensors round trip ok: True
loading a pickled full model with the default settings fails: UnpicklingError
```

The config file tells the loader how to rebuild TinyNet and the safetensors file fills in the weights. The full pickled model fails to load under PyTorch's safe default. Passing weights_only=False would load it. Only do that for files you created yourself since it allows code execution.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team finishes training a large recommendation model and saves its state dict to a versioned model registry ensuring the trained model is permanently preserved and easily retrievable for deployment.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a save_model function that stores the state dict together with the config needed to rebuild the model. A short load_model function checks that the file works. Loading is covered fully in the next lesson.

```python
import torch
import torch.nn as nn


class SimpleModel(nn.Module):
    def __init__(self, in_features=4):
        super().__init__()
        self.linear = nn.Linear(in_features, 1)

    def forward(self, x):
        return self.linear(x)


def save_model(model, path, config):
    torch.save({"config": config, "state_dict": model.state_dict()}, path)


def load_model(path):
    bundle = torch.load(path, map_location="cpu", weights_only=True)
    model = SimpleModel(**bundle["config"])
    model.load_state_dict(bundle["state_dict"])
    return model.eval()


if __name__ == "__main__":
    torch.manual_seed(0)
    model = SimpleModel(in_features=4)
    save_model(model, "trained_model.pt", {"in_features": 4})

    reloaded = load_model("trained_model.pt")
    sample = torch.randn(3, 4)
    print("Saved keys:", list(model.state_dict().keys()))
    print("Reloaded model gives identical output:", torch.equal(model(sample), reloaded(sample)))
```

Output:

```text
Saved keys: ['linear.weight', 'linear.bias']
Reloaded model gives identical output: True
```

### 7.2 Code explanation

- state_dict holds the learned weights and buffers keyed by name. Here that is linear.weight and linear.bias.
- Saving the config with the weights means the loader knows which architecture to build.
- map_location="cpu" lets a file saved on a GPU load on a machine without one.
- weights_only=True works because the file holds only tensors and plain Python values.
- The final check proves the reloaded model gives exactly the same output as the original.

### 7.3 Best coding practices

- Save the state dict rather than the whole model object. It is more portable and safe to load.
- Save the model config next to the weights so the architecture can be rebuilt correctly.
- If the model was wrapped in DDP save model.module.state_dict() so the keys do not start with module.
- Use safetensors when you share weights with other people or publish them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing torch.save and state_dict as the standard tools for saving a model.
- safetensors from Hugging Face providing save_file and load_file for safe and fast weight files.
- MLflow and similar model registries for versioning saved models across a team.

### 8.2 Frameworks

MLOps platforms commonly automate saving a trained model to a versioned registry as a standard part of a training pipeline.

### 8.3 Tools

Cloud storage tools commonly host saved model files making them accessible to a deployment system anywhere.

### 8.4 When to use each

Save a state dict for most use cases since it is portable and only save a full model object when a specific reason genuinely requires it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Saving a model avoids ever needing to retrain the same model from scratch again.
- It lets a model be shared deployed or reused anywhere later well beyond the original training session.

### 9.2 Drawbacks

- A saved state dict alone requires the exact matching model architecture code to load correctly.
- Saved model files can consume significant disk space for a very large model.

### 9.3 Trade-offs

Saving just a state dict trades a small amount of extra care keeping matching architecture code available for a more portable stable saved format.

### 9.4 Common mistakes

- Forgetting to save a model after a long expensive training run.
- Pickling the whole model object and then finding it will not load after the code is moved or after upgrading to a PyTorch version with weights_only=True as default.
- Saving only the weights without the config so nobody knows the layer sizes needed to rebuild the model.
- Loading pickle files from untrusted sources with weights_only=False.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice saves a model's state dict along with clear versioning and metadata to a dedicated model registry or storage system.

### 10.2 Optimization techniques

Save models to durable remote storage rather than only a local disk protecting against hardware failure or accidental deletion.

### 10.3 Performance recommendations

Save immediately after training completes and confirm the saved file loads correctly before considering training finished.

---

## 11. Real Company Usage

### 11.1 Hugging Face save_pretrained

Transformers models are saved with save_pretrained. It writes the weights as model.safetensors (sharded for large models) plus a config.json describing the architecture. That is the same weights plus config pattern as this lesson.

### 11.2 safetensors format

Hugging Face created safetensors to replace pickle based weight files. In 2023 it had an external security audit by Trail of Bits and it became the default format on the Hugging Face Hub.

### 11.3 PyTorch 2.6 default change

PyTorch 2.6 changed the default of torch.load to weights_only=True. That closed a long-standing risk of running hidden code when loading model files. It is why saving state dicts with plain values matters.

### 11.4 torchvision pretrained weights

torchvision ships pretrained models such as ResNet as state dict files. Calling a model builder with weights downloads that file and loads it into the matching architecture code.

### 11.5 MLflow model registry

MLflow can log a PyTorch model with mlflow.pytorch.log_model and register it in a model registry. Every saved version gets a number and links to the run that produced it.

### 11.6 Hub pickle scanning

The Hugging Face Hub scans uploaded pickle based files for dangerous imports and flags them. It is a public sign of how real the risk of malicious model files is.

### 11.7 Production architecture

A typical production architecture automatically saves every finished model to a versioned registry making it easy to track retrieve and deploy any specific trained version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small model and save its state dict confirming the saved file exists.

### 12.2 Step-by-step implementation

1. Build and train a small model for a few epochs on sample data.
2. Save the model's state dict to a file after training completes.
3. Confirm the saved file exists and check its size.
4. Discuss what additional information you would want saved alongside the weights for easier reuse later.

### 12.3 Production-ready approach

A production-ready approach saves a state dict with clear versioning and metadata to durable storage confirming the saved file loads correctly before considering the job done.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to save a model at all after a long training run or saving to a temporary location that gets cleaned up automatically.

### 13.2 Debugging techniques

When a saved model seems to be missing check the exact save path used and confirm it points to durable persistent storage.

### 13.3 Monitoring

Monitor that a save step actually completes successfully at the end of every training run catching a silent failure early.

### 13.4 Logging

Log the exact save path and timestamp for every saved model supporting a clear audit trail of trained model versions.

### 13.5 Security

Ensure a saved model file especially one trained on sensitive data is stored with appropriate access controls.

### 13.6 Cost optimization

Reliably saving a finished model avoids the far larger cost of accidentally losing a trained model and needing to retrain it entirely.

---

## 14. Summary

### 14.1 Key takeaways

- Saving a model writes its trained weights permanently to a file on disk.
- It protects the significant time and compute investment training required.
- Saving a state dict rather than a full model object is the recommended more portable approach.

### 14.2 Important points to remember

- Always save a model immediately after training completes.
- Prefer saving a state dict over a full model object for portability.
- The next lesson covers loading models bringing a saved model back for reuse or deployment.

### 14.3 Quick revision

Saving a model writes its trained weights permanently to disk protecting the training investment and enabling reuse without ever retraining again. The next lesson covers loading models bringing a saved model back for reuse or deployment.

