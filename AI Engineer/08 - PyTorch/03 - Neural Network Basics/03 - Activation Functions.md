# Activation Functions

*AI Engineer › PyTorch › Neural Network Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/activation-functions

The previous lesson introduced torch.nn and nn.Module which let you build models out of layers like nn.Linear. This lesson covers activation functions that bend a layer's purely straight-line output into a non-linear shape giving a network the ability to learn genuinely complex patterns.

![Output of a linear layer purely straight-line math activation function bending it into a non-linear shape resulting in network able to learn genuinely complex patterns](../images/activation-functions/1785933723212-801682427.png)

*This is exactly what an activation function does: bending straight-line math into a curved non-linear shape a network can use to learn complex patterns.*

---

## 1. Introduction

### 1.1 What is it?

An activation function is a non-linear transformation like ReLU or sigmoid applied to a layer's output giving a neural network the ability to model complex non-linear relationships rather than just straight lines.

### 1.2 Why does it exist?

Activation functions exist because stacking linear layers alone without any non-linearity between them mathematically collapses into a single simple linear function no matter how many layers you add.

### 1.3 Why should you learn it?

This builds directly on the torch.nn lesson. An nn.Linear layer on its own can only draw straight lines and flat planes. Activation functions are the small piece that sits between those layers and lets a network fit curves and decision boundaries of almost any shape. Every network you build later in this course from MLPs to CNNs and transformers has an activation between its layers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A thermostat that only ever adjusts temperature in a perfectly straight proportional line cannot handle a room with a sudden draft or a closed door. An activation function gives a model that same ability to respond to genuinely non-linear real-world situations.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early prototype stacked several linear layers without any activation function in between and no matter how many layers were added the model could still only learn simple straight-line relationships. Adding a ReLU activation between each layer immediately let the same model learn far more complex curved patterns in the data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> nn.Linear layers from the torch.nn lesson perform linear transformations on their own. Activation functions are what break that linearity. Without them a hundred layer network has exactly the same power as one linear layer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Activation function | A fixed function applied to every value of a layer's output one by one. It has no learnable weights |
| ReLU | max(0, x). Negative values become zero and positive values pass through unchanged |
| Sigmoid | 1 / (1 + e^-x). Squashes any value into the range 0 to 1 so it can be read as a probability |
| Tanh | Squashes any value into the range -1 to 1 and is centred on zero |
| GELU | A smooth version of ReLU used in transformers such as BERT and GPT-2 |
| Softmax | Turns a vector of scores into probabilities that add up to 1. Used for multi class outputs |
| Non-linearity | A transformation that cannot be written as a straight line or as Wx + b |
| Vanishing gradient | Gradients that shrink towards zero as they flow back through many layers so early layers barely learn |
| Dying ReLU | A ReLU unit whose input is negative for every example so it always outputs zero and stops learning |

### 3.2 Fundamental principles

Two linear layers without an activation collapse into one. Layer one gives W1x + b1 and layer two gives W2(W1x + b1) + b2. Multiply it out and you get (W2W1)x + (W2b1 + b2) which is just another linear layer with weight W2W1 and bias W2b1 + b2. Adding more layers never escapes this. Put a non-linear function f between them as in W2 f(W1x + b1) + b2 and the collapse no longer works. That is the whole reason activation functions exist.

![Stacked linear layers alone collapsing into one single linear function compared with linear layers plus activation functions forming a genuinely complex non-linear model](../images/activation-functions/1785933725520-840068604.png)

*This comparison shows exactly why activation functions are not optional: without them depth adds no real modeling power at all.*

### 3.3 Important components

- ReLU the default choice for hidden layers because it is cheap to compute and its gradient is exactly 1 for positive inputs.
- Sigmoid and tanh which squash values into a fixed range. Sigmoid is used for a single yes or no output and inside LSTM gates.
- GELU and SiLU smooth ReLU style functions that are standard in modern transformers.
- Softmax used on the final layer when the output must be a probability over several classes.
- Placement an activation sits right after a hidden layer's linear output. The final layer often has none because the loss function handles it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the raw output of a linear layer.
> - Pass it through a non-linear activation function like ReLU.
> - The function transforms each value based on a fixed rule.
> - The non-linear output is passed on to the next layer.

### 4.2 Internal processing

An activation works element by element. A hidden output of shape (batch, 8) goes in and a tensor of the same shape comes out with each number transformed on its own. Softmax is the exception because it looks at a whole row to make the values add up to 1. Activations hold no weights so model.parameters() never includes them. During backward autograd multiplies the incoming gradient by the activation's derivative. For ReLU that derivative is 1 for positive inputs and 0 for negative inputs. For sigmoid it is at most 0.25 which is why gradients shrink when many sigmoid layers are stacked.

![Taking the raw output of a linear layer passing it through a non-linear activation function like ReLU function transforming each value based on a fixed rule non-linear output passed on to the next layer](../images/activation-functions/1785933727256-883552667.png)

*This flow is exactly the practical process behind applying an activation function inside a network.*

### 4.3 Data flow

In a typical forward pass the input goes into nn.Linear then into ReLU then into the next nn.Linear and so on. The values that come out of each ReLU are called activations and they are what the next layer actually sees. Units that output zero for an input pass nothing forward and also receive no gradient for that input. The last layer usually returns raw scores called logits with no activation. The loss function in the next lesson then applies sigmoid or softmax internally in a numerically safe way.

![Why use activation functions between layers including introducing the non-linearity needed for complex patterns preventing stacked layers from collapsing into one linear function and different functions suiting different layers and problems](../images/activation-functions/1785933728875-202169541.png)

*Recognizing these benefits together is exactly what a developer needs to see why activation functions are a required not optional part of every real neural network.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A network needing to learn a genuinely non-linear pattern has activation functions placed between every linear layer. Each layer's non-linear output feeds into the next layer resulting in a network capable of learning complex real-world relationships.

![A network needing to learn a genuinely non-linear pattern activation functions placed between every linear layer each layer's non-linear output feeding into the next layer network capable of learning complex real-world relationships](../images/activation-functions/1785933730474-68853349.png)

*This end-to-end view is exactly how activation functions fit into a real network's architecture layer after layer.*

### 5.2 Component interaction

- The next lesson covers loss functions measuring exactly how wrong a model's prediction is.
- This builds directly on torch.nn covered in the previous lesson where activations appear as modules like nn.ReLU.
- It also connects to weight initialization covered in the Model Optimization module since ReLU networks usually use Kaiming initialization and tanh networks use Xavier initialization.

### 5.3 Scalability considerations

Activation functions scale to networks of any depth. The catch is the gradient. Stacking many sigmoid or tanh layers shrinks the gradient at every step so very deep networks use ReLU style activations together with normalisation layers and residual connections which are covered later in this course.

### 5.4 Where it fits in production

Every production neural network uses activation functions between its layers chosen deliberately based on the specific architecture and problem being solved.

---

## 6. Examples

### 6.1 Beginner example

Pass the same five numbers through the common activation functions provided by torch.nn and compare what each one does.

```python
import torch
import torch.nn as nn

x = torch.tensor([-2.0, -0.5, 0.0, 0.5, 2.0])

print("input:  ", x.tolist())
print("ReLU:   ", nn.ReLU()(x).tolist())
print("Sigmoid:", [round(v, 4) for v in nn.Sigmoid()(x).tolist()])
print("Tanh:   ", [round(v, 4) for v in nn.Tanh()(x).tolist()])
print("GELU:   ", [round(v, 4) for v in nn.GELU()(x).tolist()])
print("Softmax:", [round(v, 4) for v in nn.Softmax(dim=0)(x).tolist()])
```

```text
input:   [-2.0, -0.5, 0.0, 0.5, 2.0]
ReLU:    [0.0, 0.0, 0.0, 0.5, 2.0]
Sigmoid: [0.1192, 0.3775, 0.5, 0.6225, 0.8808]
Tanh:    [-0.964, -0.4621, 0.0, 0.4621, 0.964]
GELU:    [-0.0455, -0.1543, 0.0, 0.3457, 1.9545]
Softmax: [0.0126, 0.0563, 0.0928, 0.1529, 0.6855]
```

ReLU throws away the negatives. Sigmoid maps everything into 0 to 1 with 0 mapping to 0.5. Tanh is the same S shape but runs from -1 to 1. GELU is close to ReLU but lets small negative values through. Softmax looks at all five values together and returns probabilities that sum to 1.

### 6.2 Intermediate example

This example proves the collapse from section 3.2. Two linear layers with no activation give exactly the same output as one linear layer built from their combined weights. Add ReLU between them and that is no longer true.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
layer1 = nn.Linear(3, 5)
layer2 = nn.Linear(5, 2)
x = torch.randn(4, 3)

no_activation = layer2(layer1(x))

W = layer2.weight @ layer1.weight
b = layer2.weight @ layer1.bias + layer2.bias
single_layer = x @ W.T + b

print("two layers equal one layer:", torch.allclose(no_activation, single_layer, atol=1e-6))

with_relu = layer2(torch.relu(layer1(x)))
print("with ReLU still equal:", torch.allclose(with_relu, single_layer, atol=1e-6))
```

```text
two layers equal one layer: True
with ReLU still equal: False
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A ResNet image classifier in torchvision uses ReLU after almost every convolution and batch norm layer. That non-linearity is what lets it separate a thousand ImageNet classes. Its final nn.Linear layer returns raw logits and nn.CrossEntropyLoss applies softmax internally during training. Softmax is only applied by hand at inference time when you want readable probabilities.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script with a ReLU between two linear layers. The forward method also returns the hidden activations so you can see which units ReLU switched off for this input.

```python
import torch
import torch.nn as nn

class SmallNetwork(nn.Module):
    def __init__(self):
        super().__init__()
        self.layer1 = nn.Linear(4, 8)
        self.activation = nn.ReLU()
        self.layer2 = nn.Linear(8, 1)

    def forward(self, x):
        hidden = self.activation(self.layer1(x))
        return self.layer2(hidden), hidden

if __name__ == "__main__":
    torch.manual_seed(42)
    model = SmallNetwork()
    x = torch.tensor([[1.0, -2.0, 3.0, -4.0]])

    output, hidden = model(x)
    print("Hidden after ReLU:", [round(v, 4) for v in hidden[0].tolist()])
    print("Zeroed hidden units:", int((hidden == 0).sum()), "of", hidden.numel())
    print("Model output:", round(output.item(), 4))
    print("ReLU has parameters:", len(list(model.activation.parameters())))
```

```text
Hidden after ReLU: [0.0, 0.0, 1.9415, 1.5486, 0.0, 0.0, 0.9, 3.9308]
Zeroed hidden units: 4 of 8
Model output: 1.3896
ReLU has parameters: 0
```

### 7.2 Code explanation

- nn.ReLU() is a module with no parameters. It is stored as an attribute only so it shows up when you print the model.
- forward passes data through layer1 then ReLU then layer2. Half of the eight hidden units were negative for this input so ReLU set them to zero.
- torch.manual_seed(42) fixes the random starting weights so the printed numbers are repeatable.
- The output layer has no activation. It returns a raw score that a loss function or a later sigmoid can turn into a probability.

### 7.3 Best coding practices

- Choose an activation function deliberately based on the layer's role like ReLU for hidden layers and sigmoid for a binary output.
- Place an activation function after each linear layer that needs non-linearity not necessarily after the very last output layer.
- Do not put softmax on the output if you train with nn.CrossEntropyLoss because that loss already applies log softmax inside.
- Use torch.relu or torch.nn.functional.relu inside forward when you prefer functions. They behave exactly like nn.ReLU().

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides nn.ReLU nn.LeakyReLU nn.Sigmoid nn.Tanh nn.GELU nn.SiLU and nn.Softmax in torch.nn.
- torch.nn.functional provides the same activations as plain functions such as F.relu and F.gelu for use inside forward.
- Hugging Face Transformers picks a model's activation from its config field hidden_act such as gelu or silu.

### 8.2 Frameworks

Every specialized architecture like CNNs and transformers covered in the Model Building module relies on activation functions between its layers.

### 8.3 Tools

Plot an activation with matplotlib by passing torch.linspace(-5, 5, 200) through it to see its shape. To inspect a live model attach a forward hook with register_forward_hook on an activation module and record how many outputs are zero or saturated. TensorBoard covered later in this course can show histograms of these activations during training.

### 8.4 When to use each

Use ReLU as a strong default for hidden layers in MLPs and CNNs. Use GELU or SiLU when you build a transformer. Use LeakyReLU if many ReLU units are dying. For outputs use no activation for regression and let the loss handle sigmoid or softmax for classification. Apply sigmoid or softmax yourself only when you need probabilities at prediction time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Activation functions introduce the non-linearity a network needs to model complex patterns.
- They prevent stacked layers from mathematically collapsing into a single simple linear function.

### 9.2 Drawbacks

- Some activation functions like sigmoid can cause gradients to vanish in a very deep network.
- Choosing the wrong activation for a given layer can slow down or even prevent effective training.

The code below shows why sigmoid struggles in deep networks. Its gradient is never larger than 0.25 while ReLU passes a gradient of exactly 1 for positive inputs.

```python
import torch

x = torch.linspace(-6, 6, 7, requires_grad=True)

torch.sigmoid(x).sum().backward()
print("sigmoid grads:", [round(v, 4) for v in x.grad.tolist()])

x.grad = None
torch.relu(x).sum().backward()
print("ReLU grads:   ", x.grad.tolist())

print("sigmoid grad through 10 layers at best:", 0.25 ** 10)
```

```text
sigmoid grads: [0.0025, 0.0177, 0.105, 0.25, 0.105, 0.0177, 0.0025]
ReLU grads:    [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0]
sigmoid grad through 10 layers at best: 9.5367431640625e-07
```

### 9.3 Trade-offs

ReLU is fast and keeps gradients strong but can die and is not smooth at zero. Sigmoid and tanh give a bounded output but saturate and shrink gradients. GELU and SiLU are smooth and work well in transformers but cost a little more compute than ReLU.

### 9.4 Common mistakes

- Forgetting to include an activation function at all causing stacked layers to collapse into a simple linear model.
- Using sigmoid throughout a very deep network risking vanishing gradients during training.
- Adding softmax before nn.CrossEntropyLoss which applies softmax twice and slows training.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses ReLU or a ReLU variant as a strong default for hidden layers reserving sigmoid and softmax specifically for output layers.

### 10.2 Optimization techniques

Match the activation to the weight initialization covered in the Model Optimization module. Kaiming (He) initialization was designed for ReLU and Xavier (Glorot) initialization for tanh and sigmoid. A good pairing keeps the size of activations stable from layer to layer.

### 10.3 Performance recommendations

Stick with ReLU or GELU unless you have a measured reason to change. Exotic activations rarely beat them and can be slower because they are less optimised on GPUs. If you see a high fraction of zero outputs try LeakyReLU or a lower learning rate.

---

## 11. Real Company Usage

### 11.1 AlexNet

The 2012 AlexNet paper by Krizhevsky Sutskever and Hinton reported that ReLU let their ImageNet network train several times faster than the same network with tanh. That result made ReLU the default for deep learning.

### 11.2 torchvision

The ResNet VGG and MobileNet models in torchvision use ReLU or ReLU6 between their layers. Printing one of them shows nn.ReLU modules all through the network.

### 11.3 OpenAI

OpenAI's open source GPT-2 code uses the GELU activation inside every transformer block feed forward layer.

### 11.4 Google

BERT from Google uses GELU. Researchers at Google Brain also published Swish in 2017 which PyTorch provides as nn.SiLU.

### 11.5 Meta

Meta's open Llama models use SwiGLU in their feed forward layers. It is built from the SiLU activation and a gating multiplication.

### 11.6 Hugging Face

In the Transformers library each model config has a hidden_act field such as gelu or silu and the model looks up the matching activation module from it.

### 11.7 Production architecture

A typical production model uses one activation family through all its hidden layers and returns logits from the last layer. Sigmoid or softmax is applied only at serving time when the application needs probabilities.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small network that learns the XOR pattern and show that it fails without an activation function and succeeds with one.

### 12.2 Step-by-step implementation

1. Create the four XOR inputs [0,0] [0,1] [1,0] [1,1] with targets 0 1 1 0.
2. Build nn.Sequential(nn.Linear(2, 8), nn.Linear(8, 1)) with no activation and a second copy with nn.ReLU() between the layers.
3. Train both for a few hundred steps with the loss and optimizer you will meet in the next two lessons.
4. Compare predictions. The linear model cannot separate XOR and the ReLU model can.

### 12.3 Production-ready approach

A production-ready approach chooses activation functions deliberately for each layer's role monitors for gradient issues and matches choices with proper initialization.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is defining self.activation = nn.ReLU() in __init__ but never calling it in forward. Printing the model still shows ReLU so the mistake is easy to miss while the network behaves like a single linear layer. Another is dying ReLU where a large negative bias or a too high learning rate pushes a unit's input below zero for every example.

### 13.2 Debugging techniques

Attach a forward hook to the ReLU module and print the fraction of outputs that are exactly zero. Around half is normal for random weights. A value close to 1 means most units are dead.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(10, 32), nn.ReLU(), nn.Linear(32, 1))
x = torch.randn(64, 10)

def dead_fraction(module, inputs, output):
    print("fraction of zero ReLU outputs:", round((output == 0).float().mean().item(), 3))

model[1].register_forward_hook(dead_fraction)
model(x)

with torch.no_grad():
    model[0].bias.fill_(-5.0)
model(x)
```

```text
fraction of zero ReLU outputs: 0.46
fraction of zero ReLU outputs: 1.0
```

### 13.3 Monitoring

During training log the fraction of zero ReLU outputs and the mean and standard deviation of activations per layer every few hundred steps. A fraction that climbs towards 1 or activations that keep growing are early signs of a learning rate or initialization problem.

### 13.4 Logging

Log which activation each layer uses as part of the model config so that a saved checkpoint can be rebuilt with exactly the same architecture. Swapping ReLU for GELU when loading old weights silently changes the model's predictions.

### 13.5 Security

Activation functions hold no weights so they carry no secret data of their own. Bounded outputs from sigmoid and softmax are still not a defence on their own. A model's confidence score can be pushed to extreme values by adversarial inputs so do not treat a high softmax probability as proof that an input is safe.

### 13.6 Cost optimization

ReLU is one comparison per value and is the cheapest activation. GELU and SiLU need an exponential or error function so they cost a little more but this is tiny next to the matrix multiplications in linear layers. Use nn.ReLU(inplace=True) only when memory is tight and you are sure the input is not needed again.

---

## 14. Summary

### 14.1 Key takeaways

- Activation functions introduce the non-linearity a network needs to learn complex patterns.
- Without them stacked linear layers collapse into a single simple linear function.
- ReLU is a strong default for hidden layers while sigmoid and softmax suit specific output layers.

### 14.2 Important points to remember

- Always place an activation function between layers that need non-linearity.
- Choose the activation deliberately based on the layer's role in the model.
- The next lesson covers loss functions measuring exactly how wrong a model's prediction is.

### 14.3 Quick revision

Activation functions bend a layer's straight-line output into a non-linear shape giving a network the ability to learn genuinely complex patterns. The next lesson covers loss functions measuring exactly how wrong a model's prediction is.

