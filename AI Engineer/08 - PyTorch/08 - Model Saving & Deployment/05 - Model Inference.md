# Model Inference

*AI Engineer › PyTorch › Model Saving & Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/model-inference

The previous lesson covered ONNX export. ONNX is an open format that lets a PyTorch model run outside PyTorch. This lesson covers model inference. Inference is the step where new real-world inputs go through a trained model to get predictions. It is the whole reason we train a model in the first place.

![A loaded ready-to-use trained model model inference running new real-world inputs through it directly resulting in real predictions delivered for genuine new data points](../images/model-inference/1785936519860-12220522.png)

*This is exactly what model inference does: taking a trained model and finally putting it to real use producing predictions for genuinely new data.*

---

## 1. Introduction

### 1.1 What is it?

Model inference means running a new input through a trained model to get a prediction. The weights do not change. In PyTorch you do two things before inference. You call model.eval() so layers like dropout and batch normalization switch to their prediction behaviour. You also turn off gradient tracking with torch.no_grad() or torch.inference_mode() because no backward pass will ever run.

### 1.2 Why does it exist?

Model inference exists because a trained model's entire purpose is to eventually make real predictions on new data. Getting inference right efficiently and correctly is what actually delivers on that purpose.

### 1.3 Why should you learn it?

Almost every AI engineering job touches inference. Interviewers often ask why eval() and no_grad() are both needed and what the difference is. This lesson builds on saving and loading models and TorchScript and ONNX from earlier in this module. It focuses on using a ready model correctly and efficiently.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A trained doctor examining a new patient applies everything they learned during years of training to this one specific new case. Model inference is exactly that moment applying a trained model's learning to a genuinely new situation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's deployed model ran inference with gradient tracking still enabled by mistake wasting significant memory and slowing down every single prediction unnecessarily. Correctly wrapping inference in no_grad and evaluation mode immediately fixed the performance issue in production.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Saving and loading models TorchScript and ONNX all covered earlier in this module get a trained model ready to use. Model inference is the actual moment that model gets used useful for delivering the real practical value training was meant to produce.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inference | Running a trained model on new input to produce a prediction without updating weights |
| Latency | How long a single inference request takes to complete |
| Throughput | How many inference requests a system can handle per unit of time |

### 3.2 Fundamental principles

Training covered earlier updates weights and runs on known labeled data. Inference instead keeps weights fixed and runs on genuinely new unlabeled data.

![Training covered earlier updating weights and running on known labeled data compared with inference keeping weights fixed and running on genuinely new unlabeled data](../images/model-inference/1785936521920-210082856.png)

*This comparison shows exactly what makes inference different: no more learning just applying what was already learned to something genuinely new.*

### 3.3 Important components

- Evaluation mode set by model.eval(). Dropout stops dropping values and batch normalization uses its saved running mean and variance instead of the current batch statistics.
- Disabled gradient tracking through torch.no_grad() or torch.inference_mode(). PyTorch then does not store the intermediate values needed for backpropagation. That saves memory and time.
- The prediction itself. For a classifier this is usually the logits turned into probabilities with softmax and then the top class picked with argmax.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a trained model and switch it to evaluation mode.
> - Take a new real-world input needing a prediction.
> - Run a forward pass with gradient tracking disabled entirely.
> - The prediction is returned ready to act on directly.

### 4.2 Internal processing

You load a trained model into evaluation mode take a new input run a forward pass with gradients disabled and the prediction is then returned ready to act on.

![Loading a trained model and switching it to evaluation mode taking a new real-world input needing a prediction running a forward pass with gradient tracking disabled entirely prediction returned ready to act on directly](../images/model-inference/1785936523681-102949044.png)

*This flow is exactly the practical process behind running correct efficient model inference.*

### 4.3 Data flow

Inference needs different handling than training for three reasons. No gradients are needed so storing intermediate activations is pure waste. Layers like dropout and batch normalization behave differently in evaluation mode. Speed matters more because a real user is often waiting for the answer.

Note that model.eval() and torch.no_grad() solve two different problems. eval() changes how some layers compute their output. It does not turn off gradients. no_grad() turns off gradient tracking but does not change dropout or batch normalization. You need both. torch.inference_mode() is a stricter and slightly faster version of no_grad(). Tensors created inside it can never be used later in a backward pass. It is the recommended choice for pure inference code.

![Why inference needs different handling than training including no gradients needed saving meaningful memory and compute certain layers behaving differently in evaluation mode and speed and efficiency mattering more than during training itself](../images/model-inference/1785936525563-500251137.png)

*Recognizing these benefits together is exactly what a developer needs to see why correct inference handling is a distinct essential skill of its own.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A real-world request needing an immediate prediction has a loaded model run inference with no gradient tracking enabled. A fast forward pass produces a prediction for the new input that is then returned to the requesting system or user.

![A real-world request needing an immediate prediction loaded model running inference with no gradient tracking enabled fast forward pass produces a prediction for the new input prediction returned to the requesting system or user](../images/model-inference/1785936527307-453112830.png)

*This end-to-end view is exactly how model inference fits into a real request from a new input to a delivered prediction.*

### 5.2 Component interaction

- The next lesson covers serving models. Serving exposes a model as a live callable service for real users.
- This builds on saving and loading models and TorchScript and ONNX all covered earlier in this module.
- It also connects to profiling which comes later in the Production PyTorch module. Profiling is often used to find out where inference time is going.

### 5.3 Scalability considerations

Inference must handle real request volume efficiently. A common trick is dynamic batching. The server collects requests that arrive within a few milliseconds and runs them through the model as one batch so the GPU or CPU does more useful work per call.

There are also two broad styles of inference. Online inference answers one request at a time while a user waits such as a fraud check during checkout. Batch inference runs over a large dataset on a schedule such as computing tomorrow's recommendations for every user overnight. Online inference cares about latency. Batch inference cares about throughput and cost.

### 5.4 Where it fits in production

Every production model serving system from a simple API endpoint to a massive real-time recommendation engine is fundamentally built around running efficient model inference.

---

## 6. Examples

### 6.1 Beginner example

Running a single new input through a small classifier and turning its output into a predicted class. The code also shows why eval mode matters. With dropout active the same input gives two different outputs. In eval mode the output is stable.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

model = nn.Sequential(
    nn.Linear(4, 16),
    nn.ReLU(),
    nn.Dropout(p=0.5),
    nn.Linear(16, 3),
)
labels = ["low risk", "medium risk", "high risk"]

new_input = torch.tensor([[0.2, 0.7, 0.1, 0.9]])

model.train()
with torch.no_grad():
    a = model(new_input)
    b = model(new_input)
print("Train mode gives the same output twice:", torch.equal(a, b))

model.eval()
with torch.inference_mode():
    a = model(new_input)
    b = model(new_input)
    probs = torch.softmax(a, dim=1)
print("Eval mode gives the same output twice:", torch.equal(a, b))
print("Needs gradients:", probs.requires_grad)
print("Probabilities sum to:", round(probs.sum().item(), 4))
print("Predicted class:", labels[probs.argmax(dim=1).item()])

# Output:
# Train mode gives the same output twice: False
# Eval mode gives the same output twice: True
# Needs gradients: False
# Probabilities sum to: 1.0
# Predicted class: medium risk
```

### 6.2 Intermediate example

Batching many new inputs together for one inference call instead of processing them one at a time. The predictions are the same but one batched call is much faster because the hardware works on many rows at once.

```python
import time
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(64, 256), nn.ReLU(), nn.Linear(256, 10))
model.eval()

requests = [torch.rand(64) for _ in range(1000)]

with torch.inference_mode():
    start = time.perf_counter()
    one_by_one = [model(x.unsqueeze(0)) for x in requests]
    single_time = time.perf_counter() - start

    start = time.perf_counter()
    batch = torch.stack(requests)
    batched = model(batch)
    batch_time = time.perf_counter() - start

same = torch.allclose(torch.cat(one_by_one), batched, atol=1e-5)
print("Batch shape:", tuple(batch.shape))
print("Output shape:", tuple(batched.shape))
print("Same predictions:", same)
print(f"One at a time: {single_time * 1000:.1f} ms")
print(f"One batch: {batch_time * 1000:.1f} ms")

# Output (timings vary by machine):
# Batch shape: (1000, 64)
# Output shape: (1000, 10)
# Same predictions: True
# One at a time: 6.0 ms
# One batch: 1.0 ms
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fraud detection service runs inference on every new transaction in real time using a loaded model with gradient tracking disabled to keep response times fast enough for a smooth checkout experience.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small complete example of running correct model inference. The model is untrained here so the number itself is random. In real use you would load saved weights first as shown in the Loading Models lesson.

```python
import torch
import torch.nn as nn

# A simplified illustration of correct model inference

class SimpleModel(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(4, 1)

    def forward(self, x):
        return self.linear(x)

def run_inference(model, new_input):
    model.eval()
    with torch.no_grad():
        return model(new_input)

if __name__ == "__main__":
    model = SimpleModel()
    new_input = torch.rand(1, 4)

    prediction = run_inference(model, new_input)
    print("New input:", new_input)
    print("Model prediction:", prediction.item())
```

### 7.2 Code explanation

- model.eval() switches layers like dropout and batch normalization to their prediction behaviour.
- torch.no_grad() disables gradient tracking. This saves memory and computation since inference never runs a backward pass.
- prediction.item() turns a one element tensor into a plain Python number that the rest of your program can use.

### 7.3 Best coding practices

- Always call model.eval() and wrap inference in torch.no_grad() or torch.inference_mode(). Treat this as a standard pattern.
- Batch multiple inference requests together when possible. One batched call uses hardware far better than many single calls.
- Move the model and the input to the same device once. Do not move the model to the GPU on every request.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch itself. It provides model.eval() and torch.no_grad() and torch.inference_mode() as the standard tools for correct inference.
- ONNX Runtime and TorchScript covered earlier in this module. Both are built for fast inference outside a training loop.

### 8.2 Frameworks

Model serving frameworks covered in the next lesson wrap inference logic into a callable production-ready service.

### 8.3 Tools

The PyTorch profiler covered later in the Production PyTorch module helps you find which layers make inference slow.

### 8.4 When to use each

Every deployed model runs inference this same way whether serving one request at a time or batching many together for efficiency.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Disabling gradient tracking during inference saves memory because intermediate activations are not stored.
- Evaluation mode makes layers like dropout and batch normalization give stable and correct predictions.

### 9.2 Drawbacks

- Forgetting to disable gradient tracking wastes resources and can slow down every single prediction.
- Processing requests one at a time rather than batching can leave significant hardware capacity unused.

### 9.3 Trade-offs

Batching inference requests trades a small amount of added latency waiting to fill a batch for significantly better overall throughput.

### 9.4 Common mistakes

- Forgetting eval mode. Dropout then randomly zeroes values and batch normalization uses the statistics of the current batch. Predictions become noisy and can be wrong for a batch of size one.
- Forgetting no_grad or inference_mode. Memory use goes up and every prediction gets slower.
- Processing every request on its own when batching would use the hardware far better.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always wraps inference in eval mode and no_grad treating this as a mandatory standard pattern for any deployed model.

### 10.2 Optimization techniques

Batch multiple inference requests together when latency requirements allow using available hardware more efficiently.

### 10.3 Performance recommendations

Monitor inference latency and throughput continuously in production catching a performance regression before it affects users significantly.

---

## 11. Real Company Usage

### 11.1 Netflix

Netflix has written publicly on its tech blog about the machine learning models that personalise the rows and even the artwork each member sees on the home page. Those models run inference for a very large number of members every day.

### 11.2 Uber

Uber has described its internal machine learning platform Michelangelo in public blog posts. It supports both online predictions such as estimated delivery times for Uber Eats and offline batch predictions.

### 11.3 Airbnb

Airbnb offers a Smart Pricing feature that suggests nightly prices to hosts. It is powered by machine learning models that run inference on listing and demand data.

### 11.4 Spotify

Spotify generates Discover Weekly as a personalised playlist for each user every week. This is a well known example of batch inference where predictions are computed ahead of time rather than per request.

### 11.5 Stripe

Stripe Radar uses machine learning to evaluate payments for fraud risk as they happen. This is online inference where latency directly affects the checkout experience.

### 11.6 Amazon

Amazon has used item based recommendations such as customers who bought this also bought for many years. Its cloud service SageMaker also offers real time endpoints and batch transform jobs which map directly to online and batch inference.

### 11.7 Production architecture

A typical production architecture optimizes inference specifically for latency and throughput since this step directly affects the real-time experience of every user.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small inference function and compare processing requests individually versus in a batch.

### 12.2 Step-by-step implementation

1. Load a trained model and set it correctly for inference using eval mode and no_grad.
2. Time how long it takes to process one hundred individual inputs one at a time.
3. Time how long it takes to process the same one hundred inputs as a single batch.
4. Compare the two timings and discuss the practical implications for a real production service.

### 12.3 Production-ready approach

A production-ready approach always uses eval mode and no_grad batches requests when latency requirements allow and continuously monitors inference performance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is running inference without eval mode. Dropout then behaves randomly and batch normalization uses the current batch statistics so the same input can give different predictions.

### 13.2 Debugging techniques

When a deployed model's predictions seem inconsistent for the same input check that eval mode is genuinely being set before every inference call.

### 13.3 Monitoring

Monitor inference latency and throughput continuously setting clear alerts for a meaningful performance regression.

### 13.4 Logging

Log inference request volume and latency supporting capacity planning and performance troubleshooting over time.

### 13.5 Security

Validate and sanitize any input before running inference protecting against malformed or malicious requests reaching the model.

### 13.6 Cost optimization

Batching inference requests and disabling unnecessary gradient tracking both meaningfully reduce compute cost at production scale.

---

## 14. Summary

### 14.1 Key takeaways

- Model inference runs a trained model on new input to produce a prediction without changing the weights.
- model.eval() and no_grad or inference_mode solve different problems and both are needed.
- Online inference optimises latency while batch inference optimises throughput. Batching requests often improves throughput a lot.

### 14.2 Important points to remember

- Always use eval mode together with no_grad or inference_mode during inference.
- Batch requests when latency requirements allow for better throughput.
- The next lesson covers serving models. Serving exposes a model as a live callable service for real users.

### 14.3 Quick revision

Model inference runs a new real-world input through a loaded trained model with gradient tracking disabled delivering the real prediction training was meant to produce. The next lesson covers serving models exposing a model as a live callable service for real users.

