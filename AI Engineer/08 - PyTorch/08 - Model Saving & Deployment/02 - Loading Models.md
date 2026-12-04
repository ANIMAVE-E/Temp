# Loading Models

*AI Engineer › PyTorch › Model Saving & Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/loading-models

The previous lesson covered saving models which writes a trained model's weights to disk. This lesson covers loading models. You will bring that saved file back into a working model without retraining it and you will learn the small details that decide whether loading works on the first try or fails with a confusing error.

![A saved model file sitting on disk loading restoring it into a working ready-to-use model resulting in model making predictions again without ever retraining](../images/loading-models/1785936230144-70023549.png)

*This is exactly what loading a model does: turning a saved file back into a fully working model ready to make predictions immediately.*

---

## 1. Introduction

### 1.1 What is it?

Loading a model means two separate steps. First you build a fresh model object from your Python class so that every layer exists with the right shape. Then you read the saved state dict from disk with torch.load and copy its tensors into that object with load_state_dict. The state dict is only a dictionary that maps layer names such as fc1.weight to tensors. It does not contain your class code. That is why the matching architecture must already exist before the weights can go in.

### 1.2 Why does it exist?

Saving alone is not enough. A file full of numbers is useless until it is placed back into the right layers on the right device in the right mode. Loading exists to do that placement safely and predictably. It also lets you resume an interrupted training run because a full checkpoint can restore the optimizer state and the epoch number along with the weights.

### 1.3 Why should you learn it?

Almost every real use of a trained model starts with loading it. A web API loads it at startup. A teammate loads your file to reproduce a result. A training job loads the last checkpoint after a crash. Knowing how map_location strict and weights_only behave saves hours of debugging when the file was written on a different machine or by a slightly different version of the code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a saved document in a filing cabinet. Pulling it out takes seconds while rewriting it from memory would take hours and might not even be accurate. But the document only makes sense if it goes back into the right folder. Loading a model is the same. The weights are the document and your model class is the folder they must fit into.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trained a model on a GPU server and saved it. On the CPU only deployment server the load failed because the tensors were tagged as CUDA tensors. A week later a second failure came because the training code had wrapped the model in DataParallel so every key started with module. and nothing matched. Passing map_location and stripping the prefix fixed both problems. Neither needed any retraining.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Saving models from the previous lesson puts the learned numbers on disk. Loading is the step that turns those numbers back into a working model for deployment for sharing with a team or for resuming training in a new environment.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| state_dict | A dictionary that maps each parameter and buffer name to its tensor such as fc1.weight or bn.running_mean |
| torch.load | Reads a saved file back into Python objects. With weights_only=True it only accepts tensors and simple containers |
| load_state_dict | Copies tensors from a state dict into a model instance whose layer names and shapes match |
| map_location | Tells torch.load which device the loaded tensors should go to such as cpu or cuda:0 |
| strict | When True (the default) every key must match exactly. When False missing and extra keys are reported instead of raising an error |
| weights_only | A safety setting. It is True by default since PyTorch 2.6 and stops a file from running arbitrary Python code while it is unpickled |
| eval mode | model.eval() switches dropout off and makes batch normalization use its stored running statistics |

### 3.2 Fundamental principles

Retraining a model from scratch is slow and expensive and it may not even reproduce the same weights. Loading a saved model is fast and exact. The one rule that makes loading reliable is that the keys and tensor shapes in the file must match the model object you build. If they match the loaded model behaves exactly like the one you saved.

![Retraining a model from scratch being slow expensive and completely unnecessary compared with loading a saved model being fast cheap and ready in seconds](../images/loading-models/1785936232148-733472556.png)

*This comparison shows exactly why loading a model correctly matters so much: the alternative is a genuinely wasteful unnecessary retraining process.*

### 3.3 Important components

- The model class code. It must build the same layers with the same names and shapes as the model that was saved.
- The saved file. Usually a plain state dict or a checkpoint dictionary that holds the model state dict plus optimizer state and the epoch.
- torch.load which reads the file onto the device given by map_location.
- load_state_dict which copies the tensors into the model and returns a report of missing and unexpected keys.
- model.eval() or model.train() which sets the mode you need next.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a model instance from the same class with the same constructor arguments.
> - Read the file with torch.load using map_location and weights_only=True.
> - Copy the tensors in with load_state_dict.
> - Move the model to the target device with .to(device).
> - Call model.eval() for predictions or model.train() to continue training.

### 4.2 Internal processing

Under the hood torch.load unpickles the file and rebuilds each tensor. map_location decides where each storage lands so a file saved from cuda:0 can be read on a laptop with no GPU. load_state_dict then walks through the model's own parameter names. For each name it checks that the file has a tensor with the same shape and copies the values in place. Any mismatch in shape always raises an error. Missing or extra names raise an error only when strict is True.

![Creating a model instance with the matching architecture loading the saved state dict file from disk applying the loaded weights into the model instance model ready immediately to make predictions or continue training](../images/loading-models/1785936233961-104870283.png)

*This flow is exactly the practical process behind correctly loading a saved model.*

### 4.3 Data flow

Data moves in one direction. Bytes on disk become tensors in memory on the device chosen by map_location. Those tensors are copied into the parameters of the fresh model. The model is moved to its serving device and set to eval mode. From that point inputs flow through it exactly as they did before saving so the predictions match the original model to the last decimal.

![Why loading a saved model correctly matters so much including restoring a fully trained model in seconds not hours letting a model be deployed anywhere it is needed and supporting sharing a trained model across a whole team](../images/loading-models/1785936235779-117931813.png)

*Recognizing these benefits together is exactly what a developer needs to see why loading a model correctly completes the value saving it created.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A new environment needing a previously trained model has the matching model architecture created and saved weights loaded in. The model restores to its exact trained state ready immediately and can be deployed or used directly without any retraining needed.

![A new environment needing a previously trained model matching model architecture created and saved weights loaded in model restored to its exact trained state ready immediately model deployed or used directly without any retraining needed](../images/loading-models/1785936237613-747849671.png)

*This end-to-end view is exactly how loading a model fits into deploying or reusing a trained model in any new environment.*

### 5.2 Component interaction

- This builds directly on saving models from the previous lesson.
- It reuses the checkpoint ideas from the Training Pipeline module where a checkpoint also stores optimizer state and the epoch.
- The next lesson covers TorchScript which captures a model so that it can be saved and run without your Python class code.

### 5.3 Scalability considerations

Large models change the picture. Reading a multi gigabyte file normally needs memory for both the file contents and the freshly built model. Two options help. torch.load(..., mmap=True) maps the file into memory instead of reading it all at once. Building the model under torch.device("meta") creates layers without allocating real storage and load_state_dict(state, assign=True) then uses the loaded tensors directly. Together they cut peak memory and startup time noticeably.

```python
import torch
import torch.nn as nn
torch.save(nn.Linear(1024, 1024).state_dict(), "big.pt")
with torch.device("meta"):
    model = nn.Linear(1024, 1024)
state = torch.load("big.pt", mmap=True, weights_only=True)
model.load_state_dict(state, assign=True)
print(model.weight.device, model.weight.shape)
```

```text
cpu torch.Size([1024, 1024])
```

### 5.4 Where it fits in production

In production a model is loaded once when the service process starts. Health checks usually report the service as ready only after loading succeeds and a warm up prediction has run. Requests then reuse the same in memory model for hours or days.

---

## 6. Examples

### 6.1 Beginner example

The first example saves a tiny model loads it into a fresh instance and proves that the prediction is identical. This is the basic round trip you will use most often.

```python
import torch
import torch.nn as nn


class SimpleModel(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(4, 1)

    def forward(self, x):
        return self.linear(x)


def load_model(path, device="cpu"):
    model = SimpleModel()
    state_dict = torch.load(path, map_location=device, weights_only=True)
    model.load_state_dict(state_dict)
    model.to(device)
    model.eval()
    return model


if __name__ == "__main__":
    torch.manual_seed(0)
    trained = SimpleModel()
    torch.save(trained.state_dict(), "trained_model.pt")

    model = load_model("trained_model.pt")
    x = torch.ones(1, 4)

    with torch.inference_mode():
        before = trained(x)
        after = model(x)

    print("Prediction before saving:", round(before.item(), 4))
    print("Prediction after loading:", round(after.item(), 4))
    print("Identical:", torch.equal(before, after))
```

```text
Prediction before saving: -0.7076
Prediction after loading: -0.7076
Identical: True
```

### 6.2 Intermediate example

The second example shows the two errors you will meet most in real projects. A model built with a different hidden size cannot accept the weights. A state dict saved from a DataParallel or DistributedDataParallel wrapper has every key prefixed with module. so strict=False reports four missing and four unexpected keys. Removing the prefix fixes it. The example also picks the device at run time so the same code works on a GPU box and a laptop.

```python
import torch
import torch.nn as nn


class SmallNet(nn.Module):
    def __init__(self, hidden=8):
        super().__init__()
        self.fc1 = nn.Linear(4, hidden)
        self.fc2 = nn.Linear(hidden, 2)

    def forward(self, x):
        return self.fc2(torch.relu(self.fc1(x)))


torch.manual_seed(0)
torch.save(SmallNet(hidden=8).state_dict(), "small.pt")
state = torch.load("small.pt", map_location="cpu", weights_only=True)

try:
    SmallNet(hidden=16).load_state_dict(state)
except RuntimeError as err:
    print("Wrong architecture:", str(err).splitlines()[0])

wrapped = {"module." + k: v for k, v in state.items()}
model = SmallNet(hidden=8)
result = model.load_state_dict(wrapped, strict=False)
print("Missing keys:", len(result.missing_keys))
print("Unexpected keys:", len(result.unexpected_keys))

clean = {k.removeprefix("module."): v for k, v in wrapped.items()}
result = model.load_state_dict(clean)
print("After removing the prefix:", result)

device = "cuda" if torch.cuda.is_available() else "cpu"
model.to(device).eval()
print("Model is on:", next(model.parameters()).device.type)
```

```text
Wrong architecture: Error(s) in loading state_dict for SmallNet:
Missing keys: 4
Unexpected keys: 4
After removing the prefix: <All keys matched successfully>
Model is on: cpu
```

When you load to resume training rather than to predict you need the full checkpoint. Restoring only the weights would reset the optimizer's internal state such as Adam's running averages and the next few steps would behave differently.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(4, 1)
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss = model(torch.ones(2, 4)).sum()
loss.backward()
optimizer.step()

torch.save({
    "epoch": 5,
    "model_state": model.state_dict(),
    "optimizer_state": optimizer.state_dict(),
}, "checkpoint.pt")

checkpoint = torch.load("checkpoint.pt", map_location="cpu", weights_only=True)
new_model = nn.Linear(4, 1)
new_optimizer = torch.optim.Adam(new_model.parameters(), lr=0.01)
new_model.load_state_dict(checkpoint["model_state"])
new_optimizer.load_state_dict(checkpoint["optimizer_state"])
new_model.train()
print("Resuming from epoch", checkpoint["epoch"] + 1)
print("Weights match:", torch.equal(model.weight, new_model.weight))
```

```text
Resuming from epoch 6
Weights match: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A recommendation service built with FastAPI loads its model inside the application startup hook. It reads the file with map_location set to the serving device and weights_only=True. It checks the result of load_state_dict. It runs one warm up prediction and only then reports itself healthy. Every request afterwards uses that same in memory model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete function that loads a saved model safely. It first saves a small model so that the script runs on its own and then checks that the loaded copy gives the same prediction.

```python
import torch
import torch.nn as nn


class SimpleModel(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(4, 1)

    def forward(self, x):
        return self.linear(x)


def load_model(path, device="cpu"):
    model = SimpleModel()
    state_dict = torch.load(path, map_location=device, weights_only=True)
    model.load_state_dict(state_dict)
    model.to(device)
    model.eval()
    return model


if __name__ == "__main__":
    torch.manual_seed(0)
    trained = SimpleModel()
    torch.save(trained.state_dict(), "trained_model.pt")

    model = load_model("trained_model.pt")
    x = torch.ones(1, 4)

    with torch.inference_mode():
        before = trained(x)
        after = model(x)

    print("Prediction before saving:", round(before.item(), 4))
    print("Prediction after loading:", round(after.item(), 4))
    print("Identical:", torch.equal(before, after))
```

```text
Prediction before saving: -0.7076
Prediction after loading: -0.7076
Identical: True
```

### 7.2 Code explanation

- SimpleModel() is built first because load_state_dict needs an existing model with matching layer names and shapes.
- map_location=device lets a file saved on a GPU load on a machine that only has a CPU.
- weights_only=True only accepts tensors and plain containers so a tampered file cannot run code during loading. It is the default since PyTorch 2.6 but writing it makes the intent clear.
- model.to(device) moves the parameters to the serving device after loading.
- model.eval() turns off dropout and makes batch normalization use stored statistics so predictions are deterministic.
- torch.inference_mode() skips gradient tracking during prediction which saves memory and time.

### 7.3 Best coding practices

- Keep the model class and its constructor arguments in version control next to the saved file or store the arguments inside the checkpoint.
- Check what load_state_dict returns or keep strict=True so that a silent mismatch never reaches production.
- Set eval mode right after loading unless you are resuming training.
- Prefer saving and loading the state dict over pickling the whole model object because a whole object breaks when the class moves to another file.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch core: torch.load load_state_dict and the mmap and assign options for large models.
- safetensors: a simple file format from Hugging Face that stores only tensors so it cannot run code. safetensors.torch.load_file returns a state dict you pass to load_state_dict.
- Hugging Face Transformers: from_pretrained builds the model from its config and loads the weights in one call.
- torch.hub: torch.hub.load fetches a published model definition and its weights from a GitHub repository.

### 8.2 Frameworks

Serving frameworks such as NVIDIA Triton Inference Server and BentoML load a model when a server or worker starts. You will look at serving in detail later in this module. TorchServe also follows this pattern but the project is no longer actively maintained so new projects usually pick one of the others or a small FastAPI service.

### 8.3 Tools

Model registries such as the MLflow Model Registry store each saved version with a name and a version number. A deployment script asks for a version such as fraud-model version 7 and loads that exact file which makes rollbacks simple.

### 8.4 When to use each

Use plain torch.load with load_state_dict for your own models. Use safetensors when you share weights with people you do not fully trust. Use from_pretrained for Hugging Face models and a registry when many versions move through testing and production.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Loading restores a trained model in seconds instead of hours of retraining.
- The loaded model gives exactly the same outputs as the saved one when the architecture matches.
- A full checkpoint lets a crashed training run resume from the last saved epoch.

### 9.2 Drawbacks

- A state dict needs the matching model class code. The file alone cannot rebuild the model.
- Very large files need care with memory and startup time.
- Files from untrusted sources can be unsafe if weights_only is turned off.

### 9.3 Trade-offs

Saving only the state dict keeps files small and portable across code changes but you must keep the class code. Saving the whole model object with pickle is more convenient for a quick experiment but it breaks as soon as the class is renamed or moved.

### 9.4 Common mistakes

- Building the model with different constructor arguments such as a different hidden size which causes a size mismatch error.
- Forgetting map_location on a CPU only machine when the file was saved from a GPU.
- Loading a DataParallel state dict without removing the module. prefix.
- Setting strict=False to hide an error and then never checking which keys were missing so some layers stay randomly initialised.
- Forgetting model.eval() so dropout keeps changing predictions on every call.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep the model class code and the saved weights versioned together. They load with weights_only=True and set eval mode for inference. They also compare a few predictions after loading against values recorded at save time before a new version goes live.

### 10.2 Optimization techniques

Pass map_location to load straight onto the target device. For very large models use mmap=True and meta device construction so that memory is not used twice.

### 10.3 Performance recommendations

Load the model once at application startup and reuse it for every request. Loading inside the request handler adds seconds to every call.

---

## 11. Real Company Usage

### 11.1 Hugging Face Transformers

Every from_pretrained call in the Transformers library builds a model from its config file and then loads the weights. The Hub stores those weights mainly as safetensors files because they load fast and cannot execute code.

### 11.2 PyTorch Hub

torch.hub.load downloads a model definition from a GitHub repository and loads its published weights. Many research groups share pretrained vision and audio models this way.

### 11.3 TorchVision

TorchVision pretrained models such as resnet50(weights=ResNet50_Weights.DEFAULT) download a state dict and call load_state_dict into the matching architecture. This is the same two step process taught in this lesson.

### 11.4 NVIDIA Triton Inference Server

Triton's PyTorch backend loads each model from its model repository when the server starts or when a new version appears. It keeps the loaded model in memory for every request.

### 11.5 MLflow

MLflow's pytorch flavour saves a model with mlflow.pytorch.log_model and loads it back with mlflow.pytorch.load_model. Teams use its registry to pick which version a service loads.

### 11.6 Amazon SageMaker

The SageMaker PyTorch inference container calls a model_fn function you write. That function loads your saved weights once when the endpoint starts and the loaded model then serves every request.

### 11.7 Production architecture

A typical production setup stores versioned model files in object storage such as S3. At startup each server downloads the chosen version and loads it onto its device. It runs a warm up prediction and then starts accepting traffic. Rolling back means loading the previous version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a script that saves a model and loads it back and prove that nothing changed.

### 12.2 Step-by-step implementation

1. Train a small model for a few steps and record its prediction on a fixed input.
2. Save a checkpoint with the model state dict the optimizer state dict and the epoch number.
3. In a new script build a fresh model and optimizer and load the checkpoint with map_location and weights_only=True.
4. Confirm with torch.equal that the prediction is identical in eval mode.
5. Train two more steps on the loaded copy and on the original and confirm both give the same weights which proves the optimizer state was restored too.

### 12.3 Production-ready approach

A production ready loader picks the device at run time and passes it as map_location. It uses weights_only=True and keeps strict=True. It logs the model version and runs one warm up prediction before the service reports itself ready.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a key or shape mismatch. The error message lists the missing keys the unexpected keys and any size mismatch for each tensor name. Read the first few names. A module. prefix points to DataParallel. A shape like [16, 4] against [8, 4] points to a wrong constructor argument.

### 13.2 Debugging techniques

Print list(state.keys())[:5] for the file and list(model.state_dict().keys())[:5] for the model and compare them side by side. Compare tensor shapes the same way. If you used strict=False always print the missing_keys and unexpected_keys that load_state_dict returns.

### 13.3 Monitoring

Track how long loading takes at startup. A sudden jump usually means the file grew or storage became slow and it directly delays how fast new servers can join during a traffic spike.

### 13.4 Logging

Log the model name version file checksum and device at startup. When a prediction looks wrong you can then tell exactly which weights produced it.

### 13.5 Security

torch.load uses Python pickle under the hood and a malicious pickle file can run code on your machine. Keep weights_only=True which is the default since PyTorch 2.6 and only turn it off for files you created yourself. For weights from the internet prefer the safetensors format.

### 13.6 Cost optimization

Loading takes seconds while retraining can take hours of paid GPU time. Keeping old checkpoints in cheap storage also lets you roll back without retraining anything.

---

## 14. Summary

### 14.1 Key takeaways

- Loading means building the model from its class and then copying the saved state dict into it.
- map_location controls the device and weights_only=True keeps loading safe.
- load_state_dict needs matching names and shapes and strict=True catches mismatches.
- A full checkpoint with optimizer state is needed to resume training correctly.

### 14.2 Important points to remember

- Build the exact same architecture before loading.
- Call model.eval() for inference and model.train() when resuming training.
- Strip the module. prefix from DataParallel state dicts.
- The next lesson covers TorchScript which captures a model so that it can be saved and run without your Python class code.

### 14.3 Quick revision

Loading a model rebuilds the architecture and copies saved weights into it with torch.load and load_state_dict. Use map_location for devices and weights_only=True for safety and set the right mode afterwards. The next lesson covers TorchScript which captures a model so that it can be saved and run without your Python class code.

