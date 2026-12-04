# Gradient Control (no_grad, detach)

*AI Engineer › PyTorch › Autograd* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/gradient-control-no-grad-detach

The previous lesson covered backpropagation using the computational graph to compute gradients. This final lesson of the Autograd module covers gradient control using no_grad and detach to turn off gradient tracking exactly when it is not needed saving memory and time.

![A tensor currently tracking gradients for training no_grad and detach turning that tracking off when it is not needed resulting in faster lighter computation during inference or freezing](../images/gradient-control-no-grad-detach/1785932330380-262632549.png)

*This is exactly what gradient control does: turning off unnecessary gradient tracking to make computation faster and lighter exactly when tracking is not needed.*

---

## 1. Introduction

### 1.1 What is it?

Gradient control means deciding where autograd should and should not record operations. torch.no_grad() switches recording off for a whole block of code. tensor.detach() cuts one tensor out of the computational graph so gradients stop flowing through it. torch.inference_mode() is a stricter and faster version of no_grad meant only for inference. Setting requires_grad_(False) on a parameter freezes it so it never receives gradients.

### 1.2 Why does it exist?

Gradient control exists because tracking gradients costs extra memory and computation and many steps like running inference on a trained model do not need gradients at all.

### 1.3 Why should you learn it?

This closes the Autograd module. Automatic differentiation computational graphs gradient calculation and backpropagation all explained how gradients get computed. This lesson covers the other half: switching tracking off on purpose. You will use it in every validation loop every inference function and every time you freeze part of a pretrained model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Turning off a car's recording dashcam once you have safely parked rather than leaving it running unnecessarily saves storage space. Turning off gradient tracking once training is done saves memory the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's deployed model was running inference far slower and using more memory than expected until they realized gradient tracking had been left on the entire time. Wrapping inference in a no_grad block immediately cut memory usage and sped up predictions noticeably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Automatic differentiation and backpropagation both covered earlier in this module explain how gradients get computed. Gradient control instead is about deliberately turning that tracking off useful whenever a step like inference does not actually need it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| torch.no_grad() | A context manager that disables gradient tracking for every operation inside it. Results have requires_grad=False and no grad_fn |
| detach() | A method that returns a new tensor sharing the same memory as the original but cut off from the computational graph. It is not a copy |
| detach().clone() | The pattern to get a real independent copy with no graph connection |
| torch.inference_mode() | A context manager like no_grad with extra speed savings. Tensors created inside it can never be used in autograd later |
| requires_grad_(False) | An in place switch on a parameter that freezes it so backward never computes a gradient for it |
| eval mode | model.eval() changes how layers like Dropout and BatchNorm behave. It does not turn off gradient tracking |

### 3.2 Fundamental principles

Autograd records every operation on a tracked tensor and keeps the intermediate results alive so backward can use them later. During training that cost is worth paying. During inference or evaluation nobody calls backward so the recorded graph and the saved tensors are pure waste. no_grad and inference_mode stop the recording for a block of code. detach stops gradients at one tensor while the rest of the graph keeps working. That is useful when a value should be used as a fixed number such as a target in reinforcement learning or a logged loss.

![Always tracking gradients wasting memory and time during inference compared with no_grad and detach turning off tracking exactly when it is not needed](../images/gradient-control-no-grad-detach/1785932332272-293214643.png)

*This comparison shows exactly why gradient control matters: avoiding real unnecessary cost during steps that never needed gradients in the first place.*

### 3.3 Important components

- no_grad a context manager disabling gradient tracking for an entire block of code.
- inference_mode a faster no_grad for pure inference whose output tensors cannot later join a training graph.
- detach returning a tensor that shares memory with the original but is no longer connected to the computational graph.
- requires_grad_(False) freezing a parameter so it stays fixed while other parameters train.
- The distinction between disabling gradients and switching a model to evaluation mode two related but different settings that you usually apply together.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a step that does not need gradient tracking.
> - Wrap it in a no_grad block or call detach on a specific tensor.
> - PyTorch skips building the computational graph for that step.
> - Execution is faster and memory usage is lower for that step.

### 4.2 Internal processing

You identify a step not needing gradients wrap it in no_grad or detach a specific tensor PyTorch skips building the graph and execution then becomes faster with lower memory usage.

![Identifying a step that does not need gradient tracking wrapping it in a no_grad block or calling detach on a specific tensor PyTorch skipping building the computational graph for that step faster execution and lower memory usage for that step](../images/gradient-control-no-grad-detach/1785932333882-814674478.png)

*This flow is exactly the practical process behind controlling gradient tracking deliberately.*

### 4.3 Data flow

Inside a no_grad block values still flow forward exactly as before and give the same numbers. What changes is that no grad_fn nodes are attached and no intermediate tensors are saved for backward. With detach the forward value passes through unchanged but during backward the gradient stops at the detached tensor and never reaches the operations that produced it. Reasons to control gradient tracking instead of leaving it always on include saving significant memory during inference and evaluation and speeding up steps that do not need gradients and letting you freeze specific parts of a model deliberately.

![Why control gradient tracking instead of leaving it always on including saving significant memory during inference and evaluation speeding up steps that do not need gradients and letting you freeze specific parts of a model deliberately](../images/gradient-control-no-grad-detach/1785932335571-302829246.png)

*Recognizing these benefits together is exactly what a developer needs to see why gradient control is a standard essential practice not an optional detail.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trained model ready to make predictions not learn further has inference wrapped in a no_grad block to skip graph building. Predictions compute faster with less memory used letting the model serve predictions efficiently in production.

![A trained model ready to make predictions not learn further inference wrapped in a no_grad block to skip graph building predictions computed faster with less memory used model serves predictions efficiently in production](../images/gradient-control-no-grad-detach/1785932337127-278240305.png)

*This end-to-end view is exactly how gradient control fits into a real production inference pipeline keeping it fast and memory-efficient.*

### 5.2 Component interaction

- The next module covers Neural Network Basics building real layers and models with torch.nn.
- This closes out the Autograd module following automatic differentiation computational graph gradient calculation and backpropagation.
- The validation loop in the Training Pipeline module wraps evaluation in no_grad and model inference in the Model Saving & Deployment module does the same.

### 5.3 Scalability considerations

Gradient control matters even more at scale since disabling unnecessary gradient tracking on a large model can meaningfully reduce memory and compute costs.

### 5.4 Where it fits in production

Every production inference pipeline disables gradient tracking since a deployed model only needs to make predictions never to learn from them in real time.

---

## 6. Examples

### 6.1 Beginner example

Wrapping a prediction step in a no_grad block and confirming that the result has no gradient tracking and no grad_fn. Tracking switches back on as soon as the block ends.

```python
import torch

weight = torch.tensor(2.0, requires_grad=True)
x = torch.tensor(3.0)

tracked = weight * x
print("tracked requires_grad:", tracked.requires_grad)
print("tracked grad_fn:", type(tracked.grad_fn).__name__)

with torch.no_grad():
    print("grad enabled inside:", torch.is_grad_enabled())
    prediction = weight * x

print("prediction:", prediction.item())
print("prediction requires_grad:", prediction.requires_grad)
print("prediction grad_fn:", prediction.grad_fn)
print("grad enabled after:", torch.is_grad_enabled())
```

```text
tracked requires_grad: True
tracked grad_fn: MulBackward0
grad enabled inside: False
prediction: 6.0
prediction requires_grad: False
prediction grad_fn: None
grad enabled after: True
```

### 6.2 Intermediate example

Using detach to stop gradients flowing through one path. Without detach z = w * x * w and the gradient is 2 * x * w = 12. With detach the first factor becomes a fixed number 6 so the gradient is only 6. The second half shows that detach shares memory with the original tensor so editing it in place changes the original while clone gives a safe copy.

```python
import torch

w = torch.tensor(2.0, requires_grad=True)
x = torch.tensor(3.0)

y = w * x
z = y * w
z.backward()
print("full graph grad:", w.grad.item())

w.grad = None
y = w * x
z = y.detach() * w
z.backward()
print("with detach grad:", w.grad.item())

a = torch.ones(3, requires_grad=True)
b = a.detach()
b[0] = 100.0
print("a after editing b:", a.tolist())
print("same memory:", a.data_ptr() == b.data_ptr())
c = a.detach().clone()
c[1] = 7.0
print("a after editing clone:", a.tolist())
```

```text
full graph grad: 12.0
with detach grad: 6.0
a after editing b: [100.0, 1.0, 1.0]
same memory: True
a after editing clone: [100.0, 1.0, 1.0]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A deployed recommendation model wraps every prediction request in torch.inference_mode(). No graph is built and no intermediate activations are kept for backward so each request needs less memory and the same GPU can serve more requests at once.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that uses no_grad detach and inference_mode side by side.

```python
import torch

def predict(weight, x):
    with torch.no_grad():
        return weight * x

if __name__ == "__main__":
    weight = torch.tensor(2.0, requires_grad=True)
    x = torch.tensor(3.0)

    prediction = predict(weight, x)
    print("Prediction:", prediction.item())
    print("Prediction requires_grad:", prediction.requires_grad)

    tracked = weight * x
    detached = tracked.detach()
    print("Tracked requires_grad:", tracked.requires_grad)
    print("Detached requires_grad:", detached.requires_grad)

    with torch.inference_mode():
        fast = weight * x
    print("Inference mode result:", fast.item())
    print("Is inference tensor:", fast.is_inference())
```

```text
Prediction: 6.0
Prediction requires_grad: False
Tracked requires_grad: True
Detached requires_grad: False
Inference mode result: 6.0
Is inference tensor: True
```

### 7.2 Code explanation

- The no_grad context manager makes every operation inside it skip gradient tracking entirely.
- detach creates a new tensor that shares the same memory but is disconnected from the computational graph.
- inference_mode behaves like no_grad and also marks its outputs as inference tensors which PyTorch can process with less bookkeeping.
- Running this file shows that a prediction made inside no_grad has no gradient tracking and a detached tensor also loses it even though the original is tracked.

### 7.3 Best coding practices

- Wrap an entire inference or evaluation loop in a single no_grad or inference_mode block rather than applying it operation by operation.
- Use detach when you need a tensor's value without it affecting gradient computation elsewhere in the graph.
- Use detach().clone() when you plan to modify the result in place.
- Store losses for logging with loss.item() or loss.detach() so the graph of every step is not kept alive.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides no_grad inference_mode detach and requires_grad_ as built in tools for gradient control.
- PyTorch Lightning covered later in this course automatically disables gradients during its built in validation and test loops.

### 8.2 Frameworks

Model serving frameworks covered in the Model Saving & Deployment module always disable gradient tracking during inference for efficiency.

### 8.3 Tools

torch.cuda.max_memory_allocated() and the PyTorch profiler covered in the Production PyTorch module can reveal memory wasted by gradient tracking left on during inference.

### 8.4 When to use each

Use inference_mode for pure prediction code. Use no_grad for evaluation or for code that later mixes its outputs with training tensors such as updating weights by hand. Use detach for a single tensor you want to cut from the graph. Use requires_grad_(False) on parameters you want to freeze.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gradient control saves significant memory during inference and evaluation by skipping graph building.
- Freezing parameters with requires_grad_(False) lets you train only part of a model which is the basis of transfer learning.

Freezing works differently from no_grad. You switch tracking off on the parameter itself and the rest of the graph still trains.

```python
import torch

backbone = torch.tensor([1.0, 2.0], requires_grad=True)
head = torch.tensor([0.5, 0.5], requires_grad=True)
backbone.requires_grad_(False)

x = torch.tensor([3.0, 4.0])
features = backbone * x
output = (features * head).sum()
output.backward()

print("backbone grad:", backbone.grad)
print("head grad:", head.grad.tolist())
```

```text
backbone grad: None
head grad: [3.0, 8.0]
```

### 9.2 Drawbacks

- Forgetting to disable gradient tracking during inference wastes memory and time unnecessarily.
- Detaching a tensor that actually needed gradient tracking can silently break a training run.
- Tensors created under inference_mode cannot be used in a later backward pass which raises an error if you try.

### 9.3 Trade-offs

Gradient control trades a small amount of extra care around when tracking is enabled or disabled for meaningful gains in memory and speed.

### 9.4 Common mistakes

- Forgetting to wrap inference code in no_grad leaving gradient tracking on unnecessarily.
- Detaching a tensor that was actually needed for gradient computation during training silently breaking learning.
- Thinking model.eval() turns off gradients. It only changes Dropout and BatchNorm behaviour so you still need no_grad.
- Editing a detached tensor in place and accidentally changing the original weights because both share memory.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always wraps inference and evaluation code in no_grad treating it as a standard essential step not an optional optimization.

### 10.2 Optimization techniques

Combine no_grad or inference_mode with model.eval() during inference. eval gives correct layer behaviour and no_grad gives the memory and speed savings.

### 10.3 Performance recommendations

Measure peak memory with torch.cuda.max_memory_allocated() with and without gradient control to confirm the real savings on a specific model and batch size.

---

## 11. Real Company Usage

### 11.1 PyTorch

The official PyTorch documentation recommends torch.inference_mode() for code that runs only inference such as data processing and model evaluation. The PyTorch tutorials wrap their test loops in torch.no_grad().

### 11.2 Hugging Face

The Hugging Face Transformers pipeline runs model forward passes under PyTorch's gradient free context so serving a model does not build a graph. Its Trainer also evaluates without tracking gradients.

### 11.3 PyTorch Lightning

Lightning switches gradients off automatically during validation_step and test_step so users do not have to add no_grad themselves.

### 11.4 TorchServe

TorchServe is the open source model server from the PyTorch project. Its default handlers run inference inside a gradient free context.

### 11.5 Reinforcement learning libraries

Deep Q learning implementations compute target values from a target network with no_grad or detach. This stops gradients flowing into the targets which is part of the original DQN method from DeepMind.

### 11.6 Transfer learning

The torchvision fine tuning tutorial freezes a pretrained ResNet by setting requires_grad = False on its parameters and trains only the new final layer.

### 11.7 Production architecture

A typical production setup loads the model once and calls model.eval() and then serves every request inside torch.inference_mode(). Training jobs use no_grad only in their validation loop and use requires_grad_(False) for frozen layers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that runs the same computation with and without gradient control and checks what autograd recorded each time.

### 12.2 Step-by-step implementation

1. Create a tensor with requires_grad enabled to act as a model parameter.
2. Run a computation using that tensor both inside and outside a no_grad block.
3. Print requires_grad and grad_fn for each result.
4. Freeze the parameter with requires_grad_(False) and confirm backward leaves its grad as None.
5. If you have a GPU compare torch.cuda.max_memory_allocated() for a larger computation run with and without no_grad.

### 12.3 Production-ready approach

A production-ready approach always wraps inference in no_grad uses detach deliberately and profiles memory to confirm the expected savings.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is storing the loss tensor itself in a list for logging. Each stored loss keeps its whole graph alive so memory grows every step. Store loss.item() instead.

```python
import torch

w = torch.tensor(1.0, requires_grad=True)
history_bad = []
history_good = []

for step in range(3):
    loss = (w * 2 - 5) ** 2
    history_bad.append(loss)
    history_good.append(loss.item())

print("bad entry grad_fn:", type(history_bad[0].grad_fn).__name__)
print("good entries:", history_good)
```

```text
bad entry grad_fn: PowBackward0
good entries: [9.0, 9.0, 9.0]
```

### 13.2 Debugging techniques

When an inference service uses more memory than expected check whether every prediction path is properly wrapped in a no_grad block.

### 13.3 Monitoring

Monitor memory usage during inference in production watching for unexpected growth that could indicate gradient tracking was left on.

### 13.4 Logging

During debugging print torch.is_grad_enabled() inside your inference function and check that prediction outputs have requires_grad=False.

### 13.5 Security

Detached tensors share memory with model weights. Never hand a detached view of a weight to code that might modify it in place. Pass a clone instead.

### 13.6 Cost optimization

Properly disabling gradient tracking during inference reduces memory and compute cost significantly at production scale.

---

## 14. Summary

### 14.1 Key takeaways

- no_grad disables gradient tracking for an entire block of code saving memory and time.
- inference_mode is the faster choice for pure inference.
- detach returns a tensor sharing the same memory but disconnected from the computational graph.
- requires_grad_(False) freezes parameters and model.eval() does not turn off gradients.

### 14.2 Important points to remember

- Always wrap inference and evaluation code in no_grad or inference_mode.
- Use detach deliberately and use detach().clone() when you need a safe copy.
- The next module covers Neural Network Basics building real layers and models with torch.nn.

### 14.3 Quick revision

Gradient control using no_grad inference_mode detach and requires_grad_ turns off gradient tracking where it is not needed. This saves significant memory and time during inference and lets you freeze parts of a model. The next module covers Neural Network Basics building real layers and models with torch.nn.

