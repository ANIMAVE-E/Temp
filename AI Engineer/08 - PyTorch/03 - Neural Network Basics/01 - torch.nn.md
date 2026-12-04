# torch.nn

*AI Engineer › PyTorch › Neural Network Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/torchnn

This module moves into building actual neural networks. This lesson introduces torch.nn PyTorch's module that packages raw tensor operations into ready-made reusable building blocks for constructing models.

![Raw tensor operations written by hand torch.nn packaging them into ready-made reusable building blocks resulting in neural networks built from clean composable modules](../images/torchnn/1785933627801-628150695.png)

*This is exactly what torch.nn does: turning raw tensor math into clean ready-made building blocks you can assemble into a real model.*

---

## 1. Introduction

### 1.1 What is it?

torch.nn is PyTorch's module providing ready-made neural network building blocks like layers activation functions and loss functions along with the nn.Module base class for building custom models.

### 1.2 Why does it exist?

torch.nn exists because writing every layer's weight management and math by hand using raw tensor operations would be slow and repetitive. It packages that common logic into reusable well-tested building blocks.

### 1.3 Why should you learn it?

This starts the Neural Network Basics module. In the Autograd module you created weight tensors by hand and set requires_grad yourself. That works for one layer but a real model has dozens of layers and thousands of weight tensors. Every later lesson in this course from layers and loss functions to CNNs and transformers is written with torch.nn so this is the vocabulary you will use for the rest of PyTorch.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Building furniture from pre-made standardized parts is far faster and more reliable than cutting and shaping every piece of wood from scratch. torch.nn gives model building that same set of reliable pre-made parts.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team writes a two layer model with raw tensors. They create four weight tensors by hand and must remember to pass all four to the optimizer and move all four to the GPU and save all four in a checkpoint. One day someone adds a third layer but forgets to add its weights to the optimizer list. Training runs without any error but the new layer never learns. With torch.nn that layer would be registered automatically and model.parameters() would include it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tensors and automatic differentiation covered in earlier modules provide the raw mathematical foundation. torch.nn is what turns that foundation into practical reusable model building blocks useful for constructing any real neural network.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| nn.Module | The base class every PyTorch model and layer is built from. It keeps track of sub modules and parameters for you |
| nn.Parameter | A tensor wrapper with requires_grad=True. Assigning one to a module attribute registers it as a learnable weight |
| Parameters | All learnable weights and biases of a module. model.parameters() returns them so an optimizer can update them |
| Forward method | The function defining how input data flows through the module's layers. You run it by calling model(x) |
| nn.Sequential | A ready made container that runs a list of layers one after another without writing a forward method |
| nn.ModuleList | A list container that registers the layers inside it. A plain Python list does not |
| state_dict | A dictionary mapping parameter names to tensors. It is what you save and load for checkpoints |

### 3.2 Fundamental principles

A linear layer computes x @ W.T + b. Without torch.nn you create W and b yourself and set requires_grad and remember to pass them to the optimizer and move them to the GPU and save them. nn.Linear(3, 1) does the same maths but creates W with shape (1, 3) and b with shape (1,) as nn.Parameter objects with a sensible random initialisation. Because they are attributes of a Module they are found automatically by model.parameters() and model.to(device) and model.state_dict(). The maths is identical and only the bookkeeping changes.

![Writing every layer's math from scratch being slow and repetitive compared with torch.nn providing ready-made layers with weights managed automatically](../images/torchnn/1785933630528-372693272.png)

*This comparison shows exactly why torch.nn matters: the same underlying math wrapped in reliable ready-to-use building blocks.*

### 3.3 Important components

- nn.Module the base class every custom model or layer subclasses.
- Parameters the learnable weights torch.nn tracks and registers automatically.
- The forward method defining exactly how input data flows through a model's layers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Subclass nn.Module to define a new model.
> - Declare layers like Linear as attributes in init.
> - Define a forward method describing data flow.
> - The model is ready to process input and track its own parameters.

### 4.2 Internal processing

Inside nn.Module every attribute assignment goes through __setattr__. When the value is an nn.Parameter it is stored in the module's _parameters dictionary and when it is another Module it is stored in _modules. That is why model.parameters() can walk the whole tree of sub modules and find every weight without you listing them. Plain tensors and plain Python lists are not registered this way so they stay invisible to the optimizer and to state_dict.

![Subclassing nn.Module to define a new model declaring layers like Linear as attributes in init defining a forward method describing data flow model ready to process input and track its own parameters](../images/torchnn/1785933632990-924464235.png)

*This flow is exactly the practical process behind defining a custom model with torch.nn.*

### 4.3 Data flow

When you call model(x) PyTorch runs Module.__call__ which runs any registered hooks and then your forward method. Inside forward the input flows through each layer in the order you wrote. Each nn.Linear multiplies by its weight and adds its bias. Each activation reshapes values without any weights. Because the weights are nn.Parameter objects every operation is recorded by autograd so loss.backward() fills .grad on all of them. Reasons to use torch.nn instead of raw tensor operations include managing weights and biases automatically for every layer and providing ready made well tested layer implementations and composing cleanly into larger reusable models.

![Why use torch.nn instead of raw tensor operations including managing weights and biases automatically for every layer providing ready-made well-tested layer implementations and composing cleanly into larger reusable models](../images/torchnn/1785933634985-19905533.png)

*Recognizing these benefits together is exactly what a developer needs to see why torch.nn is the standard way to build any real PyTorch model.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A developer needing to build a custom neural network defines a model as an nn.Module subclass with declared layers. A forward method chains those layers together to process input producing a reusable trainable model ready for the training pipeline.

![A developer needing to build a custom neural network model defined as an nn.Module subclass with declared layers forward method chains layers together to process input reusable trainable model ready for the training pipeline](../images/torchnn/1785933636806-338381618.png)

*This end-to-end view is exactly how torch.nn fits into building a real trainable model from scratch.*

### 5.2 Component interaction

- The next lesson covers activation functions such as ReLU and Sigmoid which sit between the linear layers you build with torch.nn.
- This starts the Neural Network Basics module building on tensors and automatic differentiation covered in earlier modules.
- It also connects to optimizers covered later in this module that update the parameters that torch.nn automatically tracks.

### 5.3 Scalability considerations

torch.nn scales from a tiny two-layer model up to architectures with hundreds of layers since every model follows the same consistent nn.Module pattern.

### 5.4 Where it fits in production

Every production PyTorch model is built using torch.nn from a simple linear model to a complex transformer architecture covered later in this category.

---

## 6. Examples

### 6.1 Beginner example

The same linear computation written by hand and with nn.Linear. Both give the same output once the layer holds the same weights. The difference is that nn.Linear stores its weight as a registered nn.Parameter.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
x = torch.tensor([[1.0, 2.0, 3.0]])

w = torch.randn(1, 3, requires_grad=True)
b = torch.zeros(1, requires_grad=True)
manual_output = x @ w.T + b

layer = nn.Linear(3, 1)
with torch.no_grad():
    layer.weight.copy_(w)
    layer.bias.zero_()
layer_output = layer(x)

print("manual output:", round(manual_output.item(), 4))
print("nn.Linear output:", round(layer_output.item(), 4))
print("weight shape:", tuple(layer.weight.shape))
print("weight is a Parameter:", isinstance(layer.weight, nn.Parameter))
print("weight requires_grad:", layer.weight.requires_grad)
```

```text
manual output: -5.5822
nn.Linear output: -5.5822
weight shape: (1, 3)
weight is a Parameter: True
weight requires_grad: True
```

### 6.2 Intermediate example

A small model with two linear layers and a ReLU activation between them. Printing the model shows its layers and named_parameters shows every learnable tensor with its shape. The same network written with nn.Sequential gives the same output shape. The parameter count is 4 * 8 + 8 + 8 * 2 + 2 = 58.

```python
import torch
import torch.nn as nn

class TwoLayerNet(nn.Module):
    def __init__(self, in_features, hidden, out_features):
        super().__init__()
        self.hidden = nn.Linear(in_features, hidden)
        self.act = nn.ReLU()
        self.output = nn.Linear(hidden, out_features)

    def forward(self, x):
        return self.output(self.act(self.hidden(x)))

model = TwoLayerNet(4, 8, 2)
print(model)
for name, p in model.named_parameters():
    print(name, tuple(p.shape))

same_model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 2))
batch = torch.randn(5, 4)
print("output shape:", tuple(model(batch).shape))
print("sequential output shape:", tuple(same_model(batch).shape))
print("total parameters:", sum(p.numel() for p in model.parameters()))
```

```text
TwoLayerNet(
  (hidden): Linear(in_features=4, out_features=8, bias=True)
  (act): ReLU()
  (output): Linear(in_features=8, out_features=2, bias=True)
)
hidden.weight (8, 4)
hidden.bias (8,)
output.weight (2, 8)
output.bias (2,)
output shape: (5, 2)
sequential output shape: (5, 2)
total parameters: 58
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds a custom recommendation model by subclassing nn.Module and composing nn.Embedding layers for users and items with a few nn.Linear layers on top. One call to model.parameters() hands every learnable tensor to the optimizer and one call to model.state_dict() saves them all for deployment.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that defines a model with torch.nn and inspects it.

```python
import torch
import torch.nn as nn

class SimpleModel(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(3, 1)

    def forward(self, x):
        return self.linear(x)

if __name__ == "__main__":
    torch.manual_seed(42)
    model = SimpleModel()
    x = torch.tensor([[1.0, 2.0, 3.0]])

    output = model(x)
    print("Model output:", round(output.item(), 4))
    print("Output shape:", tuple(output.shape))
    print("Number of parameters:", sum(p.numel() for p in model.parameters()))
    print("State dict keys:", list(model.state_dict().keys()))
```

```text
Model output: 1.5244
Output shape: (1, 1)
Number of parameters: 4
State dict keys: ['linear.weight', 'linear.bias']
```

### 7.2 Code explanation

- SimpleModel subclasses nn.Module following PyTorch's standard model building pattern.
- nn.Linear(3, 1) automatically creates and registers a weight of shape (1, 3) and a bias of shape (1,).
- torch.manual_seed(42) fixes the random initial weights so the printed output is repeatable.
- model(x) calls forward for you. Call the model rather than model.forward(x) so hooks still run.
- state_dict lists the registered parameters by name which is exactly what gets saved in a checkpoint.

### 7.3 Best coding practices

- Always call super().__init__() first inside a custom nn.Module's constructor.
- Declare all layers as attributes in __init__ keeping the forward method focused purely on data flow logic.
- Use nn.ModuleList or nn.ModuleDict for a variable number of layers never a plain Python list or dict.
- Call model(x) instead of model.forward(x).

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides torch.nn as its core module for building neural networks and torch.nn.functional for stateless versions of operations like relu.
- PyTorch Lightning covered later in this course builds on top of nn.Module to reduce training boilerplate further.
- Hugging Face Transformers models are nn.Module subclasses so everything in this lesson applies to them.

### 8.2 Frameworks

Every specialized architecture like CNNs and transformers covered in the Model Building module is constructed using torch.nn as its foundation.

### 8.3 Tools

Printing a model with print(model) shows its layer tree. Libraries such as torchinfo print a table of layers with output shapes and parameter counts for a given input size.

### 8.4 When to use each

Use torch.nn's built-in layers whenever a standard operation like a linear transformation is needed and raw tensor operations only for a genuinely custom non-standard computation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- torch.nn manages weights and biases automatically for every layer removing manual bookkeeping.
- It provides ready-made well-tested layer implementations reducing bugs and development time.

### 9.2 Drawbacks

- Learning the nn.Module pattern and conventions takes some initial time for a newcomer.
- A very unusual non-standard computation may still require dropping down to raw tensor operations.

### 9.3 Trade-offs

torch.nn trades a small amount of upfront structure and convention for major gains in reliability reusability and development speed.

### 9.4 Common mistakes

- Forgetting to call super().__init__() which raises AttributeError: cannot assign module before Module.__init__() call.
- Defining layers inside the forward method instead of __init__ which creates fresh random layers on every call that never get trained.
- Storing layers in a plain Python list so their parameters are invisible to model.parameters() and the optimizer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice builds every model using the standard nn.Module pattern keeping layer definitions in init and data flow logic in forward.

### 10.2 Optimization techniques

Reuse existing torch.nn layers wherever possible instead of reimplementing standard operations manually.

### 10.3 Performance recommendations

Check a model's total parameter count early during development confirming its size matches what was intended.

---

## 11. Real Company Usage

### 11.1 Meta

PyTorch and torch.nn were created at Meta AI. Meta's open Llama model code defines its transformer blocks attention and feed forward layers as nn.Module subclasses.

### 11.2 Hugging Face

Every PyTorch model in the Transformers library such as BertModel subclasses nn.Module through PreTrainedModel. You can print them and call .parameters() on them like any model in this lesson.

### 11.3 OpenAI

OpenAI standardised on PyTorch in 2020. Its open source Whisper speech model code defines the encoder and decoder as nn.Module classes built from nn.Linear nn.Conv1d and nn.LayerNorm.

### 11.4 Stability AI

The open source Stable Diffusion code and the Hugging Face diffusers library build their UNet and VAE components as nn.Module subclasses.

### 11.5 torchvision

The ResNet and Vision Transformer models in torchvision are nn.Module classes. Fine tuning one usually means replacing its final nn.Linear layer with a new one for your own classes.

### 11.6 Ultralytics

The open source YOLO object detection models from Ultralytics are PyTorch nn.Module networks assembled from convolution and detection head modules.

### 11.7 Production architecture

A typical production architecture defines every model as an nn.Module subclass keeping architecture parameter management and forward logic consistent across an entire team's codebase.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small custom model using torch.nn with two linear layers.

### 12.2 Step-by-step implementation

1. Define a class subclassing nn.Module with two linear layers declared in init.
2. Write a forward method passing input through both layers in sequence.
3. Create an instance of the model and pass a sample tensor through it.
4. Print the total number of learnable parameters in the model.

### 12.3 Production-ready approach

A production-ready approach follows the standard nn.Module pattern consistently reuses built-in layers and checks parameter counts during development.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two common bugs give a model whose parameters are never trained. The first is forgetting super().__init__() which fails loudly as soon as you assign a layer. The second is keeping layers in a plain Python list which fails silently because the model simply reports zero parameters.

```python
import torch.nn as nn

class Broken(nn.Module):
    def __init__(self):
        self.linear = nn.Linear(3, 1)

try:
    Broken()
except AttributeError as e:
    print("AttributeError:", e)
```

```text
AttributeError: cannot assign module before Module.__init__() call
```

```python
import torch.nn as nn

class PlainList(nn.Module):
    def __init__(self):
        super().__init__()
        self.layers = [nn.Linear(4, 4) for _ in range(3)]

class Registered(nn.Module):
    def __init__(self):
        super().__init__()
        self.layers = nn.ModuleList([nn.Linear(4, 4) for _ in range(3)])

print("plain list parameters:", sum(p.numel() for p in PlainList().parameters()))
print("ModuleList parameters:", sum(p.numel() for p in Registered().parameters()))
```

```text
plain list parameters: 0
ModuleList parameters: 60
```

### 13.2 Debugging techniques

When a model's parameter count looks wrong print(model) and list named_parameters(). A layer missing from both was created inside forward or stored in a plain container.

### 13.3 Monitoring

Monitor a model's total parameter count during development watching for unexpected growth as new layers are added.

### 13.4 Logging

Log a model's architecture summary including layer types and parameter counts at the start of a training run for reproducibility.

### 13.5 Security

Load model weights only from sources you trust. torch.load uses pickle and recent PyTorch versions default to weights_only=True which refuses arbitrary Python objects. Keep that default when loading a state_dict.

### 13.6 Cost optimization

Reusing well-tested torch.nn layers instead of custom implementations reduces both development time and the risk of costly bugs.

---

## 14. Summary

### 14.1 Key takeaways

- torch.nn packages raw tensor operations into ready-made reusable model building blocks.
- Every custom model subclasses nn.Module declaring layers in init and data flow in forward.
- It automatically tracks and manages a model's learnable parameters.

### 14.2 Important points to remember

- Always call super().__init__() in a custom model's constructor.
- Declare layers in init keeping forward focused on data flow.
- The next lesson covers activation functions which add the non linearity between torch.nn layers.

### 14.3 Quick revision

torch.nn packages raw tensor operations into ready-made reusable building blocks letting you build a model by subclassing nn.Module and defining a forward method. The next lesson covers activation functions which add the non linearity between these layers.

