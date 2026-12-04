# Filters and Kernels

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/filters-and-kernels

The previous lesson covered the convolution operation which is the sliding multiply and sum process itself. Filters and kernels are the actual values inside that sliding window. They are the numbers a network learns during training.

![A small weight matrix that detects a specific pattern like an edge applied across the whole image](../images/filters-and-kernels/1785843385795-79733357.png)

*This is exactly what filters and kernels are: small learnable patterns that a convolution looks for across the image.*

---

## 1. Introduction

### 1.1 What is it?

A filter also called a kernel is a small grid of learnable numbers used inside the convolution operation to detect a specific visual pattern. Where the image patch looks like the filter the multiply and sum gives a large value. Where it does not the value is small or negative.

The two words are often used to mean the same thing. When people are being precise a kernel is one 2D grid such as 3 by 3 and a filter is the stack of kernels across all input channels. For an RGB input a 3 by 3 filter is really 3 kernels of 3 by 3 which gives 27 weights plus one bias.

### 1.2 Why does it exist?

Filters exist to give a convolutional network something to learn. Before deep learning engineers hand designed filters such as the Sobel edge detector. A CNN starts its filters with random values and lets training discover whichever patterns are most useful for the task.

### 1.3 Why should you learn it?

Filters are the learnable parameters of a convolutional layer. They play the same role that weights play in a fully connected layer from an earlier module. Knowing their shape lets you count a model's parameters and read its weights and debug shape errors.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A quality checker at a garment factory in Tiruppur may carry a set of stencils. One stencil checks that a collar has the right curve and another checks pocket position and another checks stitch spacing. Each stencil matches one kind of pattern and together they cover the whole shirt. A set of filters works the same way. Each one learns to match a different visual pattern in an image.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team does not know in advance which specific visual patterns edges textures or colors will be useful for their task. Filters solve this by letting the network learn the most useful patterns automatically through training.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without learnable filters a convolutional network would need hand-designed pattern detectors that would not adapt to the specific task or dataset.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Kernel | One small 2D grid of weights such as 3 by 3 |
| Filter | The stack of kernels across all input channels plus one bias. Produces one feature map |
| Kernel size | The width and height of a filter such as 3 by 3. Usually an odd number so the filter has a centre pixel |
| Number of filters | Set by out_channels in PyTorch. Each filter gives one output channel |
| Feature map | The output produced when one filter is applied across an entire image |
| Parameter count | out_channels times (in_channels times kH times kW plus 1) for a layer with bias |

### 3.2 Fundamental principles

Different filters each with their own learned values detect different patterns. One filter might learn to detect vertical edges and another horizontal edges and another a specific texture or colour. A filter with negative values on the left and positive values on the right responds strongly where the image gets brighter from left to right. That is a vertical edge.

![One filter learning to detect vertical edges another learning horizontal edges and another learning a texture or color all showing that different filters detect different patterns](../images/filters-and-kernels/1785765187335-663135520.png)

*This variety of learned patterns is what gives a convolutional network its rich understanding of visual content.*

### 3.3 Important components

- Kernel size which sets how large a local neighbourhood each filter examines. 3 by 3 is the most common choice today. 1 by 1 filters mix channels without looking at neighbours.
- Filter values which are the learnable numbers adjusted through backpropagation from an earlier module.
- The bias which is one learnable number per filter added to every output position.
- Feature maps which are the output produced by applying each filter across the whole image.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Initialize a filter's values randomly using the initialization schemes covered in an earlier module.
> - Apply this filter using the convolution operation covered in the previous lesson across the image.
> - Calculate loss and backpropagate covered in an earlier module to adjust the filter's values.
> - Repeat across many training examples until the filter learns to detect a useful pattern.

### 4.2 Internal processing

Internally gradient descent from an earlier module updates each filter's values in the direction that reduces loss. Because the same filter is used at every position its gradient is the sum of the gradients from all positions. So a filter is shaped by every place in every training image where its pattern helped or hurt.

### 4.3 Data flow

Filter values flow into the convolution operation at every layer and gradients flow back through backpropagation to update those same filter values during training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A convolution layer uses many filters at once and not just one. Each filter produces its own feature map. These maps stack together along the channel axis into a richer representation. The next layer's filters then look at all of these maps together so they can combine simple patterns into more complex ones.

![A convolution layer using many filters at once each producing its own feature map and these stacking together into a richer representation](../images/filters-and-kernels/1785765188747-175337132.png)

*This stacking of many feature maps together is exactly how a single convolutional layer captures a wide variety of patterns simultaneously.*

### 5.2 Component interaction

- Filters are the parameters used inside the convolution operation from the previous lesson.
- Padding and stride covered in upcoming lessons control exactly how filters slide across the image.
- Feature maps covered in more depth in a later lesson are the direct output of applying filters.

### 5.3 Scalability considerations

A layer's parameter count is out_channels times (in_channels times K times K plus 1). Its compute is roughly the output height times output width times that same weight count. Doubling the filters in one layer doubles that layer's cost and also doubles the input channels and so the cost of the next layer. Larger kernels grow the cost with the square of K so a 5 by 5 kernel costs about 2.8 times a 3 by 3.

### 5.4 Where it fits in production

Production CNNs such as VGG and ResNet use 3 by 3 filters almost everywhere. They start with 32 or 64 filters in early layers and double the count each time the image size is halved. This keeps the compute per layer roughly balanced across the network.

---

## 6. Examples

### 6.1 Beginner example

Applying three classic hand designed kernels to a 7 by 7 image of a bright square on a dark background. These are the kinds of patterns a CNN's first layer often learns on its own.

```python
import torch
import torch.nn.functional as F

image = torch.zeros(1, 1, 7, 7)
image[..., 2:5, 2:5] = 1.0

kernels = {
    "sobel x (vertical edges)": [[-1, 0, 1], [-2, 0, 2], [-1, 0, 1]],
    "sobel y (horizontal edges)": [[-1, -2, -1], [0, 0, 0], [1, 2, 1]],
    "box blur": [[1 / 9] * 3] * 3,
}

for name, values in kernels.items():
    k = torch.tensor(values, dtype=torch.float32).view(1, 1, 3, 3)
    out = F.conv2d(image, k)
    print(name)
    print(out[0, 0].round(decimals=2))
```

```text
sobel x (vertical edges)
tensor([[ 1.,  1.,  0., -1., -1.],
        [ 3.,  3.,  0., -3., -3.],
        [ 4.,  4.,  0., -4., -4.],
        [ 3.,  3.,  0., -3., -3.],
        [ 1.,  1.,  0., -1., -1.]])
sobel y (horizontal edges)
tensor([[ 1.,  3.,  4.,  3.,  1.],
        [ 1.,  3.,  4.,  3.,  1.],
        [ 0.,  0.,  0.,  0.,  0.],
        [-1., -3., -4., -3., -1.],
        [-1., -3., -4., -3., -1.]])
box blur
tensor([[0.1100, 0.2200, 0.3300, 0.2200, 0.1100],
        [0.2200, 0.4400, 0.6700, 0.4400, 0.2200],
        [0.3300, 0.6700, 1.0000, 0.6700, 0.3300],
        [0.2200, 0.4400, 0.6700, 0.4400, 0.2200],
        [0.1100, 0.2200, 0.3300, 0.2200, 0.1100]])
```

The Sobel x kernel gives large positive values on the left edge of the square and large negative values on the right edge. It is zero in flat regions. Sobel y does the same for the top and bottom edges. The box blur averages each 3 by 3 patch so the sharp square becomes a soft blob.

### 6.2 Intermediate example

Showing that a filter can be learned. A single 3 by 3 filter starts with random values and is trained with gradient descent to reproduce the output of a Sobel x filter on random images.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
sobel_x = torch.tensor([[-1.0, 0.0, 1.0],
                        [-2.0, 0.0, 2.0],
                        [-1.0, 0.0, 1.0]]).view(1, 1, 3, 3)

images = torch.rand(256, 1, 16, 16)
targets = F.conv2d(images, sobel_x)

conv = nn.Conv2d(1, 1, kernel_size=3, bias=False)
print("random start:\n", conv.weight.data[0, 0].round(decimals=2))

optimizer = torch.optim.Adam(conv.parameters(), lr=0.05)
for step in range(300):
    loss = F.mse_loss(conv(images), targets)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

print("final loss:", f"{loss.item():.6f}")
print("learned filter:\n", conv.weight.data[0, 0].round(decimals=2))
```

```text
random start:
 tensor([[-0.3300, -0.2700, -0.1900],
        [-0.2400,  0.1100, -0.1400],
        [-0.1900,  0.1900, -0.1800]])
final loss: 0.000000
learned filter:
 tensor([[-1.,  0.,  1.],
        [-2.,  0.,  2.],
        [-1.,  0.,  1.]])
```

Starting from random numbers the filter ends up as exactly the Sobel x kernel. Nobody told it the answer. It only saw inputs and the desired outputs. In a real CNN the desired output is the class label so the filters become whatever patterns best help to predict it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> When researchers plot the first layer filters of image classifiers such as AlexNet they see edge detectors at many angles and colour blob detectors. Zeiler and Fergus showed in 2013 that deeper layer filters respond to textures and then to object parts such as eyes and wheels. Production models learn this hierarchy on their own from data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that inspects the filters of a convolution layer with PyTorch. It prints their shapes and parameter count and default starting values. It then sets one filter by hand.

```python
import math
import torch
import torch.nn as nn

torch.manual_seed(0)
conv = nn.Conv2d(in_channels=3, out_channels=8, kernel_size=3)

print("weight shape (filters, in_channels, kH, kW):", tuple(conv.weight.shape))
print("bias shape:", tuple(conv.bias.shape))
print("parameters:", sum(p.numel() for p in conv.parameters()))

bound = 1 / math.sqrt(3 * 3 * 3)
print(f"default init range: +/- {bound:.4f}")
print(f"actual weight range: {conv.weight.min().item():.4f} to {conv.weight.max().item():.4f}")

image = torch.rand(1, 3, 32, 32)
feature_maps = conv(image)
print("feature maps shape:", tuple(feature_maps.shape))

with torch.no_grad():
    sobel_x = torch.tensor([[-1.0, 0.0, 1.0], [-2.0, 0.0, 2.0], [-1.0, 0.0, 1.0]])
    conv.weight[0] = sobel_x.expand(3, 3, 3)
    conv.bias[0] = 0.0
print("filter 0 is now a Sobel x filter on every channel:", torch.equal(conv.weight[0, 1], sobel_x))
```

```text
weight shape (filters, in_channels, kH, kW): (8, 3, 3, 3)
bias shape: (8,)
parameters: 224
default init range: +/- 0.1925
actual weight range: -0.1920 to 0.1913
feature maps shape: (1, 8, 30, 30)
filter 0 is now a Sobel x filter on every channel: True
```

### 7.2 Code explanation

- out_channels=8 means this layer learns eight separate filters. Each one has shape (3, 3, 3) because it spans all three input channels.
- The layer has 8 times 27 weights plus 8 biases which is 224 parameters.
- PyTorch starts the weights uniformly within plus or minus 1 divided by the square root of the fan in. With 27 inputs per filter that bound is 0.1925 which matches the printed range.
- Each of the 8 filters produces one 30 by 30 feature map from the 32 by 32 input.
- Inside torch.no_grad you can overwrite a filter by hand. Here filter 0 becomes a Sobel x detector on every channel. This is how pretrained weights or hand designed filters are loaded.

### 7.3 Best coding practices

- Choose the number of filters based on task complexity and increase it in deeper layers.
- Prefer stacks of 3 by 3 filters over single large filters.
- Use 1 by 1 filters when you only need to change the number of channels cheaply.
- Visualise first layer filters occasionally during development as a sanity check that they are learning smooth meaningful patterns and not noise.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch exposes filter values through the weight and bias attributes of nn.Conv2d with weight shape (out_channels, in_channels, kH, kW).
- Keras exposes them through the kernel of a Conv2D layer with shape (kH, kW, in_channels, out_channels) which is a different order.
- torch.nn.init provides other initialisers such as kaiming_normal_ when you want to change the default starting values.

### 8.2 Frameworks

Every major deep learning framework handles filter initialisation and training and saving automatically inside its convolution layer. Pretrained models from torchvision and Hugging Face ship with learned filters that you can reuse through transfer learning.

### 8.3 Tools

Matplotlib can show each 3 by 3 or 7 by 7 filter as a tiny image. Tools that plot feature maps for a chosen input show what each filter responds to which is often more informative than the raw filter values.

### 8.4 When to use each

Use 3 by 3 filters as the default. Use a larger 7 by 7 filter only for the very first layer when you want to see a wider area of raw pixels quickly. Use 1 by 1 filters to mix or reduce channels. Use more filters when the task needs a wider variety of patterns and you have the compute for it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Filters are learned automatically adapting to whatever patterns are most useful for the task.
- Using many filters per layer captures a diverse set of patterns simultaneously.

### 9.2 Drawbacks

- More filters increase parameter count and computational cost.
- Choosing the right number of filters per layer requires experimentation.
- Learned filters in deeper layers are hard to interpret directly from their values.

### 9.3 Trade-offs

More filters per layer capture richer patterns but cost more compute and memory requiring a balance based on task complexity and available resources.

### 9.4 Common mistakes

- Using too few filters which limits the variety of patterns a layer can detect.
- Using far more filters than necessary which wastes compute without meaningfully improving performance.
- Setting in_channels of a layer to a value that does not match the previous layer's out_channels.
- Reading Keras kernel weights with the PyTorch axis order or the reverse when porting a model.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice increases the number of filters in deeper layers because deeper layers combine simple patterns into many more complex ones. Doubling the filters whenever the spatial size halves is the common rule.

### 10.2 Optimization techniques

Start with filter counts from well known architectures such as ResNet which are covered in a later module. Then scale the counts up or down together with a single width multiplier to fit your accuracy and speed needs.

### 10.3 Performance recommendations

Balance filter count against compute budget. Doubling the filters in a layer doubles its cost and the next layer's cost so trim counts first in the layers that run on the largest feature maps.

---

## 11. Real Company Usage

### 11.1 AlexNet

The 2012 AlexNet paper famously visualised its 96 first layer filters. Most of them had become oriented edge detectors and colour blob detectors purely through training.

### 11.2 VGG

The VGG networks from Oxford in 2014 showed that stacking many 3 by 3 filters works better than using fewer large filters. That idea is now the default in most CNNs.

### 11.3 GoogLeNet

GoogLeNet from Google in 2014 used 1 by 1 filters to shrink the number of channels before expensive 3 by 3 and 5 by 5 filters. This cut its compute sharply while keeping accuracy high.

### 11.4 MobileNet

MobileNet from Google uses a width multiplier to scale the number of filters in every layer. This gives a family of models that trade accuracy for speed on mobile phones.

### 11.5 Production architecture

Production vision architectures fix the kernel size and filter count at every layer before training. Teams usually start from a published architecture and scale its widths to fit the latency target of the device that will run it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small convolutional network on a dataset such as MNIST and visualise the patterns its learned first layer filters detect.

### 12.2 Step-by-step implementation

1. Build a small convolutional network with a handful of filters in its first layer.
2. Train it on a small image classification dataset.
3. Visualize the learned filter values as small images.
4. Discuss what visual patterns like edges the filters appear to have learned.

### 12.3 Production-ready approach

A production-ready approach chooses filter counts based on established architecture patterns covered in a later module tuned to the specific task's complexity.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is a mismatch between one layer's out_channels and the next layer's in_channels. PyTorch then raises an error saying the weight expected a different number of input channels. Another is using too few filters for a complex task which limits what the network can represent.

### 13.2 Debugging techniques

If a model underperforms on a visually complex task try increasing the number of filters in its convolutional layers. If first layer filters still look like random noise after training then check the learning rate and the input normalisation.

### 13.3 Monitoring

Monitor parameter count and compute cost as filter counts change to keep the model within budget.

### 13.4 Logging

Log the number of filters used at each layer alongside model performance for easier architecture comparison.

### 13.5 Security

Filters and kernels themselves have no special security risk. Learned filters are part of the model weights though and can leak details of private training images in rare cases so protect model files like any other sensitive asset.

### 13.6 Cost optimization

Choosing an efficient number of filters avoids unnecessary compute cost while still capturing the patterns needed for good performance.

---

## 14. Summary

### 14.1 Key takeaways

- A filter is a small grid of learnable values used in one convolution operation.
- A filter spans all input channels and has out_channels times (in_channels times K times K plus 1) parameters in a layer.
- Different filters learn to detect different visual patterns starting from random values.
- A convolution layer typically uses many filters at once producing many feature maps.

### 14.2 Important points to remember

- Filters are the learnable parameters of a convolutional layer analogous to weights in a fully connected layer.
- More filters capture more patterns but cost more compute.
- The next lesson covers padding handling what happens at the image edges during convolution.

### 14.3 Quick revision

Filters also called kernels are the learnable values inside the convolution operation with different filters learning to detect different visual patterns. The next lesson covers padding that handles what happens at the image edges during this sliding operation.

