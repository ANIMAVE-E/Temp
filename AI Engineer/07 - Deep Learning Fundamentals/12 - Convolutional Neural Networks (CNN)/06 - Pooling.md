# Pooling

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/pooling

The previous lesson covered stride that shrinks output size during the convolution operation itself. Pooling offers a separate dedicated operation specifically for shrinking size used widely alongside convolution.

![A feature map with its regions summarized down into a smaller down sampled feature map](../images/pooling/1785843390432-370911840.png)

*This is exactly what pooling does: it summarizes regions of a feature map into a smaller more compact representation.*

---

## 1. Introduction

### 1.1 What is it?

Pooling reduces the spatial size of a feature map by summarizing small patches into a single representative value.

The most common setting is a 2 × 2 window that moves with stride 2. Each non overlapping 2 × 2 block of four numbers becomes one number so height and width are halved and the number of values drops to a quarter. Pooling works on each channel separately so the channel count does not change.

### 1.2 Why does it exist?

Pooling exists to reduce computation and make a network less sensitive to small shifts in exactly where a pattern appears while keeping the most important information.

### 1.3 Why should you learn it?

Pooling is a standard building block in most convolutional architectures appearing alongside convolution layers throughout the rest of this module and later modules.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Summarizing a long detailed report into a short set of key bullet points keeps the most important information while discarding unnecessary detail. Pooling does something similar to a feature map summarizing small patches into their most important values.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's network is sensitive to a pattern shifting by just a pixel or two causing inconsistent predictions on very similar images. Pooling helps by summarizing small local regions making the network more tolerant of these small shifts.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without pooling convolutional networks would be more sensitive to exact pixel positions and would require more computation to process the same amount of visual information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pooling | Summarizing a small patch of a feature map into one representative value |
| Pooling window | The size of the small patch being summarized similar to a filter size |
| Pooling stride | How far the window moves each step. In PyTorch it defaults to the window size |
| Local translation invariance | Reduced sensitivity to shifts of a pixel or two inside a pooling window. Larger shifts still change the output |

### 3.2 Fundamental principles

Pooling takes a small patch of a feature map and summarizes it with one representative value. It then repeats this across the whole feature map producing a smaller output.

![A small patch of the feature map being summarized with one representative value and this being repeated across the whole feature map](../images/pooling/1785765435878-565287463.png)

*This patch-by-patch summarization is the general idea behind every pooling method covered in the upcoming lessons.*

The output size uses the same formula as convolution: floor((n + 2p − k) / s) + 1 where k is now the pooling window. A 2 × 2 window with stride 2 on a 32 × 32 map gives floor(30 / 2) + 1 = 16. Overlapping pooling such as a 3 × 3 window with stride 2 on 56 × 56 with padding 1 gives floor(55 / 2) + 1 = 28.

| Pooling rule | Value kept from a window | Covered in |
|---|---|---|
| Max pooling | The largest value | Next lesson |
| Average pooling | The mean of all values | The lesson after that |
| Global average pooling | The mean of the whole feature map per channel | Later in this module |

### 3.3 Important components

- The pooling window defining the size of the patch summarized at each step similar to a filter's kernel size.
- The summarization rule such as taking the maximum or average value covered in the next two lessons.
- Stride covered in the previous lesson also applies to pooling determining how the window moves across the feature map.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a pooling window size such as two by two.
> - Slide this window across the feature map similar to how a filter slides during convolution.
> - At each position summarize the values in the window using a chosen rule like maximum or average.
> - Repeat across the entire feature map producing a smaller output.

### 4.2 Internal processing

Internally pooling applies a fixed summarization rule with no learnable parameters to each window position. This is unlike the learnable filters used in convolution covered in an earlier lesson.

Pooling still takes part in backpropagation. Max pooling sends the gradient only to the position that held the maximum. Average pooling splits the gradient equally across all positions in the window.

### 4.3 Data flow

A feature map flows through the pooling window at each sliding position producing a smaller feature map that flows into the next layer of the network.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Convolution layers have learnable filters covered earlier in this module but pooling layers have no learnable parameters at all. This is a key difference between the two.

![Convolution layers having learnable filters covered earlier pooling layers having no learnable parameters at all and this being a key difference between the two](../images/pooling/1785765437284-882191262.png)

*This lack of learnable parameters is exactly why pooling is so computationally cheap compared to convolution.*

### 5.2 Component interaction

- Pooling is often used right after a convolution layer covered in an earlier lesson to reduce feature map size.
- Max pooling and average pooling covered in the next two lessons are the two most common specific pooling rules.
- Global average pooling covered in a later lesson is a special variant used near the end of a network.

### 5.3 Scalability considerations

Pooling scales very efficiently since it has no learnable parameters and only requires a simple summarization calculation at each window position.

### 5.4 Where it fits in production

Pooling appears throughout production convolutional architectures typically interspersed between convolution layers to progressively reduce spatial size.

---

## 6. Examples

### 6.1 Beginner example

This example pools a 4 × 4 map with a 2 × 2 window. Each output value comes from one quarter of the input. The top left block holds 1 and 3 and 5 and 6 so its max is 6 and its average is 15 / 4 = 3.75.

```python
import torch
import torch.nn.functional as F

fm = torch.tensor([[[[1.0, 3.0, 2.0, 0.0],
                     [5.0, 6.0, 1.0, 2.0],
                     [7.0, 2.0, 9.0, 4.0],
                     [0.0, 1.0, 3.0, 8.0]]]])

print("max:")
print(F.max_pool2d(fm, kernel_size=2)[0, 0])
print("average:")
print(F.avg_pool2d(fm, kernel_size=2)[0, 0])

```

```text
max:
tensor([[6., 2.],
        [7., 9.]])
average:
tensor([[3.7500, 1.2500],
        [2.5000, 6.0000]])
```

### 6.2 Intermediate example

Pooling itself has no weights but it changes the parameter count of the layers after it. Here the same network is built with and without pooling and the final Linear layer is sized to whatever comes out.

```python
import torch
import torch.nn as nn

def build(use_pool):
    layers = [nn.Conv2d(3, 16, 3, padding=1), nn.ReLU()]
    if use_pool:
        layers.append(nn.MaxPool2d(2))
    layers += [nn.Conv2d(16, 32, 3, padding=1), nn.ReLU()]
    if use_pool:
        layers.append(nn.MaxPool2d(2))
    features = nn.Sequential(*layers)
    size = features(torch.rand(1, 3, 32, 32)).numel()
    return nn.Sequential(features, nn.Flatten(), nn.Linear(size, 10)), size

for use_pool in (False, True):
    model, size = build(use_pool)
    params = sum(p.numel() for p in model.parameters())
    print(f"pooling={use_pool}: flattened size {size}, parameters {params}")

```

```text
pooling=False: flattened size 32768, parameters 332778
pooling=True: flattened size 2048, parameters 25578
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> VGG-16 has five 2 × 2 max pooling layers with stride 2. They take a 224 × 224 image down to 7 × 7 through 112 and 56 and 28 and 14. The convolution layers in between all keep their size so every reduction in the network comes from pooling.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying a pooling operation with PyTorch. It also checks that pooling adds no parameters and that each channel is pooled on its own.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
feature_map = torch.rand(1, 4, 8, 8)
pool = nn.MaxPool2d(kernel_size=2)

output = pool(feature_map)
print("Input shape:", feature_map.shape)
print("Output shape:", output.shape)
print("Stride used:", pool.stride)
print("Parameters:", sum(p.numel() for p in pool.parameters()))

channel_0_alone = pool(feature_map[:, :1])
print("Channel 0 pooled alone matches:", torch.equal(channel_0_alone, output[:, :1]))

```

```text
Input shape: torch.Size([1, 4, 8, 8])
Output shape: torch.Size([1, 4, 4, 4])
Stride used: 2
Parameters: 0
Channel 0 pooled alone matches: True
```

### 7.2 Code explanation

- nn.MaxPool2d(kernel_size=2) uses a 2 × 2 window. Its stride defaults to the kernel size so the windows do not overlap and 8 × 8 becomes 4 × 4.
- The number of channels stays 4 since pooling is applied independently within each channel. Pooling channel 0 on its own gives exactly the same result.
- The layer has zero parameters so it adds nothing to the model file size.

### 7.3 Best coding practices

- Use pooling to reduce spatial size progressively as a network gets deeper following common architecture patterns.
- Choose between max and average pooling covered in the next two lessons based on what the task needs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing MaxPool2d and AvgPool2d plus AdaptiveAvgPool2d and AdaptiveMaxPool2d which take the output size you want instead of a window size.
- TensorFlow and Keras providing MaxPooling2D and AveragePooling2D and GlobalAveragePooling2D with equivalent functionality.

### 8.2 Frameworks

Every major deep learning framework provides standard efficient pooling layer implementations.

### 8.3 Tools

torchinfo summary shows each pooling layer with its output shape and a parameter count of zero. It is a quick way to see where in a network the spatial size drops.

### 8.4 When to use each

Use pooling whenever progressive spatial size reduction is needed especially between groups of convolution layers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces computation and memory usage by shrinking feature map size.
- Provides some tolerance to small shifts in exactly where a pattern appears.

### 9.2 Drawbacks

- Discards some spatial detail that may matter for tasks requiring precise localization.
- Has no learnable parameters so it cannot adapt its summarization rule to the specific task.

### 9.3 Trade-offs

Pooling trades some spatial precision for reduced computation and a useful degree of tolerance to small shifts a trade-off well suited to many classification tasks.

### 9.4 Common mistakes

- Overusing pooling and discarding too much spatial detail for tasks that need it like precise object localization.
- Pooling a map whose size does not divide evenly. A 7 × 7 map with a 2 × 2 window gives 3 × 3 and the last row and column are dropped unless ceil_mode=True is set.
- Not considering strided convolution covered in the previous lesson as an alternative when a learnable downsampling step is preferred.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice places pooling layers between groups of convolution layers to progressively reduce spatial size through the network.

### 10.2 Optimization techniques

Balance the amount of pooling against how much spatial detail the specific task requires reducing pooling for detail-sensitive tasks.

### 10.3 Performance recommendations

Consider strided convolution as an alternative to pooling when a learnable downsampling operation may perform better for the task.

---

## 11. Real Company Usage

### 11.1 LeNet-5

LeNet-5 (LeCun and others 1998) used subsampling layers after each convolution which average 2 × 2 blocks. They are an early form of average pooling with a small trainable scale and bias added.

### 11.2 AlexNet

AlexNet (2012) used overlapping max pooling with a 3 × 3 window and stride 2. The paper reports this lowered error slightly compared with non overlapping 2 × 2 pooling.

### 11.3 VGG

VGG (Oxford 2014) put a 2 × 2 stride 2 max pool after each of its five blocks of convolutions. This is the classic conv conv pool pattern.

### 11.4 ResNet

ResNet from Microsoft Research uses just one 3 × 3 max pool after its first layer. All later downsampling is done by stride 2 convolutions and the network ends with global average pooling.

### 11.5 U-Net

U-Net (2015) uses 2 × 2 max pooling in its encoder to shrink the image four times. Skip connections then carry the lost spatial detail across to the decoder for pixel level segmentation.

### 11.6 Production architecture

Older production CNNs lean heavily on max pooling while newer ones such as ResNet and EfficientNet and ConvNeXt mostly use strided convolutions and keep a global average pool at the end.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small convolutional network with pooling layers and track how spatial size shrinks through the architecture.

### 12.2 Step-by-step implementation

1. Build a stack alternating convolution and pooling layers.
2. Pass a sample image through and record the output size after each layer.
3. Remove the pooling layers and compare the resulting output sizes.
4. Discuss how pooling affects both size and parameter count in the network.

```python
import torch
import torch.nn as nn

stack = nn.Sequential(
    nn.Conv2d(1, 8, 3, padding=1), nn.MaxPool2d(2),
    nn.Conv2d(8, 16, 3, padding=1), nn.MaxPool2d(2),
    nn.Conv2d(16, 32, 3, padding=1), nn.MaxPool2d(2),
)

x = torch.rand(1, 1, 64, 64)
for layer in stack:
    x = layer(x)
    print(type(layer).__name__, tuple(x.shape))

```

```text
Conv2d (1, 8, 64, 64)
MaxPool2d (1, 8, 32, 32)
Conv2d (1, 16, 32, 32)
MaxPool2d (1, 16, 16, 16)
Conv2d (1, 32, 16, 16)
MaxPool2d (1, 32, 8, 8)
```

### 12.3 Production-ready approach

A production-ready approach places pooling layers deliberately based on how much spatial detail the task can afford to lose at each stage.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is overusing pooling in a task that needs precise spatial detail like segmentation hurting performance unnecessarily.

### 13.2 Debugging techniques

If a model struggles with tasks needing fine spatial detail consider reducing the amount of pooling in the architecture.

### 13.3 Monitoring

Monitor output shapes at each layer to confirm pooling is reducing spatial size as expected.

### 13.4 Logging

Log pooling configuration alongside overall model architecture for easier comparison across experiments.

### 13.5 Security

Pooling has no security role of its own. Do not assume that the small shift tolerance from pooling makes a model robust to adversarial images. Carefully crafted pixel changes still fool CNNs that use pooling.

### 13.6 Cost optimization

Pooling directly reduces computation and memory needs in later layers since they operate on a smaller feature map.

---

## 14. Summary

### 14.1 Key takeaways

- Pooling summarizes small patches of a feature map into single representative values.
- It has no learnable parameters unlike convolution.
- It reduces computation and adds some tolerance to small shifts in pattern position.

### 14.2 Important points to remember

- Pooling and strided convolution covered in the previous lesson are two common ways to reduce spatial size.
- Overusing pooling can hurt tasks that need precise spatial detail.
- The next lesson covers max pooling the most common specific pooling method.

### 14.3 Quick revision

Pooling summarizes small patches of a feature map into single values per channel. A 2 × 2 window with stride 2 halves height and width with no learnable parameters. The next lesson covers max pooling the most common way to actually perform this summarization.

