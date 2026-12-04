# Automatic Differentiation

*AI Engineer › PyTorch › Autograd* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/automatic-differentiation

This module moves into Autograd PyTorch's system for automatically computing gradients. This lesson introduces automatic differentiation itself the core idea that lets PyTorch compute every gradient a model needs without any manual calculus.

![A chain of tensor operations producing a prediction automatic differentiation computing every gradient automatically resulting in model weights ready to be adjusted through training](../images/automatic-differentiation/1785932242823-847362159.png)

*This is exactly what automatic differentiation does: taking a chain of operations and computing every gradient needed to improve the model automatically.*

---

## 1. Introduction

### 1.1 What is it?

Automatic differentiation is the technique PyTorch uses to compute the gradient of a loss with respect to every parameter in a model automatically without a developer manually deriving any calculus.

### 1.2 Why does it exist?

Automatic differentiation exists because manually deriving gradients for a deep model with many layers and millions of parameters would be impractically slow and extremely error-prone to do by hand.

### 1.3 Why should you learn it?

Every PyTorch training script you will ever write calls loss.backward() and every optimizer you will meet in the Neural Network Basics module reads the gradients that call produces. This lesson starts the Autograd module and builds on tensors and GPU basics from the PyTorch Fundamentals module. Once you understand what backward actually computes and where the results are stored you can debug a model that refuses to learn instead of guessing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A GPS app calculating the exact adjustment needed at every turn automatically and instantly beats a driver manually recalculating directions from scratch at every intersection. Automatic differentiation gives a model that same automatic instant adjustment calculation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Before automatic differentiation became standard researchers spent enormous effort manually deriving and coding gradient formulas for every new type of layer they wanted to try badly slowing down experimentation. PyTorch's automatic differentiation let researchers define a new layer and get correct gradients instantly with zero manual calculus.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tensors and tensor operations covered in the PyTorch Fundamentals module define the forward computation a model performs. Automatic differentiation is what works backward from that computation to figure out exactly how each weight should change to reduce error.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Gradient | A number showing how much a small change in one value changes the final loss. A gradient of 6 means a tiny nudge of 0.01 changes the loss by about 0.06 |
| requires_grad | A tensor setting telling PyTorch to record operations on it so gradients can be computed for it later |
| Computational graph | The record of operations PyTorch builds during the forward pass. Each result remembers which operation created it |
| grad_fn | The attribute on a result tensor that points to the backward function of the operation that produced it such as PowBackward0 or AddBackward0 |
| Leaf tensor | A tensor you created yourself such as a weight. Gradients are stored on leaf tensors that have requires_grad=True |
| backward | The method that walks the recorded graph from the loss back to the leaves and computes every gradient |
| .grad | The attribute where a leaf tensor's gradient lands after backward. New gradients are added to what is already there |
| Chain rule | The calculus rule that multiplies local derivatives along a path. Autograd applies it at every node of the graph |

### 3.2 Fundamental principles

Take y = x squared. Calculus says the gradient is 2x so at x = 3 the gradient is 6. For one formula this is easy by hand. A real model chains thousands of operations such as matrix multiplications additions and activations and the loss depends on millions of weights. Automatic differentiation solves this by knowing the derivative of every basic operation and combining them with the chain rule. It is not numerical differentiation which nudges each weight and measures the change and would need one extra forward pass per weight. It is also not symbolic differentiation which builds one huge formula. PyTorch uses reverse mode automatic differentiation: one backward pass from a single scalar loss gives the gradient for every weight at a cost of roughly one to a few forward passes.

![Manually deriving gradients by hand being slow and error-prone for deep models compared with automatic differentiation having PyTorch compute every gradient correctly](../images/automatic-differentiation/1785932244772-883902548.png)

*This comparison shows exactly why automatic differentiation matters: replacing genuinely painful manual calculus with a reliable automatic process.*

### 3.3 Important components

- Tracked tensors those with requires_grad enabled whose operations PyTorch records.
- The backward call triggering gradient computation across every tracked operation.
- The resulting gradients stored on each tensor's grad attribute ready for an optimizer to use.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run a forward pass through a chain of operations.
> - PyTorch records each operation on a computational graph.
> - Call backward on the final loss value.
> - PyTorch walks the graph backward applying the chain rule.
> - Every parameter's gradient is computed automatically.

### 4.2 Internal processing

You run a forward pass PyTorch records each operation you call backward on the loss PyTorch walks the graph applying the chain rule and every parameter's gradient is then computed automatically.

![Running a forward pass through a chain of operations PyTorch recording each operation on a computational graph calling backward on the final loss value PyTorch walking the graph backward applying the chain rule every parameter's gradient computed automatically](../images/automatic-differentiation/1785932246322-915198781.png)

*This flow is exactly the practical process behind automatic differentiation in PyTorch.*

### 4.3 Data flow

Data flows in two directions. In the forward pass values flow from the inputs and weights to the loss and PyTorch saves whatever each operation will need later. For example multiplication saves both of its inputs. In the backward pass a gradient of 1.0 starts at the loss and flows back through each grad_fn node. Every node multiplies the incoming gradient by its local derivative and passes the result to its inputs. When the flow reaches a leaf tensor with requires_grad=True the result is added into that tensor's .grad attribute. Seen from the developer's side this flow brings three benefits: no error prone manual calculus for every new architecture and effortless scaling to models with millions of parameters and more time for model design instead of gradient math.

![Why rely on automatic differentiation instead of manual gradients including removing error-prone manual calculus for every new architecture scaling effortlessly to models with millions of parameters and letting developers focus on model design not gradient math](../images/automatic-differentiation/1785932247979-480191880.png)

*Recognizing these benefits together is exactly what a developer needs to see why automatic differentiation is treated as a foundational feature of PyTorch.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model needing to learn from its mistakes has its forward pass recorded on a computational graph. A backward pass walks that graph applying the chain rule automatically producing gradients ready for an optimizer to update every weight.

![A model needing to learn from its mistakes forward pass recorded on a computational graph backward pass walking the graph applying the chain rule automatically gradients ready for an optimizer to update every weight](../images/automatic-differentiation/1785932249611-696287529.png)

*This end-to-end view is exactly how automatic differentiation fits into a real training step from forward pass to ready-to-use gradients.*

### 5.2 Component interaction

- The next lesson covers computational graph the structure autograd builds to track every operation.
- This starts the Autograd module building on tensors and GPU basics covered in the PyTorch Fundamentals module.
- It also connects to optimizers covered in the Neural Network Basics module that use these automatically computed gradients to actually update the model's weights.

### 5.3 Scalability considerations

Automatic differentiation scales to models with millions or billions of parameters since it applies the same systematic process regardless of model size.

### 5.4 Where it fits in production

Every production PyTorch training run relies on automatic differentiation internally whether training a small model or a massive deep architecture.

---

## 6. Examples

### 6.1 Beginner example

Computing the gradient of y = x cubed at x = 3. Calculus says the gradient is 3 times x squared which is 27. The code also prints grad_fn to show the graph node PyTorch recorded.

```python
import torch

x = torch.tensor(3.0, requires_grad=True)
y = x ** 3
print("y:", y.item())
print("grad_fn:", type(y.grad_fn).__name__)

y.backward()
print("dy/dx at x=3:", x.grad.item())
print("Hand calculation 3 * x^2:", 3 * 3.0 ** 2)
```

```text
y: 27.0
grad_fn: PowBackward0
dy/dx at x=3: 27.0
Hand calculation 3 * x^2: 27.0
```

### 6.2 Intermediate example

Computing gradients for a tiny linear model with two weights and a bias after one forward pass and one backward pass. The gradients from autograd are then checked against the formula for mean squared error worked out by hand. The input x has no requires_grad because data is never trained.

```python
import torch

torch.manual_seed(0)

x = torch.tensor([[1.0, 2.0], [3.0, 4.0]])
target = torch.tensor([[1.0], [0.0]])

w = torch.randn(2, 1, requires_grad=True)
b = torch.zeros(1, requires_grad=True)

prediction = x @ w + b
loss = ((prediction - target) ** 2).mean()
loss.backward()

print("loss:", round(loss.item(), 4))
print("w.grad:", [round(v, 4) for v in w.grad.flatten().tolist()])
print("b.grad:", round(b.grad.item(), 4))

error = (prediction - target).detach()
manual_w = (2 * error * x).mean(dim=0)
manual_b = (2 * error).mean()
print("manual w grad:", [round(v, 4) for v in manual_w.tolist()])
print("manual b grad:", round(manual_b.item(), 4))
print("x tracked:", x.requires_grad)
```

```text
loss: 5.9498
w.grad: [10.302, 13.7054]
b.grad: 3.4034
manual w grad: [10.302, 13.7054]
manual b grad: 3.4034
x tracked: False
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A deep learning team trains a large model with hundreds of layers and relies entirely on automatic differentiation to compute the gradient for every single weight. Deriving those gradients by hand would be practically impossible. When the team adds a new custom layer built from standard PyTorch operations they get correct gradients for it without writing any backward code.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that computes the gradient of a simple expression and compares it with the value worked out by hand.

```python
import torch

def compute_gradient(x_value):
    x = torch.tensor(x_value, requires_grad=True)
    y = x ** 2 + 3 * x + 1
    y.backward()
    return x.grad

if __name__ == "__main__":
    gradient = compute_gradient(2.0)
    print("Gradient of x^2 + 3x + 1 at x=2:", gradient.item())
    print("Expected gradient (2x + 3 at x=2):", 2 * 2.0 + 3)
```

```text
Gradient of x^2 + 3x + 1 at x=2: 7.0
Expected gradient (2x + 3 at x=2): 7.0
```

### 7.2 Code explanation

- requires_grad=True tells PyTorch to track every operation performed on this tensor.
- backward triggers automatic differentiation computing the gradient of y with respect to x.
- Running this file prints the automatically computed gradient alongside the manually calculated expected value confirming they match.

### 7.3 Best coding practices

- Set requires_grad only on tensors that genuinely need gradient tracking like model parameters to avoid unnecessary overhead.
- Call backward only once per computational graph unless you pass retain_graph=True for a specific reason.
- Clear old gradients before every new backward pass with optimizer.zero_grad() or by setting .grad to None because PyTorch adds new gradients to old ones.
- Call backward on a scalar such as a mean loss. Calling it on a tensor with many values needs an explicit gradient argument.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides automatic differentiation through its Autograd engine as a core feature.
- TensorFlow has its own automatic differentiation system exposed through tf.GradientTape.
- JAX builds automatic differentiation into function transformations such as jax.grad.

### 8.2 Frameworks

Every training loop covered in the Training Pipeline module relies directly on automatic differentiation to compute the gradients an optimizer needs.

### 8.3 Tools

PyTorch ships its own tools for checking gradients. torch.autograd.gradcheck compares autograd gradients with numerical estimates for small double precision inputs. Tensor.register_hook lets you inspect or log a gradient as it flows backward. torch.autograd.set_detect_anomaly(True) makes backward report the forward operation that produced a NaN gradient.

### 8.4 When to use each

Use automatic differentiation for any model parameter needing to learn from data and disable gradient tracking covered later in this module for values that should never be updated.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automatic differentiation removes the need for error-prone manual calculus with every new model architecture.
- It scales effortlessly to models with millions of parameters applying the same systematic process regardless of size.

### 9.2 Drawbacks

- Tracking gradients uses extra memory to store the computational graph during the forward pass.
- Forgetting to disable gradient tracking during inference wastes memory and compute unnecessarily.

### 9.3 Trade-offs

Automatic differentiation trades some extra memory and computation during training for a dramatic reduction in manual effort and error risk.

### 9.4 Common mistakes

- Forgetting to set requires_grad on a tensor that actually needs gradient tracking silently preventing learning.
- Calling backward twice on the same graph without retain_graph=True which raises a runtime error.
- Forgetting to clear gradients between steps so each new gradient is added to the previous ones.
- Reading .grad on a non leaf tensor such as an intermediate result which gives None unless you call retain_grad() on it first.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice enables gradient tracking only on model parameters disabling it explicitly during inference for efficiency.

### 10.2 Optimization techniques

Disable gradient tracking during inference or evaluation covered in gradient control later in this module to save memory and computation.

### 10.3 Performance recommendations

Inspect gradients directly when debugging a training issue checking whether they are reasonable in magnitude and not zero or extremely large.

---

## 11. Real Company Usage

### 11.1 Meta

PyTorch was created at Meta AI and Meta trains its research and production models with it. Autograd is the engine computing the gradients in every one of those training runs.

### 11.2 OpenAI

OpenAI announced in January 2020 that it was standardising its deep learning work on PyTorch. Its training code therefore relies on PyTorch autograd for gradients.

### 11.3 Tesla

Tesla engineers have described in public talks how their Autopilot vision networks are trained with PyTorch. Each training step depends on autograd to compute gradients for many networks that share one backbone.

### 11.4 Uber

Uber AI Labs built Pyro on top of PyTorch. Pyro is an open source probabilistic programming library and it uses PyTorch autograd to fit its models with gradient based inference.

### 11.5 Google

Google's JAX library and TensorFlow both put automatic differentiation at their core through jax.grad and tf.GradientTape. This shows that every major framework treats autodiff as essential.

### 11.6 Hugging Face

The models in the Hugging Face Transformers library are PyTorch modules. Fine tuning one with the library's Trainer calls backward on the loss and autograd computes the gradients.

### 11.7 Production architecture

A typical production setup never calls autograd directly beyond loss.backward(). The training loop runs the forward pass and computes the loss and calls backward and lets the optimizer read .grad from every parameter. Mixed precision tools and distributed training wrappers such as DistributedDataParallel hook into the same backward pass to scale gradients or average them across GPUs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script computing gradients for a simple mathematical expression and verifying them by hand.

### 12.2 Step-by-step implementation

1. Create a tensor with requires_grad enabled.
2. Define a simple mathematical expression using that tensor.
3. Call backward and print the resulting gradient.
4. Manually calculate the expected gradient using calculus and confirm it matches.

### 12.3 Production-ready approach

A production ready approach enables gradient tracking only where needed and clears gradients every step and disables tracking during inference. When a new custom operation is added the team verifies its gradients with torch.autograd.gradcheck before training on it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to clear gradients between steps. PyTorch adds every new gradient into .grad so the values keep growing and the model takes larger and larger wrong steps. The script below shows this accumulation and how resetting fixes it.

```python
import torch

x = torch.tensor(2.0, requires_grad=True)

for step in range(3):
    y = x ** 2
    y.backward()
    print("step", step, "x.grad:", x.grad.item())

x.grad = None
y = x ** 2
y.backward()
print("after reset x.grad:", x.grad.item())
```

```text
step 0 x.grad: 4.0
step 1 x.grad: 8.0
step 2 x.grad: 12.0
after reset x.grad: 4.0
```

### 13.2 Debugging techniques

When a model fails to learn check whether every parameter that should have gradients actually has requires_grad enabled and a non-zero gradient after backward.

### 13.3 Monitoring

Monitor gradient magnitudes during training watching for gradients that vanish toward zero or explode to very large values.

### 13.4 Logging

Log gradient statistics periodically during training supporting debugging of a model that is not learning as expected.

### 13.5 Security

Gradients can leak information about training data. Research on gradient inversion attacks such as Deep Leakage from Gradients (Zhu and others 2019) showed that shared gradients can be used to rebuild training examples. Treat logged or shared gradients with the same care as the data they came from.

### 13.6 Cost optimization

Disabling gradient tracking during inference where it is not needed saves meaningful memory and compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Automatic differentiation computes gradients for every tracked parameter without any manual calculus.
- It relies on requires_grad to track operations and backward to trigger gradient computation.
- It scales to models of any size applying the same systematic process throughout.

### 14.2 Important points to remember

- Set requires_grad only on tensors that genuinely need gradient tracking.
- Gradients add up in .grad so clear them before each backward pass.
- Disable gradient tracking during inference for better efficiency.
- The next lesson covers the computational graph the structure autograd builds to track every operation.

### 14.3 Quick revision

Automatic differentiation computes every gradient a model needs automatically removing the need for manual calculus entirely. The next lesson covers computational graph the structure autograd builds to track every operation.

