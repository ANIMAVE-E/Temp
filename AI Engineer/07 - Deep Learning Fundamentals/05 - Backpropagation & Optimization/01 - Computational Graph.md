# Computational Graph

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/computational-graph

The previous module covered loss functions which measure how wrong a prediction is. This module covers how that number is used to actually improve the network. It starts with the Computational Graph which is the map that makes gradient calculation possible.

![Input flowing through operation one and operation two to produce an output as nodes in a graph](../images/computational-graph/1785843024422-710199924.png)

*This is exactly what a computational graph is: a network of operations showing exactly how input becomes output.*

---

## 1. Introduction

### 1.1 What is it?

A computational graph represents a calculation as nodes and edges. Each node is one simple operation like multiply or add or ReLU. Each edge carries a value from one operation to the next. Following the edges from inputs to the final loss shows exactly how every weight influenced the result.

Take a single neuron z = ReLU(w × x + b). As a graph it has three operation nodes in a chain: multiply (w and x go in and m comes out) then add (m and b go in and y comes out) then ReLU (y goes in and z comes out). Inputs like x and weights like w and b are leaf nodes because nothing produces them. They are where gradients finally collect.

### 1.2 Why does it exist?

Training needs the gradient of the loss with respect to every weight and a modern model has millions or billions of them. Deriving those formulas by hand for each new architecture is impossible. If the framework records every operation as a graph it can apply the chain rule node by node in reverse and get every gradient automatically.

### 1.3 Why should you learn it?

Every call to loss.backward() in PyTorch walks a computational graph. Knowing how that graph is built explains common errors like gradients that are None or the error about running backward twice. It also explains why training uses much more memory than inference and what tools like torch.no_grad and torch.compile actually do.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A recipe written as a clear sequence of steps each depending on the previous one's result makes it easy to trace exactly how a change in one ingredient affects the final dish. A computational graph gives a neural network this same clear traceable structure.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A framework needs an automatic reliable way to calculate exactly how every single weight in a massive network should change to reduce error. The computational graph is the structure that makes this automatic calculation possible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a recorded graph the framework would have no idea which operations produced the loss or in what order. Automatic differentiation needs exactly that record to send gradients back from the loss to every weight.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Node | A single operation or value within the computational graph |
| Edge | A connection showing how one node's output feeds into another |
| Automatic differentiation | Using the graph structure to automatically calculate gradients |

### 3.2 Fundamental principles

A computational graph breaks down every calculation from simple additions to full activation functions into individual nodes connected by edges showing exactly how values flow between them.

![Input values a multiplication operation an addition operation an activation function and a final output connected in sequence](../images/computational-graph/1785759211292-687908266.png)

*This connected chain of simple operations is exactly what a computational graph represents for any neural network calculation.*

### 3.3 Important components

- Nodes representing individual operations or values.
- Edges showing exactly how one node's result feeds into the next.
- The overall graph structure capturing the entire calculation from input to output.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Break every calculation in the network down into simple individual operations.
> - Represent each operation as a node in the graph.
> - Connect nodes with edges showing how values flow between them.
> - Use this graph structure to compute both the forward pass and later gradients.

### 4.2 Internal processing

In PyTorch every operation on a tensor with requires_grad=True creates a node object and stores it in the result's grad_fn. The node also saves whatever it needs for the backward pass. A multiply saves both inputs because d(w × x)/dw = x. A ReLU saves which inputs were positive. These saved tensors are why training needs much more memory than inference.

> 💡 **Forward and backward on z = ReLU(w × x + b)**
> 
> With x = 2 and w = 3 and b = 1:- Forward: m = w × x = 6 then y = m + b = 7 then z = ReLU(7) = 7.
> - Backward starts with dz/dz = 1.
> - ReLU node: y is positive so dz/dy = 1.
> - Add node passes the gradient unchanged: dz/dm = 1 and dz/db = 1.
> - Multiply node swaps inputs: dz/dw = dz/dm × x = 2 and dz/dx = dz/dm × w = 3.
> 
> Each node only needs its own local derivative. The graph decides the order.

### 4.3 Data flow

In the forward pass values flow from leaves to the loss and each node saves what it needs. In the backward pass one gradient value starts at the loss and flows the other way. At each node it is multiplied by that node's local derivative. When a value feeds two nodes the gradients coming back from both are added together.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The forward pass follows the graph's arrows from left to right calculating the final output. The backward pass follows those same arrows from right to left calculating gradients. The same graph structure supports both directions.

![The forward pass following arrows left to right the backward pass following arrows right to left and the same graph supporting both directions](../images/computational-graph/1785759212978-187177355.png)

*This dual-direction usability is exactly what makes computational graphs so central to how neural networks are both evaluated and trained.*

### 5.2 Component interaction

- The forward pass of the graph is the Forward Propagation you learned in the Neural Network Fundamentals module.
- The backward pass applies the chain rule from the Calculus module at every node and the next lessons turn this into Gradient Calculation and Backpropagation.
- The gradients it produces feed optimizers such as batch and mini-batch gradient descent and Momentum later in this module.

### 5.3 Scalability considerations

Graph size grows with model depth and batch size and sequence length. Memory for saved activations is often larger than the weights themselves. Techniques that trade compute for memory such as gradient checkpointing (torch.utils.checkpoint) drop some saved values and recompute them during backward. Compilers such as torch.compile and XLA capture the graph and fuse operations to cut memory traffic.

### 5.4 Where it fits in production

During training a graph is built and freed on every step. During inference you switch recording off with torch.no_grad() or torch.inference_mode() so no graph is kept. For deployment a graph can be exported once with torch.export or to ONNX and then run by an optimised runtime.

---

## 6. Examples

### 6.1 Beginner example

Do the forward and backward pass by hand in plain Python following the graph node by node.

```python
x, w, b = 2.0, 3.0, 1.0

m = w * x
y = m + b
z = max(0.0, y)
print("forward: m =", m, "y =", y, "z =", z)

dz_dz = 1.0
dz_dy = dz_dz * (1.0 if y > 0 else 0.0)
dz_dm = dz_dy * 1.0
dz_db = dz_dy * 1.0
dz_dw = dz_dm * x
dz_dx = dz_dm * w
print("backward: dz/dw =", dz_dw, "dz/dx =", dz_dx, "dz/db =", dz_db)
```

Output:

```text
forward: m = 6.0 y = 7.0 z = 7.0
backward: dz/dw = 2.0 dz/dx = 3.0 dz/db = 1.0
```

### 6.2 Intermediate example

Walk the graph PyTorch builds for a tiny two layer network by following next_functions from the loss.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(3, 4), nn.ReLU(), nn.Linear(4, 1))
loss = model(torch.randn(5, 3)).pow(2).mean()

def walk(fn, depth=0):
    if fn is None:
        return
    print("  " * depth + fn.name())
    for child, _ in fn.next_functions:
        walk(child, depth + 1)

walk(loss.grad_fn)
```

Output:

```text
MeanBackward0
  PowBackward0
    AddmmBackward0
      torch::autograd::AccumulateGrad
      ReluBackward0
        AddmmBackward0
          torch::autograd::AccumulateGrad
          TBackward0
            torch::autograd::AccumulateGrad
      TBackward0
        torch::autograd::AccumulateGrad
```

AddmmBackward0 is a Linear layer (bias plus input times weight transposed) and TBackward0 is that transpose. AccumulateGrad nodes are the leaves where each weight and bias collects its gradient. The input batch does not appear because it does not require a gradient.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Three graph behaviours cause most real bugs. PyTorch frees the graph after backward so a second backward fails. torch.no_grad stops recording which is what you want at inference. detach cuts a tensor out of the graph so no gradient flows through it.

```python
import torch

w = torch.tensor(3.0, requires_grad=True)
loss = (w * 2.0) ** 2
loss.backward()
print("first backward ok, w.grad =", w.grad.item())

try:
    loss.backward()
except RuntimeError as e:
    print("second backward fails:", str(e).split(".")[0])

with torch.no_grad():
    pred = w * 2.0
print("inside no_grad requires_grad:", pred.requires_grad)

frozen = (w * 2.0).detach()
print("after detach grad_fn:", frozen.grad_fn)
```

Output:

```text
first backward ok, w.grad = 24.0
second backward fails: Trying to backward through the graph a second time (or directly access saved tensors after they have already been freed)
inside no_grad requires_grad: False
after detach grad_fn: None
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that builds the single neuron graph in PyTorch then inspects it and runs the backward pass. The gradients match the hand calculation above.

```python
import torch

x = torch.tensor(2.0, requires_grad=True)
w = torch.tensor(3.0, requires_grad=True)
b = torch.tensor(1.0, requires_grad=True)

y = w * x + b
z = torch.relu(y)

print("Computation result:", z.item())
print("Graph node for z:", z.grad_fn.name())
print("Graph node for y:", y.grad_fn.name())
print("Leaf w has grad_fn:", w.grad_fn)
print("Inputs to z's node:", [f[0].name() for f in z.grad_fn.next_functions])

z.backward()
print("dz/dw:", w.grad.item(), "dz/dx:", x.grad.item(), "dz/db:", b.grad.item())
```

Output:

```text
Computation result: 7.0
Graph node for z: ReluBackward0
Graph node for y: AddBackward0
Leaf w has grad_fn: None
Inputs to z's node: ['AddBackward0']
dz/dw: 2.0 dz/dx: 3.0 dz/db: 1.0
```

### 7.2 Code explanation

- requires_grad=True tells PyTorch to record operations on these tensors. Parameters of nn layers have it set automatically.
- grad_fn is the backward node that produced a tensor. Leaves like w have grad_fn None.
- next_functions links each node to the nodes that produced its inputs so you can walk the graph.
- z.backward() runs the graph in reverse and stores dz/dw and dz/dx and dz/db in each leaf's .grad.

### 7.3 Best coding practices

- Let the framework build the graph and use torch.no_grad() or torch.inference_mode() for evaluation so no graph is stored.
- Avoid in-place edits (like x += 1) on tensors that a backward node has saved because autograd will raise an error.
- Inspect grad_fn and .grad when debugging unexpected gradient behaviour.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch builds a dynamic graph as code runs and torch.compile can capture it into an optimised static graph.
- TensorFlow 2 runs eagerly by default and tf.function traces Python code into a static graph.
- JAX traces pure functions into a graph (jaxpr) and compiles it with XLA under jax.jit and jax.grad.

### 8.2 Frameworks

ONNX is a framework neutral file format for computational graphs. It lets you train in PyTorch and serve with ONNX Runtime or TensorRT.

### 8.3 Tools

torchviz draws the autograd graph of a tensor. TensorBoard shows TensorFlow graphs and Netron opens ONNX files so you can see every node and shape.

### 8.4 When to use each

You almost never build a graph by hand. Use eager PyTorch while developing. Add torch.compile when you need speed. Export to ONNX or torch.export when another runtime must serve the model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables fully automatic gradient calculation for arbitrarily complex networks.
- Provides a clear traceable structure for understanding exactly how a network computes its output.

### 9.2 Drawbacks

- Saved activations for very large graphs can use more memory than the model weights.
- Dynamic graphs are rebuilt every step which adds Python overhead for small operations.

### 9.3 Trade-offs

Computational graphs enable fully automatic reliable gradient calculation. But they trade away some memory efficiency since intermediate values must often be retained for the backward pass.

### 9.4 Common mistakes

- Creating a tensor without requires_grad=True and then expecting a gradient on it.
- Calling backward twice on the same graph without retain_graph=True.
- Forgetting to zero gradients between steps because .grad accumulates across backward calls.
- Running evaluation without torch.no_grad() and running out of memory.

---

## 10. Best Practices

### 10.1 Industry standards

Rely on automatic graph construction and keep model code inside nn.Module so all parameters are leaves tracked by autograd.

### 10.2 Optimization techniques

Use mixed precision and gradient checkpointing for deep models and torch.compile to fuse operations. Keep the forward pass free of Python side effects so compilation works.

### 10.3 Performance recommendations

When a gradient looks wrong walk grad_fn and next_functions as in section 6.2 or use torch.autograd.gradcheck to compare autograd against numerical gradients on small inputs.

---

## 11. Real Company Usage

### 11.1 Google TensorFlow and JAX

TensorFlow 1 required you to build a static graph first and then run it in a session. TensorFlow 2 made eager execution the default with tf.function for graphs. Google's JAX traces functions into graphs and compiles them with XLA.

### 11.2 OpenAI

OpenAI announced in January 2020 that it was standardising its deep learning work on PyTorch so its models are trained through PyTorch's autograd graphs.

### 11.3 Meta PyTorch

PyTorch which started at Meta popularised the define by run dynamic graph. PyTorch 2.0 (2023) added torch.compile to capture those graphs for speed.

### 11.4 Theano

Theano from the University of Montreal was one of the first popular deep learning libraries built on symbolic computational graphs with automatic differentiation. Its development ended in 2017.

### 11.5 Microsoft and Meta ONNX

Microsoft and Facebook launched ONNX in 2017 as a shared graph format. Microsoft's ONNX Runtime executes these graphs in production.

### 11.6 Chainer

Chainer from Preferred Networks in Japan introduced the define by run approach that PyTorch later adopted.

### 11.7 Production architecture

Production training builds a graph per step in eager mode or a compiled graph. Production serving usually runs an exported and optimised graph with recording switched off.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Manually draw the computational graph for a small neural network calculation and verify it against what PyTorch automatically constructs.

### 12.2 Step-by-step implementation

1. Write down a simple calculation like a weighted sum followed by an activation function.
2. Manually draw the corresponding computational graph with nodes and edges.
3. Implement the same calculation in PyTorch with requires_grad enabled.
4. Inspect PyTorch's grad_fn values and confirm they match your manual graph.

### 12.3 Production-ready approach

Extend the project by exporting your small network with torch.onnx.export and opening the file in Netron. Compare the inference graph with the autograd graph you printed and notice that the backward nodes are gone.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is creating a tensor with torch.tensor(...) inside the forward pass or converting to NumPy with .item() or .numpy(). Both break the graph so no gradient reaches the earlier weights.

### 13.2 Debugging techniques

If a parameter's .grad is None after backward check that it has requires_grad=True and that the loss's grad_fn chain actually reaches it. A detach() or a NumPy round trip in the middle cuts the chain.

### 13.3 Monitoring

Monitor peak GPU memory with torch.cuda.max_memory_allocated(). A steady rise across steps often means you are keeping graphs alive by mistake for example by storing loss tensors instead of loss.item() in a list.

### 13.4 Logging

Log scalar values with .item() so the logged number does not hold a reference to the whole graph.

### 13.5 Security

Exported graph files such as ONNX hold only operations and weights. PyTorch checkpoint files use pickle so load untrusted ones with torch.load(path, weights_only=True) (the default since PyTorch 2.6).

### 13.6 Cost optimization

Saved activations dominate training memory. Gradient checkpointing and mixed precision and torch.no_grad() at inference all reduce the graph's memory cost.

---

## 14. Summary

### 14.1 Key takeaways

- A computational graph represents every operation in a network as connected nodes.
- It supports both the forward pass and the backward pass for gradient calculation.
- It enables fully automatic differentiation in modern deep learning frameworks.

### 14.2 Important points to remember

- Frameworks build and free this graph automatically every training step.
- Leaves hold gradients in .grad and every other tensor has a grad_fn.
- The chain rule applied over this graph is what the next lessons Gradient Calculation and Backpropagation build on.

### 14.3 Quick revision

A computational graph records every operation in a network as connected nodes so gradients can be calculated automatically by walking it backwards. Next the module uses the chain rule over this graph for Gradient Calculation and then full Backpropagation.

