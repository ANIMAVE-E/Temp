# Flattening

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/flattening

The previous lesson covered feature maps the grid-shaped feature volume produced by convolution. Flattening converts that grid into a flat list of numbers bridging convolutional layers with the fully connected layers covered in an earlier module.

![A multi dimensional feature map reshaped into one long vector ready for a fully connected layer](../images/flattening/1785843398210-468174377.png)

*This is exactly what flattening does: it reshapes a multi dimensional feature map into a single flat vector.*

---

## 1. Introduction

### 1.1 What is it?

Flattening reshapes a multi-dimensional stack of feature maps into a single one dimensional list of numbers without changing any of the underlying values.

A volume of 64 feature maps each 7 × 7 holds 64 × 7 × 7 = 3,136 numbers. After flattening each image is described by one vector of length 3,136. The batch dimension is kept so a batch of 32 images goes from shape (32, 64, 7, 7) to (32, 3136).

### 1.2 Why does it exist?

Flattening exists because fully connected layers covered in an earlier module expect a flat list of numbers as input while convolution and pooling layers covered in earlier lessons produce grid-shaped output.

### 1.3 Why should you learn it?

Flattening is the standard bridge connecting the convolutional part of a network to its final classification layers appearing in nearly every classic convolutional architecture.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Unrolling a folded map into one long flat strip does not change any of the information on it only how it is physically arranged. Flattening does this same kind of rearrangement to a stack of feature maps without changing any of the actual values.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has built several convolutional layers that produce grid-shaped feature maps but needs to feed this into a fully connected layer covered in an earlier module that expects a flat list. Flattening solves this mismatch directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without flattening there would be no straightforward way to connect the grid-shaped output of convolutional layers to the flat-input expectations of fully connected layers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Flattening | Reshaping a multi-dimensional array into a single flat list per example |
| Fully connected layer | A layer expecting flat one dimensional input covered in an earlier module. nn.Linear in PyTorch |
| Reshape | A general operation that changes an array's shape without changing its values |
| start_dim | The first dimension that gets merged. nn.Flatten uses 1 so the batch dimension stays separate |
| Row-major order | Ordering where the last dimension changes fastest. PyTorch and NumPy flatten this way |

### 3.2 Fundamental principles

A stack of feature maps arranged by channels and height and width gets lined up into a single long list during flattening. No values are changed. They are only rearranged into this new simpler shape.

![A stack of feature maps arranged by width height and depth lining up every value into a single long list with no values changed only rearranged](../images/flattening/1785765834314-895413263.png)

*This value-preserving rearrangement is the entire operation behind flattening.*

The order is fixed. PyTorch stores images as (channels, height, width) and flattens in row-major order. So the list holds all of channel 0 row by row first and then all of channel 1 and so on. Keras stores images as (height, width, channels) by default so its Flatten layer puts the channels of each pixel next to each other. The same weights therefore cannot be copied between the two without reordering.

### 3.3 Important components

- The input shape describing width height and depth before flattening.
- The output length equal to the total number of values simply arranged differently.
- The ordering convention determining exactly how values get lined up into the flat list.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the final stack of feature maps produced by the convolutional part of the network.
> - Reshape this multi-dimensional array into a single flat list of values.
> - Feed this flat list into a fully connected layer covered in an earlier module.
> - Continue processing exactly as any other fully connected network would.

### 4.2 Internal processing

Internally flattening usually just changes how the same memory is indexed. No values are copied or computed when the tensor is contiguous in memory. If an earlier operation such as permute left the tensor non contiguous then torch.flatten and reshape make a copy while view raises an error.

### 4.3 Data flow

A multi-dimensional feature map flows into the flattening step producing a flat list that then flows directly into a fully connected layer covered in an earlier module.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Convolution and pooling layers both covered in earlier lessons work on grid-shaped data. Fully connected layers covered in an earlier module work on flat lists. Flattening bridges between these two worlds.

![Convolution and pooling layers working on grid-shaped data fully connected layers working on flat lists and flattening bridging between these two worlds](../images/flattening/1785765835766-390040432.png)

*This bridging role is exactly why flattening appears at a specific predictable point in most classic convolutional architectures.*

### 5.2 Component interaction

- Flattening directly follows the convolutional and pooling layers covered in earlier lessons in a typical architecture.
- It feeds directly into fully connected layers covered in an earlier module for final classification.
- Global average pooling covered in the next lesson provides an alternative more parameter-efficient bridge.

### 5.3 Scalability considerations

The Linear layer after flattening has (flattened size × output size) weights. In VGG-16 the flattened size is 512 × 7 × 7 = 25,088 and the next layer has 4,096 outputs. That one layer holds about 102.8 million of the network's roughly 138 million parameters. Global average pooling covered in the next lesson avoids this.

### 5.4 Where it fits in production

Flattening appears in many classic production convolutional architectures though newer designs increasingly favor global average pooling covered in the next lesson instead.

---

## 6. Examples

### 6.1 Beginner example

This example flattens a tiny volume of 2 channels each 2 × 3 so you can see the order of the values.

```python
import torch

volume = torch.arange(12).reshape(1, 2, 2, 3)
print("channel 0:")
print(volume[0, 0])
print("channel 1:")
print(volume[0, 1])

flat = torch.flatten(volume, start_dim=1)
print("flattened:", flat.tolist(), "shape", tuple(flat.shape))

```

```text
channel 0:
tensor([[0, 1, 2],
        [3, 4, 5]])
channel 1:
tensor([[ 6,  7,  8],
        [ 9, 10, 11]])
flattened: [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]] shape (1, 12)
```

### 6.2 Intermediate example

This example shows two common bugs. torch.flatten without start_dim merges the batch too. And a channels last tensor flattens in a different order than channels first which is what happens when Keras weights are copied into PyTorch.

```python
import torch
import torch.nn as nn

batch = torch.rand(4, 8, 5, 5)
print("nn.Flatten():", tuple(nn.Flatten()(batch).shape))
print("torch.flatten(x):", tuple(torch.flatten(batch).shape))
print("torch.flatten(x, 1):", tuple(torch.flatten(batch, 1).shape))

volume = torch.arange(12).reshape(1, 2, 2, 3)
channels_last = volume.permute(0, 2, 3, 1)
print("channels first order:", torch.flatten(volume, 1)[0, :6].tolist())
print("channels last order:", torch.flatten(channels_last, 1)[0, :6].tolist())

```

```text
nn.Flatten(): (4, 200)
torch.flatten(x): (800,)
torch.flatten(x, 1): (4, 200)
channels first order: [0, 1, 2, 3, 4, 5]
channels last order: [0, 6, 1, 7, 2, 8]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> AlexNet flattens its final 256 × 6 × 6 volume into 9,216 values and feeds them to a 4,096 unit fully connected layer. Vision Transformers also flatten but only the spatial part. The patch grid of shape (768, 14, 14) is flattened to (768, 196) and transposed so each of the 196 patches becomes one token.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using flattening with PyTorch. It prints the shape at each step and the parameter count of the Linear layer.

```python
import torch
import torch.nn as nn

model = nn.Sequential(
    nn.Conv2d(3, 8, kernel_size=3, padding=1),
    nn.ReLU(),
    nn.MaxPool2d(2),
    nn.Flatten(),
    nn.Linear(8 * 16 * 16, 10)
)

x = torch.rand(1, 3, 32, 32)
for layer in model:
    x = layer(x)
    print(f"{type(layer).__name__:<10} {tuple(x.shape)}")

print("Linear parameters:", sum(p.numel() for p in model[-1].parameters()))

```

```text
Conv2d     (1, 8, 32, 32)
ReLU       (1, 8, 32, 32)
MaxPool2d  (1, 8, 16, 16)
Flatten    (1, 2048)
Linear     (1, 10)
Linear parameters: 20490
```

### 7.2 Code explanation

- The convolution keeps 32 × 32 with padding=1 and max pooling halves it to 16 × 16 with 8 channels.
- nn.Flatten turns (1, 8, 16, 16) into (1, 2048) since 8 × 16 × 16 = 2,048. It keeps the batch dimension.
- nn.Linear(8 * 16 * 16, 10) must be given exactly 2,048 inputs. It has 2,048 × 10 weights plus 10 biases = 20,490 parameters.

### 7.3 Best coding practices

- Calculate the flattened size from the feature map shape at that point or print it with one dummy forward pass.
- nn.LazyLinear(10) infers the input size on the first forward pass which avoids hard coding 8 * 16 * 16.
- Use torch.flatten(x, 1) or nn.Flatten() inside forward methods so the batch dimension is never merged by mistake.
- Consider global average pooling covered in the next lesson as a more parameter-efficient alternative to flattening.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.Flatten(start_dim=1) as a layer and torch.flatten as a function plus nn.LazyLinear to skip computing the flattened size.
- TensorFlow and Keras providing a Flatten layer that flattens everything except the batch dimension.

### 8.2 Frameworks

Every major deep learning framework provides a simple flattening layer or operation as a standard building block.

### 8.3 Tools

torchinfo summary prints the shape after Flatten and the parameter count of the Linear layer after it. That makes an oversized fully connected layer easy to spot.

### 8.4 When to use each

Use flattening when connecting convolutional layers to fully connected layers especially in simpler or classic architecture designs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple straightforward way to connect convolutional and fully connected layers.
- Preserves all information from the feature maps since no values are discarded.

### 9.2 Drawbacks

- Can produce a very large flattened vector leading to an enormous number of parameters in the following layer.
- The following Linear layer has a separate weight for every position so it does not share weights across space like convolution does. A pattern that moves to a new position meets completely different weights.
- Fixes the input image size since a different image size gives a different flattened length and breaks the Linear layer.

### 9.3 Trade-offs

Flattening preserves all information but at the cost of potentially huge parameter counts a trade-off that global average pooling covered in the next lesson addresses differently.

### 9.4 Common mistakes

- Miscalculating the flattened size leading to a shape mismatch error in the following fully connected layer.
- Using flattening on very large feature maps without considering the resulting parameter explosion.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice calculates the flattened size carefully and considers global average pooling covered in the next lesson for larger feature maps.

### 10.2 Optimization techniques

Reduce feature map spatial size through pooling covered in earlier lessons before flattening to keep the resulting flat vector manageable.

### 10.3 Performance recommendations

Compare flattening against global average pooling covered in the next lesson when designing new architectures considering parameter count and performance trade-offs.

---

## 11. Real Company Usage

### 11.1 LeNet-5

LeNet-5 (1998) ends with 16 feature maps of size 5 × 5 which feed 120 fully connected units. That is 400 values going into the classifier.

### 11.2 AlexNet

AlexNet (2012) flattens 256 × 6 × 6 = 9,216 values into two 4,096 unit fully connected layers. These layers hold most of its roughly 60 million parameters.

### 11.3 VGG-16

VGG-16 (Oxford 2014) flattens 512 × 7 × 7 = 25,088 values. Its first fully connected layer alone has about 102.8 million weights out of roughly 138 million in total.

### 11.4 Network in Network and GoogLeNet

Network in Network (2013) and GoogLeNet from Google (2014) replaced the big flattened fully connected layers with global average pooling. This cut parameters sharply and is the topic of the next lesson.

### 11.5 Vision Transformer

ViT from Google Research (2020) flattens only the height and width of its patch grid. Each of the 196 patches of a 224 × 224 image becomes one token for the transformer.

### 11.6 Production architecture

Flattening after a large feature map is now mostly seen in small models and older designs. Modern CNN backbones use global average pooling and then a small Linear layer while transformers flatten the spatial grid into a token sequence.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small convolutional network that uses flattening to connect to a final classification layer and calculate the flattened size manually.

### 12.2 Step-by-step implementation

1. Build a small stack of convolution and pooling layers.
2. Calculate the expected feature map shape at the end of this stack.
3. Manually calculate the flattened size based on this shape.
4. Add a fully connected layer using this calculated size and confirm the network runs without shape errors.

```python
import torch
import torch.nn as nn

features = nn.Sequential(
    nn.Conv2d(1, 16, 5), nn.ReLU(), nn.MaxPool2d(2),
    nn.Conv2d(16, 32, 3), nn.ReLU(), nn.MaxPool2d(2),
)

size = 28
size = (size - 5 + 1) // 2
size = (size - 3 + 1) // 2
expected = 32 * size * size
print("expected spatial size:", size, "flattened:", expected)

model = nn.Sequential(features, nn.Flatten(), nn.Linear(expected, 10))
out = model(torch.rand(2, 1, 28, 28))
print("runs, output shape:", tuple(out.shape))

```

```text
expected spatial size: 5 flattened: 800
runs, output shape: (2, 10)
```

### 12.3 Production-ready approach

A production-ready approach carefully calculates flattened size or considers global average pooling covered in the next lesson to manage parameter count.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is miscalculating the flattened size causing a shape mismatch error at the following fully connected layer.

### 13.2 Debugging techniques

If a shape error occurs right after a flattening layer read the error message. PyTorch reports both shapes such as mat1 and mat2 shapes cannot be multiplied (1x2048 and 1024x10). The number right after the first x is the real flattened size so use it to fix the Linear layer or recheck the feature map dimensions.

### 13.3 Monitoring

Monitor parameter counts after flattening especially for large feature maps to catch unexpectedly huge fully connected layers.

### 13.4 Logging

Log the flattened size and resulting fully connected layer parameter count when documenting a new architecture.

### 13.5 Security

Flattening has no security role of its own. A model that flattens into a fixed size Linear layer fails on unexpected image sizes so validate and resize inputs at the API boundary instead of letting a request crash the model server.

### 13.6 Cost optimization

Managing feature map size before flattening directly controls the parameter count and therefore memory and compute cost of the following fully connected layer.

---

## 14. Summary

### 14.1 Key takeaways

- Flattening reshapes a multi-dimensional feature map into a single flat list of values.
- It bridges convolutional layers with fully connected layers covered in an earlier module.
- It can produce very large flattened vectors leading to many parameters in the next layer.

### 14.2 Important points to remember

- Flattening does not change any values only their arrangement.
- Reduce feature map size through pooling before flattening to keep parameter counts manageable.
- The next lesson covers global average pooling a smarter more efficient alternative to flattening.

### 14.3 Quick revision

Flattening reshapes a grid-shaped feature map into a flat list of values bridging convolutional and fully connected layers without changing any values. The next lesson covers global average pooling a smarter more parameter-efficient alternative to flattening.

