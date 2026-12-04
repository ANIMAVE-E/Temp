# Feature Maps

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/feature-maps

The previous lesson covered receptive field how much of the image a single value represents. Feature maps are the full grid of those values taken together produced whenever a filter slides across an entire image.

![A filter applied across an image highlighting where a pattern occurs producing a feature map](../images/feature-maps/1785843396608-384104381.png)

*This is exactly what a feature map is: the result of applying one filter across an image showing where its pattern appears.*

---

## 1. Introduction

### 1.1 What is it?

A feature map is the full grid of output values produced when a single filter is applied across an entire image or previous feature map.

If the input has several channels such as the red green and blue channels of a photo the filter has the same number of channels. A 3 × 3 filter on an RGB image is really 3 × 3 × 3 = 27 weights. It looks at all channels together at each position and still produces one number there so one filter always gives one feature map.

### 1.2 Why does it exist?

Feature maps exist as the natural output of the convolution operation covered in an earlier lesson representing where and how strongly a specific pattern was detected across the image.

### 1.3 Why should you learn it?

Feature maps are the actual data that flows between layers in a convolutional network making them essential to understanding how information moves through the architecture.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A weather map that shows only rainfall across India gives one number per district for one kind of measurement. A separate map shows temperature and another shows wind. Each map is one feature map and stacking all of them gives the full picture for every district. A convolution layer produces this same kind of stack with one map per filter.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to understand what a specific filter in their network has actually learned to detect. Examining its feature map the output produced across a real image reveals exactly where and how strongly that pattern appears.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the concept of a feature map it would be unclear what actually flows between layers of a convolutional network or how to interpret what a specific filter has learned.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Feature map | The full grid of output values produced by applying one filter across an image |
| Activation | Another common name for the values within a feature map especially after the activation function such as ReLU |
| Depth or channels | How many separate feature maps a layer produces one per filter |
| Feature volume | All feature maps of a layer stacked together with shape channels × height × width |
| Forward hook | A PyTorch function attached to a layer that receives its output so you can save feature maps |

### 3.2 Fundamental principles

A filter slides across the whole image and every position produces one output value. All these values arranged in the same grid shape as the sliding positions form a feature map.

![A filter sliding across the whole image every position producing one output value and all these values together forming a feature map](../images/feature-maps/1785765752052-429005256.png)

*This grid of detection strengths is exactly what a single filter contributes to a convolutional layer's output.*

A layer with C_out filters produces C_out feature maps. In PyTorch a batch of them has shape (batch, channels, height, width). Each map has a fixed meaning: channel 5 always holds the response of filter 5 at every position.

| Layer | Output shape | Meaning |
|---|---|---|
| Input RGB image | 3 × 224 × 224 | 3 colour channels |
| Conv 64 filters 3 × 3 padding 1 | 64 × 224 × 224 | 64 feature maps each the size of the image |
| Max pool 2 × 2 | 64 × 112 × 112 | Same 64 maps at half the height and width |
| Conv 128 filters 3 × 3 padding 1 | 128 × 112 × 112 | 128 new maps built from all 64 previous maps |

Going deeper the maps usually get smaller in height and width but more numerous. Early maps respond to edges and colours while deeper maps respond to textures and parts and whole objects.

### 3.3 Important components

- The filter covered in an earlier lesson whose sliding output produces the feature map.
- Spatial dimensions the width and height of the feature map determined by padding and stride both covered in earlier lessons.
- Depth the number of feature maps produced by a layer one for each filter it uses.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Apply one filter across the entire image using the convolution operation covered in an earlier lesson.
> - Collect every output value into a grid matching the sliding positions.
> - This grid becomes the feature map for that specific filter.
> - Repeat for every filter in the layer producing a stack of feature maps.

### 4.2 Internal processing

Internally all feature maps of a layer are stored together as one tensor of shape (batch, channels, height, width). Each value in a map of the next layer is a weighted sum over a small window across all channels of the previous volume plus a bias.

During training these feature maps are kept in memory until the backward pass needs them. That is why activations rather than weights usually decide GPU memory use in CNN training.

### 4.3 Data flow

Feature maps produced by one layer flow directly into the next layer as its input exactly like the original image flowed into the very first layer.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multiple filters in one layer each produce their own feature map and these stack together into a deeper volume passed to the next layer.

![Multiple filters in one layer each producing its own feature map and these stacking together into a deeper volume](../images/feature-maps/1785765753546-787263660.png)

*This stacking is exactly how a convolutional layer with many filters covered in an earlier lesson produces a multi-channel output.*

### 5.2 Component interaction

- Feature maps are the direct output of filters covered in an earlier lesson applied through the convolution operation.
- Pooling covered in earlier lessons operates directly on feature maps to reduce their spatial size.
- Flattening covered in the next lesson converts a stack of feature maps into a flat list for later layers.

### 5.3 Scalability considerations

Feature map memory grows with batch size × channels × height × width. VGG-16's first layer alone produces 64 × 224 × 224 ≈ 3.2 million values per image or about 12.8 MB in 32 bit floats. Halving height and width cuts this by four so early downsampling saves a lot of memory.

### 5.4 Where it fits in production

Feature maps are the core data structure flowing through every layer of a production convolutional neural network.

---

## 6. Examples

### 6.1 Beginner example

This example builds a 6 × 6 image with a bright square and applies two hand made filters. One responds to vertical edges and the other to horizontal edges so you get two feature maps from one image.

```python
import torch
import torch.nn.functional as F

image = torch.zeros(1, 1, 6, 6)
image[..., 1:5, 1:5] = 1.0

filters = torch.tensor([
    [[[-1.0, 0.0, 1.0], [-1.0, 0.0, 1.0], [-1.0, 0.0, 1.0]]],
    [[[-1.0, -1.0, -1.0], [0.0, 0.0, 0.0], [1.0, 1.0, 1.0]]],
])

maps = F.conv2d(image, filters)
print("shape:", tuple(maps.shape))
print("vertical edge map:")
print(maps[0, 0])
print("horizontal edge map:")
print(maps[0, 1])

```

```text
shape: (1, 2, 4, 4)
vertical edge map:
tensor([[ 2.,  0.,  0., -2.],
        [ 3.,  0.,  0., -3.],
        [ 3.,  0.,  0., -3.],
        [ 2.,  0.,  0., -2.]])
horizontal edge map:
tensor([[ 2.,  3.,  3.,  2.],
        [ 0.,  0.,  0.,  0.],
        [ 0.,  0.,  0.,  0.],
        [-2., -3., -3., -2.]])
```

The vertical edge map is positive along the left side of the square where dark turns to bright and negative along the right side where bright turns to dark. It is zero inside the flat square. The horizontal map shows the same thing for the top and bottom edges. Each map answers one question about the whole image.

### 6.2 Intermediate example

In a real network feature maps live inside the model. A forward hook lets you capture them without changing the model. This example records the feature maps after every convolution and reports their shape and how many values are zero after ReLU.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(
    nn.Conv2d(3, 16, 3, padding=1), nn.ReLU(), nn.MaxPool2d(2),
    nn.Conv2d(16, 32, 3, padding=1), nn.ReLU(), nn.MaxPool2d(2),
    nn.Conv2d(32, 64, 3, padding=1), nn.ReLU(),
)

captured = {}

def save_output(name):
    def hook(module, inputs, output):
        captured[name] = output.detach()
    return hook

for i, layer in enumerate(model):
    if isinstance(layer, nn.ReLU):
        layer.register_forward_hook(save_output(f"relu{i}"))

model(torch.rand(1, 3, 64, 64))
for name, fm in captured.items():
    zero_share = (fm == 0).float().mean().item()
    print(f"{name}: shape {tuple(fm.shape)} zeros {zero_share:.0%}")

```

```text
relu1: shape (1, 16, 64, 64) zeros 64%
relu4: shape (1, 32, 32, 32) zeros 45%
relu7: shape (1, 64, 16, 16) zeros 41%
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Grad-CAM (Selvaraju and others 2017) explains a CNN's prediction by weighting the feature maps of the last convolution layer by how much each one affects the chosen class. The weighted sum is upsampled into a heat map over the image. It is widely used to check that a medical or quality inspection model looks at the right region.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example generating and inspecting feature maps with PyTorch. The seed makes the printed numbers repeatable.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
conv = nn.Conv2d(in_channels=3, out_channels=4, kernel_size=3, padding=1)
image = torch.rand(1, 3, 16, 16)

feature_maps = conv(image)
print("Filter weights shape:", tuple(conv.weight.shape))
print("Feature maps shape:", tuple(feature_maps.shape))
print("First feature map, top left 3 x 3:")
print(feature_maps[0, 0, :3, :3].detach())
print("Mean of each map:", [round(v, 3) for v in feature_maps.mean(dim=(2, 3))[0].tolist()])

```

```text
Filter weights shape: (4, 3, 3, 3)
Feature maps shape: (1, 4, 16, 16)
First feature map, top left 3 x 3:
tensor([[ 0.2973,  0.3185, -0.0254],
        [ 0.0122, -0.1509,  0.1055],
        [ 0.1858,  0.0009,  0.0844]])
Mean of each map: [-0.038, -0.167, -0.016, -0.081]
```

### 7.2 Code explanation

- The weight shape (4, 3, 3, 3) means 4 filters and each one spans all 3 input channels with a 3 × 3 window.
- The output shape (1, 4, 16, 16) confirms four separate feature maps one per filter. padding=1 keeps them 16 × 16.
- feature_maps[0, 0] is the first map. The weights are random here so the values mean nothing yet. After training each map would light up where its filter's pattern appears.

### 7.3 Best coding practices

- Visualize feature maps periodically during architecture development to build intuition for what filters are learning.
- Track the number of feature maps or channels carefully through the network to keep memory usage manageable.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow both exposing feature maps directly as the output of any convolution layer. PyTorch forward hooks and torchvision.models.feature_extraction.create_feature_extractor pull out intermediate maps from existing models.
- Matplotlib for displaying feature maps as images with imshow.
- Captum for PyTorch which includes layer attribution methods such as Grad-CAM built on feature maps.

### 8.2 Frameworks

Every major deep learning framework produces feature maps as a natural output of its convolution layer implementations.

### 8.3 Tools

Interpretability tools such as Captum and the Lucid style feature visualisation work show either the feature maps for a real image or synthetic images that make a chosen feature map fire strongly.

### 8.4 When to use each

Inspect feature maps whenever debugging or trying to understand what a specific layer or filter has learned to detect.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provide a direct visual way to understand what a filter has learned to detect.
- Preserve spatial structure unlike a flattened representation covered in the next lesson.

### 9.2 Drawbacks

- A large number of feature maps can require significant memory especially for high resolution images.
- Interpreting feature maps in very deep layers can be less intuitive than in early layers.

### 9.3 Trade-offs

More feature maps capture richer information but cost more memory and compute a trade-off directly tied to the number of filters covered in an earlier lesson.

### 9.4 Common mistakes

- Not accounting for feature map memory usage when designing very wide high-filter-count architectures.
- Misinterpreting deep abstract feature maps as directly representing simple visual patterns.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice monitors feature map sizes and channel counts throughout a network to manage memory and compute budgets.

### 10.2 Optimization techniques

Use pooling or strided convolutions both covered in earlier lessons to control feature map spatial size and keep memory usage manageable.

### 10.3 Performance recommendations

Visualize feature maps during model development to catch issues like dead filters producing entirely blank feature maps.

---

## 11. Real Company Usage

### 11.1 Zeiler and Fergus

Visualizing and Understanding Convolutional Networks (Zeiler and Fergus at NYU 2013) projected feature maps back to pixel space. It showed that early layers respond to edges and colours and deeper layers to textures and object parts. Its insights helped them win ImageNet 2013.

### 11.2 Feature visualization at Google

The Distill article Feature Visualization (Olah and others at Google Brain 2017) generated images that maximize individual feature maps of GoogLeNet. It is a standard reference for what CNN channels learn.

### 11.3 Neural style transfer

Gatys and others (2015) used feature maps of a pre trained VGG network to separate content from style. Content was matched through the feature maps themselves and style through correlations between feature maps.

### 11.4 Feature Pyramid Networks

FPN from Facebook AI Research (2017) combines feature maps from several depths so object detectors get both fine detail and strong semantics. It is used in Faster R-CNN and Mask R-CNN in Detectron2.

### 11.5 Grad-CAM

Grad-CAM (2017) weights the last layer feature maps by their gradients to show which image regions drove a prediction. It is one of the most cited explainability methods for CNNs.

### 11.6 Production architecture

In production feature maps are the tensors that flow between every layer. Their shapes decide memory and speed and pre trained backbones are often used only to produce feature maps for a new task head.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extract and visualize feature maps from a small trained convolutional network on a real image.

### 12.2 Step-by-step implementation

1. Train a small convolutional network on an image classification task such as MNIST.
2. Register a forward hook on an early convolution layer as in section 6.2.
3. Pass a sample image through the trained network and save the captured feature maps.
4. Show each map with matplotlib imshow in a grid such as 4 × 4 for 16 channels.
5. Discuss what visual patterns each feature map appears to highlight and look for maps that are blank for every image.

### 12.3 Production-ready approach

A production-ready approach monitors feature map sizes and channel counts carefully using visualization tools to sanity check learned representations during development.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not noticing a completely blank or dead feature map that can indicate a filter that failed to learn anything useful.

### 13.2 Debugging techniques

If a model underperforms visualize feature maps at various layers to check whether filters are producing meaningful varied outputs.

### 13.3 Monitoring

Monitor feature map statistics such as the mean activation and the share of exact zeros after ReLU. A channel that is zero for every input in a batch is a dead filter.

### 13.4 Logging

Log feature map shapes at each layer when debugging architecture or shape-related issues.

### 13.5 Security

Feature maps can leak information. Research on model inversion shows that intermediate feature maps can often be used to reconstruct a rough version of the input image. Treat feature maps sent from a device to a server with the same care as the image itself.

### 13.6 Cost optimization

Managing feature map size and channel count carefully directly controls the memory and compute cost of a convolutional network.

---

## 14. Summary

### 14.1 Key takeaways

- A feature map is the full grid of output values produced by one filter across an image.
- A convolutional layer produces one feature map per filter stacked together.
- Feature maps are the actual data that flows between layers in a convolutional network.

### 14.2 Important points to remember

- More filters mean more feature maps increasing memory and compute cost.
- Visualizing feature maps helps interpret what a network has learned.
- The next lesson covers flattening converting a stack of feature maps into a flat list of numbers.

### 14.3 Quick revision

A feature map is the full grid of values produced when a filter is applied across an entire image with one produced per filter in a layer. The next lesson covers flattening that converts this grid-shaped feature volume into a flat list of numbers for later layers.

