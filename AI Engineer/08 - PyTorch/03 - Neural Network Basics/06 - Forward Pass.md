# Forward Pass

*AI Engineer › PyTorch › Neural Network Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/forward-pass

The previous lesson covered optimizers which update weights after loss.backward(). This lesson covers the forward pass the process of flowing input data through every layer of a model in order to produce a final prediction.

![Raw input data entering a model forward pass flowing it through every layer in order resulting in final prediction produced at the output](../images/forward-pass/1785933913957-862667156.png)

*This is exactly what a forward pass does: taking raw input and flowing it through every layer in order until a final prediction comes out.*

---

## 1. Introduction

### 1.1 What is it?

The forward pass is the process of flowing input data through a model's layers in order from the first layer to the last producing the model's final prediction as output. In PyTorch it is whatever your forward method does and you run it by calling model(x).

### 1.2 Why does it exist?

A model is just a set of weights until you push data through it. The forward pass is where those weights are actually used. During training it also records every operation in the autograd graph so that loss.backward() can later work out how each weight affected the loss.

### 1.3 Why should you learn it?

The last four lessons gave you the pieces. torch.nn gives layers. Activations add non-linearity. Loss functions score predictions and optimizers update weights. The forward pass is the step that produces the prediction the loss scores. Understanding exactly what happens when you call model(x) including shapes the autograd graph and train versus eval mode prevents most beginner bugs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An assembly line moving a raw material through each station in order ending with a finished product mirrors exactly how a forward pass moves data through each layer to produce a prediction.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team debugging an unexpected model output traced the issue directly by inspecting the forward pass step by step checking the output shape and values after each layer quickly pinpointing exactly which layer introduced the problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Loss functions need a prediction to compare against the correct answer and optimizers need gradients that only exist if the forward pass recorded a graph. The forward pass is the first half of every training step and the only step at inference time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Forward method | The function in an nn.Module defining exactly how data flows through layers |
| model(x) | Calls Module.__call__ which runs any hooks and then forward. Preferred over model.forward(x) |
| Intermediate output | The result produced by one layer before it becomes the input to the next. Also called activations |
| Batch dimension | The first dimension of the input. A batch of 8 examples with 10 features has shape (8, 10) |
| Logits | The raw output of the last layer before any sigmoid or softmax |
| Computational graph | The record autograd builds during the forward pass. Each output tensor has a grad_fn pointing into it |
| Train and eval mode | model.train() and model.eval() switch layers such as Dropout and BatchNorm between training and inference behaviour |

### 3.2 Fundamental principles

The forward pass moves data from inputs to prediction and the backward pass from the Autograd module moves gradients from the loss back to the weights. Every layer keeps the batch dimension and changes the feature dimension. An nn.Linear(10, 32) turns shape (batch, 10) into (batch, 32). As long as gradient tracking is on each output remembers how it was made which is what makes the backward pass possible.

![Backward pass covered earlier flowing gradients backward through the graph compared with forward pass flowing data forward through the model to a prediction](../images/forward-pass/1785933918818-4374182.png)

*This comparison shows exactly how the forward and backward passes are two complementary halves of a single training step moving in opposite directions.*

### 3.3 Important components

- The input tensor the raw data entering the model.
- Intermediate outputs the results produced as data moves layer by layer.
- The final prediction the model's output after the last layer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a batch of input data as a tensor.
> - Pass it through the first layer producing an intermediate output.
> - Feed that output through every remaining layer in order.
> - The final layer produces the model's prediction.

### 4.2 Internal processing

When you call model(x) PyTorch runs Module.__call__. It runs any forward pre hooks then your forward method then any forward hooks. Inside forward each layer is itself a Module so calling it repeats the same process. Each tensor operation computes its result and if any input requires grad it attaches a grad_fn that links the result back to its inputs. Under torch.no_grad() this recording is skipped which saves memory.

![Taking a batch of input data as a tensor passing it through the first layer producing an intermediate output feeding that output through every remaining layer in order final layer produces the model's prediction](../images/forward-pass/1785933920907-933144712.png)

*This flow is exactly the practical process behind running a forward pass through any PyTorch model.*

### 4.3 Data flow

Data enters as a tensor of shape (batch, features). It flows through the layers in the order written in forward and leaves as predictions or logits of shape (batch, outputs). In training the logits go into the loss. At inference they go to the application often after softmax or sigmoid. Layers like Dropout behave differently in the two cases so call model.train() before training and model.eval() before inference.

![Why the forward pass matters as its own distinct step including defining exactly how a model turns input into prediction building the computational graph autograd needs later and being used identically for both training and inference](../images/forward-pass/1785933924965-511912516.png)

*Recognizing these benefits together is exactly what a developer needs to see why the forward pass is central to understanding how any model actually works.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A batch of data needing a prediction from the model has a forward pass run data through every layer sequentially. The computational graph is recorded along the way for gradients leaving a prediction ready for loss calculation or direct use.

![A batch of data needing a prediction from the model forward pass running data through every layer sequentially computational graph recorded along the way for gradients prediction ready for loss calculation or direct use](../images/forward-pass/1785933927162-110076004.png)

*This end-to-end view is exactly how the forward pass fits into both training and pure inference producing a usable prediction either way.*

### 5.2 Component interaction

- The next lesson covers building a neural network assembling everything covered so far into one model and training it.
- This builds on optimizers from the previous lesson. The forward pass produces the loss whose gradients the optimizer uses.
- It also connects to the computational graph covered in the Autograd module that the forward pass builds as data flows through the model.

### 5.3 Scalability considerations

The cost of a forward pass grows with the batch size and the number of layers. During training the intermediate outputs are kept in memory until backward runs which is often the biggest memory cost. At inference torch.no_grad() or torch.inference_mode() drops them so much larger batches fit.

### 5.4 Where it fits in production

Training and live inference run the same forward method but not in exactly the same way. Inference uses model.eval() so Dropout is off and BatchNorm uses its stored statistics and it runs inside torch.inference_mode() so no graph is recorded.

---

## 6. Examples

### 6.1 Beginner example

A forward pass through one nn.Linear layer is just a matrix multiply plus bias. The example checks this and shows that the output carries a grad_fn because a graph was recorded.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
layer = nn.Linear(3, 2)
x = torch.tensor([[1.0, 2.0, 3.0],
                  [0.5, -1.0, 2.0]])

prediction = layer(x)
by_hand = x @ layer.weight.T + layer.bias

print("input shape:", tuple(x.shape))
print("prediction shape:", tuple(prediction.shape))
print("matches x @ W.T + b:", torch.allclose(prediction, by_hand))
print("graph recorded:", prediction.grad_fn is not None)
```

```text
input shape: (2, 3)
prediction shape: (2, 2)
matches x @ W.T + b: True
graph recorded: True
```

### 6.2 Intermediate example

Forward hooks let you watch every layer of a model without editing its code. Here a hook prints the input and output shape of each layer of a five layer nn.Sequential for a batch of 8 examples.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(
    nn.Linear(10, 32),
    nn.ReLU(),
    nn.Linear(32, 16),
    nn.ReLU(),
    nn.Linear(16, 3),
)

def show_shape(module, inputs, output):
    print(f"{module.__class__.__name__:6s} {tuple(inputs[0].shape)} -> {tuple(output.shape)}")

handles = [layer.register_forward_hook(show_shape) for layer in model]
logits = model(torch.randn(8, 10))
for h in handles:
    h.remove()
print("final logits shape:", tuple(logits.shape))
```

```text
Linear (8, 10) -> (8, 32)
ReLU   (8, 32) -> (8, 32)
Linear (8, 32) -> (8, 16)
ReLU   (8, 16) -> (8, 16)
Linear (8, 16) -> (8, 3)
final logits shape: (8, 3)
```

The batch size of 8 stays the same through the whole pass while the feature size changes 10 to 32 to 16 to 3. Removing the hooks afterwards keeps later passes quiet.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A deployed recommendation service loads the model once calls model.eval() and runs every request inside torch.inference_mode(). Requests that arrive together are grouped into one batch so a single forward pass scores many users at once.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that runs the same input through a network with Dropout in train mode and in eval mode. It shows why model.eval() and no_grad matter for inference.

```python
import torch
import torch.nn as nn

class SmallNetwork(nn.Module):
    def __init__(self):
        super().__init__()
        self.layer1 = nn.Linear(3, 8)
        self.activation = nn.ReLU()
        self.dropout = nn.Dropout(p=0.5)
        self.layer2 = nn.Linear(8, 1)

    def forward(self, x):
        hidden = self.activation(self.layer1(x))
        hidden = self.dropout(hidden)
        return self.layer2(hidden)

if __name__ == "__main__":
    torch.manual_seed(42)
    model = SmallNetwork()
    x = torch.tensor([[1.0, 2.0, 3.0]])

    model.train()
    first = model(x).item()
    second = model(x).item()
    print("train mode, same input twice:", round(first, 4), round(second, 4))

    model.eval()
    with torch.no_grad():
        a = model(x)
        b = model(x)
    print("eval mode, same input twice:", round(a.item(), 4), round(b.item(), 4))
    print("graph recorded under no_grad:", a.grad_fn is not None)
```

```text
train mode, same input twice: -0.0268 -0.1318
eval mode, same input twice: 0.3915 0.3915
graph recorded under no_grad: False
```

### 7.2 Code explanation

- forward defines the order layer1 then ReLU then Dropout then layer2.
- In train mode Dropout randomly zeroes half the hidden values each call so the same input gives different outputs.
- model.eval() turns Dropout off so repeated calls give the same output.
- Inside torch.no_grad() no graph is recorded so grad_fn is None and memory is saved.

### 7.3 Best coding practices

- Call model(x) and not model.forward(x) so hooks run.
- Keep forward free of print statements in real code. Use hooks or a debugger when you need to inspect it.
- Call model.eval() and use torch.inference_mode() or torch.no_grad() for inference.
- Write the expected shape of each step in a docstring for anything more complex than nn.Sequential.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch where calling a model instance like model(x) runs its forward method through Module.__call__.
- torchvision and Hugging Face Transformers provide pretrained models whose forward methods you call the same way.
- torchinfo prints each layer's output shape by running a forward pass on a dummy input.

### 8.2 Frameworks

Every training loop covered in the Training Pipeline module calls the forward pass first on each batch before computing loss and running backpropagation.

### 8.3 Tools

register_forward_hook lets you read intermediate outputs without changing the model code as in section 6.2. torchinfo summary runs one forward pass and prints a table of shapes and parameter counts. The PyTorch profiler shows how long each layer's forward takes.

### 8.4 When to use each

Use model.train() with gradients on during training. Use model.eval() with torch.inference_mode() during validation testing and serving. Forgetting either switch gives wrong results or wastes memory.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The forward method defines in one place how a model turns input into a prediction.
- PyTorch runs it eagerly like normal Python so you can use if statements loops and a debugger inside it.
- It builds the computational graph automatic differentiation needs as a side effect of normal execution.

### 9.2 Drawbacks

- A very complex forward method can become hard to read and debug if not organized carefully.
- An incorrect layer order in the forward method silently produces a wrong but still runnable model.

### 9.3 Trade-offs

A more complex forward pass trades some readability for the flexibility to implement genuinely custom non-standard model architectures.

### 9.4 Common mistakes

- Calling layers in the wrong order inside forward which still runs but builds a different model.
- Declaring a layer in __init__ and never using it in forward so it never trains.
- Forgetting model.eval() at inference so Dropout stays on and predictions are random.
- Passing a single example of shape (features,) when the model expects (batch, features).

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps forward short and readable and moves repeated pieces into their own nn.Module blocks. Tests run a forward pass on a dummy batch and assert the output shape so architecture changes that break shapes are caught in CI.

### 10.2 Optimization techniques

Check intermediate tensor shapes during development to confirm the forward pass behaves as intended before starting a full training run.

### 10.3 Performance recommendations

Avoid moving tensors between CPU and GPU inside forward and avoid calling .item() there because both force a sync. Batch inputs together instead of looping over single examples. For extra speed torch.compile(model) can fuse the operations in forward.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Every Transformers model is an nn.Module. outputs = model(**inputs) runs its forward pass and returns logits and optionally hidden states from every layer.

### 11.2 torchvision

Pretrained models such as resnet50 take a batch of images of shape (batch, 3, height, width) and their forward pass returns 1000 logits per image.

### 11.3 Meta

The reference Llama code from Meta implements generation as repeated forward passes. Each pass predicts the next token and the result is fed back in.

### 11.4 PyTorch team

The torch.compile feature introduced in PyTorch 2.0 works by capturing the operations run during a model's forward pass and compiling them into faster kernels.

### 11.5 TorchServe and similar servers

Model servers such as TorchServe load a model call eval and run the forward pass on each batch of requests under no grad.

### 11.6 OpenAI Whisper

The open source Whisper code runs an encoder forward pass on the audio once and then runs decoder forward passes token by token to produce the transcript.

### 11.7 Production architecture

A typical production architecture shares the same model class between training and serving code. The serving side loads the weights calls model.eval() and wraps forward in torch.inference_mode() which keeps behaviour consistent with validation results.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small model and trace its forward pass step by step by printing intermediate outputs.

### 12.2 Step-by-step implementation

1. Define a model with two linear layers a ReLU and a Dropout layer.
2. Register a forward hook on each layer that prints its input and output shape.
3. Pass a batch of 4 examples through the model in train mode and then in eval mode under torch.no_grad().
4. Compare the outputs and check grad_fn on each to confirm what eval and no_grad change.

### 12.3 Production-ready approach

A production-ready approach adds a unit test that runs a forward pass on a dummy batch and checks the output shape and that model.eval() gives repeatable outputs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common forward pass error is a shape mismatch. Here the model expects 3 features but receives 5. The message lists both shapes which tells you which layer to look at.

```python
import torch
import torch.nn as nn

model = nn.Sequential(nn.Linear(3, 4), nn.ReLU(), nn.Linear(4, 1))
try:
    model(torch.randn(2, 5))
except RuntimeError as e:
    print("RuntimeError:", e)
```

```text
RuntimeError: addmm: mat1 and mat2 shapes cannot be multiplied (2x5 and 3x4)
```

A quieter bug is calling layers in the wrong order or skipping one. The model runs without error but it is not the model you meant to build. Printing the model and checking shapes with hooks catches this.

### 13.2 Debugging techniques

When predictions look wrong register forward hooks or set a breakpoint inside forward and check the shape mean and standard deviation of each intermediate output. Values that are all zero after a ReLU or that grow very large point to the layer causing the problem.

### 13.3 Monitoring

In serving monitor forward pass latency at p50 and p95 and the batch size used. A sudden latency jump usually means inputs grew larger or batching stopped working.

### 13.4 Logging

Log input and output shapes at the forward pass boundary during debugging. In production log the model version with each prediction so outputs can be traced back to the exact weights.

### 13.5 Security

Validate input shape dtype and value ranges before the forward pass. A request with a huge sequence length or batch can exhaust GPU memory so set upper limits at the API layer.

### 13.6 Cost optimization

Running inference under torch.inference_mode() saves the memory used for the graph and lets you use bigger batches. Batching requests together uses the GPU far better than one forward pass per request.

---

## 14. Summary

### 14.1 Key takeaways

- The forward pass flows input data through every layer of a model in order to produce a prediction.
- It is defined in a model's forward method and run by calling model(x).
- It builds the computational graph automatic differentiation uses unless you run it under no_grad.
- Training and inference run the same forward method but inference uses model.eval() and no gradient tracking.

### 14.2 Important points to remember

- Keep forward logic clear and well-organized for easier debugging.
- Check intermediate shapes during development to catch mistakes early.
- The next lesson covers building a neural network assembling everything covered so far into one model.

### 14.3 Quick revision

The forward pass flows input data through every layer of a model in order producing the final prediction and building the graph autograd needs. Use model.eval() and inference_mode for predictions. The next lesson covers building a neural network assembling everything covered so far into one model.

