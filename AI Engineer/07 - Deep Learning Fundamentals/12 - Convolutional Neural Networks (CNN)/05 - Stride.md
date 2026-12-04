# Stride

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/stride

The previous lesson covered padding controlling output size by adding a border around the image. Stride controls output size in a different way by changing how far the filter steps between positions.

![A filter jumping forward by the stride amount from one position to the next](../images/stride/1785843388895-290938532.png)

*This is exactly what stride is: how far the filter jumps between each application across the image.*

---

## 1. Introduction

### 1.1 What is it?

Stride is the number of pixels a filter moves between each sliding position during convolution. It is written as s.

With s = 1 the filter visits every position. With s = 2 it jumps two pixels to the right each time and two rows down at the end of each row. So it visits roughly every second position in both directions and does about a quarter of the work.

### 1.2 Why does it exist?

Stride exists to control both the output size and the amount of computation letting a filter skip positions to cover the image more quickly with a smaller output.

### 1.3 Why should you learn it?

Stride is a commonly tuned setting in convolutional architectures often used to reduce spatial size efficiently as part of the overall network design.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of checking a long wall for cracks. You can stop at every step and look at the patch in front of you or you can stop at every second step. The second way finishes faster and gives you a shorter report but a crack that sits exactly between two stops is easy to miss. Stride controls this same trade off for how a filter moves across an image.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to reduce the spatial size of feature maps as they move deeper into a network without adding a separate operation. Stride solves this by building size reduction directly into the convolution operation itself.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without stride every convolution would need to move one pixel at a time missing an efficient way to both reduce output size and computation together.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Stride (s) | The number of pixels a filter moves between sliding positions |
| Downsampling | Reducing the spatial size of an image or feature map |
| Output size | The width and height of the result produced by a convolution layer |
| Strided convolution | A convolution with s greater than 1 that extracts features and downsamples in one step |
| Floor | Rounding down to a whole number. Used when the filter does not fit a final time |

### 3.2 Fundamental principles

A stride of one moves the filter one pixel at a time covering every possible position. A stride of two skips every other position. It covers the image faster but produces a smaller output.

![A stride of one moving the filter one pixel at a time a stride of two skipping every other pixel and different step sizes giving different output](../images/stride/1785765347645-527186357.png)

*This step size directly determines how much the output shrinks compared to the input.*

The full output size formula for input n and kernel k with padding p and stride s is floor((n + 2p − k) / s) + 1. The floor matters. If the last step does not fit the filter simply stops and the leftover rows or columns are never used.

| Input n | Kernel k | Padding p | Stride s | Output size |
|---|---|---|---|---|
| 16 | 3 | 1 | 1 | floor(15 / 1) + 1 = 16 |
| 16 | 3 | 1 | 2 | floor(15 / 2) + 1 = 8 |
| 8 | 3 | 0 | 2 | floor(5 / 2) + 1 = 3 |
| 224 | 7 | 3 | 2 | floor(223 / 2) + 1 = 112 |
| 224 | 16 | 0 | 16 | floor(208 / 16) + 1 = 14 |

The third row shows the floor in action. On an 8 × 8 input the windows start at columns 0 and 2 and 4. A fourth window would need columns 6 to 8 but column 8 does not exist so the last column of the input is ignored.

### 3.3 Important components

- Stride value typically one or two controlling how far the filter moves each step.
- Output size which roughly divides by s in each direction as stride increases.
- Computational cost which drops by about s × s for a 2D convolution since fewer output positions are calculated.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a stride value such as one for full coverage or two for downsampling.
> - Place the filter at the starting position and calculate the convolution as usual.
> - Move the filter by the stride amount rather than just one pixel to the next position.
> - Repeat until the filter has covered the entire image at this step size.

### 4.2 Internal processing

Internally stride only changes how the sliding position index increments. Output position i reads the input window starting at i × s instead of i. Everything inside each window is computed exactly as in the convolution lesson.

A useful way to see it is that a stride 2 output equals the stride 1 output with every second row and column thrown away. Real libraries never compute the thrown away values which is where the saving comes from.

### 4.3 Data flow

The image and filter flow into the convolution calculation at each stride-determined position producing a smaller output as stride increases.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A larger stride means fewer sliding positions that naturally shrinks the output size achieving a kind of built-in downsampling.

![A larger stride meaning fewer sliding positions this naturally shrinking the output size and achieving a kind of built-in downsampling](../images/stride/1785765349070-333890362.png)

*This built-in downsampling effect is exactly why stride is often used as an alternative or complement to pooling covered in the next lesson.*

### 5.2 Component interaction

- Stride works alongside padding covered in the previous lesson together determining output size precisely.
- Pooling covered in the next lesson offers a separate dedicated way to achieve similar downsampling effects.
- Receptive field covered in a later lesson grows faster with larger stride values.

### 5.3 Scalability considerations

Larger stride values reduce both output size and computational cost making them useful for controlling resource usage in deep architectures.

### 5.4 Where it fits in production

Production convolutional architectures commonly use a stride of two at certain layers specifically to reduce spatial size efficiently.

---

## 6. Examples

### 6.1 Beginner example

This example uses a 3 × 3 filter of ones so each output is just the sum of a window. It shows that the stride 2 output is the stride 1 output sampled at every second position.

```python
import torch
import torch.nn.functional as F

image = torch.arange(25.0).reshape(1, 1, 5, 5)
kernel = torch.ones(1, 1, 3, 3)

out1 = F.conv2d(image, kernel, stride=1)
out2 = F.conv2d(image, kernel, stride=2)

print("stride 1:", tuple(out1.shape))
print(out1[0, 0])
print("stride 2:", tuple(out2.shape))
print(out2[0, 0])
print("same as every second value:", torch.equal(out2, out1[..., ::2, ::2]))

```

```text
stride 1: (1, 1, 3, 3)
tensor([[ 54.,  63.,  72.],
        [ 99., 108., 117.],
        [144., 153., 162.]])
stride 2: (1, 1, 2, 2)
tensor([[ 54.,  72.],
        [144., 162.]])
same as every second value: True
```

### 6.2 Intermediate example

Here a small network halves the size three times with stride 2. It also counts the multiply operations of one layer at stride 1 and stride 2 to show the cost saving.

```python
import torch
import torch.nn as nn

model = nn.Sequential(
    nn.Conv2d(3, 16, kernel_size=3, stride=2, padding=1),
    nn.ReLU(),
    nn.Conv2d(16, 32, kernel_size=3, stride=2, padding=1),
    nn.ReLU(),
    nn.Conv2d(32, 64, kernel_size=3, stride=2, padding=1),
)

x = torch.rand(1, 3, 64, 64)
for layer in model:
    x = layer(x)
    if isinstance(layer, nn.Conv2d):
        print("after stride 2 conv:", tuple(x.shape))

def multiplies(out_size, in_ch, out_ch, k):
    return out_size * out_size * out_ch * in_ch * k * k

print("stride 1 layer:", multiplies(64, 3, 16, 3))
print("stride 2 layer:", multiplies(32, 3, 16, 3))

```

```text
after stride 2 conv: (1, 16, 32, 32)
after stride 2 conv: (1, 32, 16, 16)
after stride 2 conv: (1, 64, 8, 8)
stride 1 layer: 1769472
stride 2 layer: 442368
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Vision Transformer from Google Research cuts an image into 16 × 16 patches with a single Conv2d whose kernel size and stride are both 16. A 224 × 224 image becomes a 14 × 14 grid of patch features in one step. ResNet uses stride 2 in its first 7 × 7 layer and again at the start of each later stage.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example comparing stride values with PyTorch. It includes an odd input size so you can see the floor in the formula.

```python
import torch
import torch.nn as nn

image = torch.rand(1, 1, 16, 16)
odd_image = torch.rand(1, 1, 15, 15)

conv_stride1 = nn.Conv2d(1, 1, kernel_size=3, stride=1, padding=1)
conv_stride2 = nn.Conv2d(1, 1, kernel_size=3, stride=2, padding=1)

print("Stride 1 output shape:", conv_stride1(image).shape)
print("Stride 2 output shape:", conv_stride2(image).shape)
print("Stride 2 on 15 x 15:", conv_stride2(odd_image).shape)

```

```text
Stride 1 output shape: torch.Size([1, 1, 16, 16])
Stride 2 output shape: torch.Size([1, 1, 8, 8])
Stride 2 on 15 x 15: torch.Size([1, 1, 8, 8])
```

### 7.2 Code explanation

- stride=1 with padding=1 keeps the output at 16 × 16 since floor(15 / 1) + 1 = 16.
- stride=2 halves it to 8 × 8 since floor(15 / 2) + 1 = 8.
- A 15 × 15 input also gives 8 × 8 since floor(14 / 2) + 1 = 8. Two different input sizes can map to the same output size which matters later when you try to upsample back.

### 7.3 Best coding practices

- Use a stride of one when preserving spatial resolution matters most.
- Use a larger stride when downsampling is intentional considering it as an alternative to pooling covered in the next lesson.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing a stride parameter on nn.Conv2d that takes an integer or a (height, width) tuple. Note that padding='same' is not allowed when stride is more than 1.
- TensorFlow and Keras providing an equivalent strides parameter on their Conv2D layer.

### 8.2 Frameworks

Every major deep learning framework provides straightforward stride configuration directly as part of its convolution layer.

### 8.3 Tools

torchinfo prints the output shape of every layer from one dummy input. Writing the formula into a tiny helper function and checking it against a real forward pass is just as effective.

### 8.4 When to use each

Use stride of one for most convolution layers reserving a larger stride for specific points where deliberate downsampling is wanted.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides an efficient built-in way to reduce spatial size and computation.
- Combines downsampling directly with the convolution operation avoiding a separate step.

### 9.2 Drawbacks

- A larger stride can skip over fine details since fewer positions are examined.
- Strided downsampling can cause aliasing. A one pixel shift of the input can change the output noticeably. Zhang (2019) showed that blurring before striding makes CNNs more stable to such shifts.
- Choosing the right stride value requires understanding its effect on output size at every layer.

### 9.3 Trade-offs

A larger stride reduces compute and output size but risks missing finer details a trade-off that must be balanced based on the task's need for spatial precision.

### 9.4 Common mistakes

- Not accounting for stride when calculating expected output sizes leading to shape mismatches.
- Using a large stride throughout an entire network unnecessarily losing fine spatial detail.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses a stride of one for most layers applying a stride of two at specific points to control spatial size deliberately.

### 10.2 Optimization techniques

Calculate expected output shapes carefully whenever stride is combined with padding covered in the previous lesson across multiple layers.

### 10.3 Performance recommendations

Use strided convolutions as an efficient alternative to pooling covered in the next lesson when downsampling and feature extraction can happen together.

---

## 11. Real Company Usage

### 11.1 Vision Transformer from Google Research

ViT (2020) turns an image into tokens with a convolution whose kernel and stride are both 16. Because the stride equals the kernel size the patches do not overlap.

### 11.2 ResNet from Microsoft Research

ResNet (2015) uses a 7 × 7 stride 2 convolution as its first layer followed by a stride 2 max pool. After that a stride 2 convolution at the start of each of its last three stages halves height and width while the number of channels doubles.

### 11.3 The All Convolutional Net

Springenberg and others (2014) showed that max pooling layers can be replaced by convolutions with stride 2 without losing accuracy on benchmarks such as CIFAR-10. This idea is used widely today.

### 11.4 DCGAN

The DCGAN paper (2015) recommended strided convolutions instead of pooling in the discriminator so the network learns its own downsampling.

### 11.5 MobileNetV2 from Google

MobileNetV2 (2018) uses stride 2 convolutions instead of pooling layers for downsampling which suits phones where every operation costs battery.

### 11.6 Production architecture

Most production CNNs keep stride 1 inside blocks and use stride 2 at a handful of planned points. A typical image classifier goes from 224 × 224 to 7 × 7 through five such halvings.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small convolutional network using strided convolutions to progressively downsample an image and track the output size at each layer.

### 12.2 Step-by-step implementation

1. Build a stack of three convolution layers each with a stride of two.
2. Pass a sample image through and record the output size after each layer.
3. Calculate the expected output size manually and compare it against the actual result.
4. Discuss how quickly the spatial size shrinks across the stack.

```python
import torch
import torch.nn as nn

def expected(n, k, p, s):
    return (n + 2 * p - k) // s + 1

x = torch.rand(1, 1, 100, 100)
n = 100
for i in range(3):
    x = nn.Conv2d(1, 1, kernel_size=3, stride=2, padding=0)(x)
    n = expected(n, 3, 0, 2)
    print(f"layer {i + 1}: actual {x.shape[-1]} expected {n}")

```

```text
layer 1: actual 49 expected 49
layer 2: actual 24 expected 24
layer 3: actual 11 expected 11
```

### 12.3 Production-ready approach

A production-ready approach uses stride deliberately at specific layers to control spatial size verifying expected output shapes throughout the architecture.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting to account for stride when calculating expected output shapes leading to shape mismatch errors later in the network.

### 13.2 Debugging techniques

If output shapes do not match expectations recalculate them accounting for both stride and padding covered in the previous lesson together.

### 13.3 Monitoring

Monitor output shapes at each layer during architecture development to catch stride-related sizing issues early.

### 13.4 Logging

Log the stride setting and resulting output shape for each convolutional layer when debugging architecture issues.

### 13.5 Security

Stride has no security role of its own. Very large strides do throw away input pixels entirely so a tiny change placed in the skipped positions has no effect on that layer. Keep this in mind when reasoning about what a model can and cannot see.

### 13.6 Cost optimization

A larger stride directly reduces computational cost by processing fewer sliding positions that can meaningfully speed up training and inference.

---

## 14. Summary

### 14.1 Key takeaways

- Stride is the number of pixels a filter moves between sliding positions.
- A larger stride reduces output size and computational cost.
- Output size is floor((n + 2p − k) / s) + 1 so input size and kernel size and padding and stride together decide it.

### 14.2 Important points to remember

- A stride of one preserves spatial resolution while larger strides downsample.
- Always account for stride when calculating expected output shapes.
- The next lesson covers pooling a separate dedicated operation for shrinking size.

### 14.3 Quick revision

Stride controls how far a filter moves between positions. Output size is floor((n + 2p − k) / s) + 1 so stride 2 roughly halves height and width and cuts compute by about four times. The next lesson covers pooling a separate dedicated operation that also reduces spatial size and is often used alongside convolution.

