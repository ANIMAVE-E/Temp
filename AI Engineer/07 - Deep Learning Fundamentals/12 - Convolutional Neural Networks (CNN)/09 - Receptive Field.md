# Receptive Field

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/receptive-field

The previous lesson covered max and average pooling two ways to summarize a small local patch. Receptive field describes how large an area of the original image that patch or any single feature value actually represents.

![A region of the original input that influences one output unit defining that unit's receptive field](../images/receptive-field/1785843395142-276802499.png)

*This is exactly what a receptive field is: the specific region of the original input that a given output unit actually depends on.*

---

## 1. Introduction

### 1.1 What is it?

Receptive field is the size of the region in the original input image that a single value in a feature map actually depends on. Pixels outside this region cannot change that value at all.

A value produced by one 3 × 3 convolution depends on a 3 × 3 patch of the image. A value from a second 3 × 3 convolution on top of it depends on a 5 × 5 patch since each of its nine inputs already looked at its own 3 × 3 patch and neighbouring patches overlap.

### 1.2 Why does it exist?

Receptive field exists as a concept because each convolution and pooling operation covered in earlier lessons only looks at a small local area so understanding how this area grows across layers explains what a network can actually see.

### 1.3 Why should you learn it?

Receptive field explains why deeper convolutional layers can recognize larger more complex patterns even though each individual layer only examines a small local neighborhood.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a district collector who reads reports from block officers and each block officer reads reports from a few village officers. Each village officer sees only their own village yet the collector's picture covers the whole district. Every level up covers a wider area even though each person reads only a handful of reports. Receptive field describes this same widening as information passes through more layers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants their network to recognize a large object that spans a big part of the image but their filters only look at small three by three patches. Understanding receptive field explains how stacking layers lets the network still see this larger area.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding receptive field it would be unclear how a network built from small local operations could ever recognize patterns larger than a single filter's size.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Receptive field (r) | The region of the input image that a feature value depends on. Usually given as a side length in pixels |
| Jump (j) | How many input pixels apart two neighbouring values of a layer are. It is the product of all strides so far |
| Effective receptive field | The smaller central part of the receptive field that actually has a strong influence on the value |
| Dilation | Spacing out the taps of a filter so it covers a wider area with the same number of weights |
| Network depth | The number of layers that directly affects how large the receptive field grows |

### 3.2 Fundamental principles

Layer one sees only a tiny patch of the original image set by its filter size. Layer two sees a larger patch since its inputs already summarize patches from layer one. Deeper layers see an even larger area of the image.

![Layer one seeing only a tiny patch of the original image layer two indirectly seeing a slightly larger patch and deeper layers seeing an even larger area of the image](../images/receptive-field/1785765675592-909719684.png)

*This growing receptive field across depth is exactly why deep convolutional networks can recognize increasingly large and complex patterns.*

Start with r = 1 and j = 1 for the raw image. For each layer with kernel size k and stride s apply two updates in this order: r = r + (k − 1) × j and then j = j × s. Pooling layers count as layers here too.

| Layer | k | s | r after layer | j after layer |
|---|---|---|---|---|
| input | - | - | 1 | 1 |
| conv 3 × 3 | 3 | 1 | 1 + 2 × 1 = 3 | 1 |
| conv 3 × 3 | 3 | 1 | 3 + 2 × 1 = 5 | 1 |
| max pool 2 × 2 | 2 | 2 | 5 + 1 × 1 = 6 | 2 |
| conv 3 × 3 | 3 | 1 | 6 + 2 × 2 = 10 | 2 |
| conv 3 × 3 | 3 | 1 | 10 + 2 × 2 = 14 | 2 |

Notice that after the pooling layer each 3 × 3 convolution adds 4 pixels instead of 2. Downsampling makes every later layer grow the receptive field faster.

### 3.3 Important components

- Filter size covered in an earlier lesson directly determining the receptive field growth at each layer.
- Stride covered in an earlier lesson that also affects how quickly the receptive field grows.
- Network depth the number of stacked layers the primary driver of overall receptive field size.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with the first layer's receptive field equal to its filter size.
> - For each subsequent layer calculate how much the receptive field grows based on that layer's filter size and stride.
> - Accumulate this growth across all layers up to the point of interest.
> - The final result gives the receptive field size for a feature value at that depth in the network.

### 4.2 Internal processing

The formula adds (k − 1) × j for every layer so kernel size adds to the receptive field while stride multiplies how much every later layer adds. Padding does not change the receptive field size. It only changes where the field sits relative to the image border.

Stacking small filters is efficient. Three stacked 3 × 3 convolutions reach a 7 × 7 receptive field with 3 × 9 = 27 weights per input and output channel pair. A single 7 × 7 convolution needs 49 and has only one non linearity instead of three.

### 4.3 Data flow

Information from a growing region of the original image flows indirectly through successive convolution and pooling operations covered in earlier lessons before reaching a feature value deep in the network.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A small receptive field is good for fine local details like edges. A large receptive field is good for broader shapes and context. Different layers naturally specialize in different scales.

![A small receptive field being good for fine local details like edges a large receptive field being good for broader shapes and context and different layers naturally specializing in different scales](../images/receptive-field/1785765677150-746039098.png)

*This natural specialization by depth is a key reason convolutional networks build up understanding progressively from simple edges to complex objects.*

### 5.2 Component interaction

- Receptive field grows based on filter size and stride both covered in earlier lessons of this module.
- Feature maps covered in the next lesson are made up of many individual values each with its own receptive field.
- CNN architectures covered in the next module are often designed with specific receptive field sizes in mind for their target task.

### 5.3 Scalability considerations

Receptive field grows only linearly with depth when stride is 1. Networks grow it faster with downsampling or larger kernels or dilated convolutions which space out the filter taps so a 3 × 3 filter with dilation 2 covers a 5 × 5 area using only 9 weights.

### 5.4 Where it fits in production

Production architecture design considers receptive field carefully ensuring the network can see enough context for the target objects or patterns in the task.

---

## 6. Examples

### 6.1 Beginner example

This example turns the update rules into a small function and applies it to two stacks: five 3 × 3 convolutions with stride 1 and the same five with a 2 × 2 pool after the second one.

```python
def receptive_field(layers):
    r, j = 1, 1
    for k, s in layers:
        r += (k - 1) * j
        j *= s
    return r

plain = [(3, 1)] * 5
with_pool = [(3, 1), (3, 1), (2, 2), (3, 1), (3, 1), (3, 1)]

print("five 3x3 convs:", receptive_field(plain))
print("with a 2x2 pool after conv 2:", receptive_field(with_pool))

```

```text
five 3x3 convs: 11
with a 2x2 pool after conv 2: 18
```

### 6.2 Intermediate example

The formula can be checked with backpropagation. Take one output value in the middle of the final feature map and compute its gradient with respect to the input image. Every pixel with a non zero gradient lies inside its receptive field. Filters are set to positive values so no gradient cancels by chance. The check uses average pooling because max pooling sends gradient only to the winning pixel of each window which can make the traced region look smaller than it is. Both pooling types have the same receptive field.

```python
import torch
import torch.nn as nn

model = nn.Sequential(
    nn.Conv2d(1, 1, 3, padding=1),
    nn.Conv2d(1, 1, 3, padding=1),
    nn.AvgPool2d(2),
    nn.Conv2d(1, 1, 3, padding=1),
)
for m in model:
    if isinstance(m, nn.Conv2d):
        nn.init.constant_(m.weight, 0.1)
        nn.init.zeros_(m.bias)

x = torch.rand(1, 1, 32, 32, requires_grad=True)
out = model(x)
out[0, 0, 8, 8].backward()

rows = x.grad[0, 0].abs().sum(dim=1).nonzero()
cols = x.grad[0, 0].abs().sum(dim=0).nonzero()
print("output map:", tuple(out.shape))
print("rows influenced:", rows.min().item(), "to", rows.max().item())
print("cols influenced:", cols.min().item(), "to", cols.max().item())
print("receptive field:", rows.max().item() - rows.min().item() + 1)

```

```text
output map: (1, 1, 16, 16)
rows influenced: 12 to 21
cols influenced: 12 to 21
receptive field: 10
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepLab from Google uses dilated (atrous) convolutions in its segmentation models. They enlarge the receptive field so each pixel prediction sees more context without extra pooling that would lower the output resolution.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example calculating receptive field growth across layers with plain Python.

```python
layers = [
    {"kernel_size": 3, "stride": 1},
    {"kernel_size": 3, "stride": 1},
    {"kernel_size": 3, "stride": 2},
]

receptive_field = 1
jump = 1
for layer in layers:
    receptive_field += (layer["kernel_size"] - 1) * jump
    jump *= layer["stride"]
    print(f"k={layer['kernel_size']} s={layer['stride']} -> receptive field {receptive_field} jump {jump}")

print("Final receptive field size:", receptive_field)

```

```text
k=3 s=1 -> receptive field 3 jump 1
k=3 s=1 -> receptive field 5 jump 1
k=3 s=2 -> receptive field 7 jump 2
Final receptive field size: 7
```

### 7.2 Code explanation

- receptive_field starts at 1 because a raw pixel depends only on itself. Each layer adds (kernel_size − 1) × jump.
- jump tracks how many input pixels apart two neighbouring values are at the current layer. It is multiplied by each stride.
- The third layer has stride 2 but its own growth still uses the jump from before it. Its stride only speeds up the layers that come after it. That is why the result is 7 and not 9.

### 7.3 Best coding practices

- Calculate receptive field size when designing a new architecture to confirm it can see enough context for the target task.
- Check the formula with the gradient method from section 6.2 whenever the architecture has branches or skip connections where hand calculation gets messy.
- Use dilated convolutions or larger kernels when a larger receptive field is needed without adding many more layers or losing resolution.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The receptive_field library published with the Distill article Computing Receptive Fields of Convolutional Neural Networks by Google researchers (2019) which computes receptive fields for TensorFlow graphs.
- PyTorch autograd which lets you measure a receptive field directly with the gradient method shown in section 6.2.

### 8.2 Frameworks

Most deep learning frameworks do not calculate receptive field automatically requiring manual calculation or a dedicated utility.

### 8.3 Tools

For any framework a short script with the r and j update rules is often all you need. For complex graphs the gradient check is more reliable than a calculator because it measures the real network.

### 8.4 When to use each

Calculate receptive field explicitly when designing an architecture for a task where object or pattern size relative to the image matters significantly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Explains how deep networks can recognize patterns larger than any single filter.
- Provides a concrete way to reason about what a network at a given depth can actually see.

### 9.2 Drawbacks

- The theoretical receptive field is larger than the area that really matters. Luo and others (2016) showed the effective receptive field has a roughly Gaussian shape and covers only a fraction of the theoretical one.
- Calculating receptive field manually for architectures with branches and skip connections can be tedious.

### 9.3 Trade-offs

A larger receptive field achieved through more layers or larger filters generally requires more compute requiring a balance based on how much context the task actually needs.

### 9.4 Common mistakes

- Designing a network with too small a receptive field for the target object size in the task.
- Confusing theoretical receptive field with effective receptive field that is often meaningfully smaller in practice.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice calculates or estimates receptive field size when designing architectures for tasks involving objects of specific known sizes.

### 10.2 Optimization techniques

Use pooling or strided convolutions both covered in earlier lessons to grow the receptive field more quickly without adding excessive depth.

### 10.3 Performance recommendations

Match receptive field size to the scale of patterns relevant to the task avoiding both too small and unnecessarily large receptive fields.

---

## 11. Real Company Usage

### 11.1 VGG

The VGG paper (Oxford 2014) argued that a stack of three 3 × 3 convolutions has the same 7 × 7 receptive field as one 7 × 7 layer while using fewer weights and adding more non linearity. This reasoning shaped most CNNs that followed.

### 11.2 DeepLab from Google

DeepLab segmentation models use atrous (dilated) convolutions and atrous spatial pyramid pooling to see context at several scales while keeping feature maps large.

### 11.3 WaveNet from DeepMind

WaveNet (2016) generates audio with stacks of dilated causal convolutions whose dilation doubles each layer. The receptive field grows exponentially with depth so it covers thousands of audio samples with few layers.

### 11.4 Effective receptive field research

Luo and others at the University of Toronto (NeurIPS 2016) measured effective receptive fields and found that only a central region strongly influences each output. Training enlarges it somewhat.

### 11.5 Large kernel CNNs

ConvNeXt from Meta AI (2022) moved to 7 × 7 depthwise kernels and RepLKNet (2022) went up to 31 × 31. Both aim to give CNNs the large effective receptive field that vision transformers get from attention.

### 11.6 Production architecture

Object detectors predict small objects from early high resolution feature maps with small receptive fields and large objects from deeper maps with large receptive fields. Feature Pyramid Networks are built around this idea.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate the receptive field size for a small convolutional network and confirm it visually by tracing back which pixels influence a specific feature value.

### 12.2 Step-by-step implementation

1. Define a small stack of convolution and pooling layers with known filter sizes and strides.
2. Calculate the theoretical receptive field size at the final layer.
3. Trace back which original pixels influence a chosen output value using the gradient method from section 6.2.
4. Compare the traced region against the calculated receptive field size.
5. Plot x.grad as an image with matplotlib to see the effective receptive field. The centre is much brighter than the edges.

### 12.3 Production-ready approach

A production-ready approach calculates receptive field size during architecture design ensuring it matches the expected scale of patterns in the target task.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is designing a network with too small a receptive field causing it to struggle recognizing larger objects or patterns in the task.

### 13.2 Debugging techniques

If a model struggles specifically with larger objects or patterns check whether the network's receptive field is large enough to capture them.

### 13.3 Monitoring

Monitor performance separately across different object or pattern sizes to detect receptive field limitations.

### 13.4 Logging

Log calculated receptive field size alongside architecture configuration when documenting a new model design.

### 13.5 Security

Receptive field matters for adversarial patches. A small printed patch can only change outputs whose receptive field covers it so deep layers with large receptive fields are the ones such patches attack. There are no other security concerns specific to this concept.

### 13.6 Cost optimization

Achieving a needed receptive field efficiently through pooling or strided convolutions rather than excessive depth can meaningfully reduce compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Receptive field is the region of the original image that a feature value actually depends on.
- It grows across layers explaining how deep networks recognize increasingly large patterns.
- Filter size stride and network depth all influence how quickly it grows.

### 14.2 Important points to remember

- Deeper layers have larger receptive fields capturing broader context.
- The effective receptive field is often smaller than the theoretical maximum.
- The next lesson covers feature maps the full grid of values that receptive field applies to.

### 14.3 Quick revision

Receptive field is the area of the original image a feature value depends on. Update it layer by layer with r = r + (k − 1) × j and then j = j × s. Downsampling and dilation make it grow faster and the effective receptive field is smaller than the theoretical one. The next lesson covers feature maps the full grid of these values produced at every layer.

