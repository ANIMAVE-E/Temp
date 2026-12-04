# Padding

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/padding

The previous lesson covered filters and kernels the values that slide across an image during convolution. Padding handles what happens at the image edges where a filter cannot fully overlap without help.

![Extra pixels added around an image's border preserving output size after convolution](../images/padding/1785843387338-71980726.png)

*This is exactly what padding does: it adds extra border pixels so the output size does not shrink too quickly.*

---

## 1. Introduction

### 1.1 What is it?

Padding adds extra border pixels usually zeros around an image before applying convolution. This allows the filter to properly process pixels near the edges.

The amount of padding is written as p. A padding of p = 1 adds one row on the top and one on the bottom and one column on the left and one on the right. So a 28 × 28 image with p = 1 becomes 30 × 30 before the filter slides over it.

### 1.2 Why does it exist?

Padding exists because a filter cannot slide past the edge of an image. Without it the output shrinks after every layer and edge pixels get less attention than interior pixels.

A 3 × 3 filter on a 5 × 5 image fits in only 3 positions across and 3 down so the output is 3 × 3. The corner pixel is touched by just one of those 9 filter positions while the centre pixel is touched by all 9. Information near the border is used far less than information in the middle.

### 1.3 Why should you learn it?

Padding is a simple but essential setting that directly controls output size especially important when stacking many convolutional layers together as covered in later modules.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adding a blank margin around a printed page before stamping a design near the edges gives the stamp room to fully press down even close to the border. Padding gives a convolution filter this same kind of extra room near the edges of an image.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a very deep convolutional network finds the image shrinks so much through repeated layers that little information survives to the final layers. Padding solves this by preserving image size through each convolution.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without padding deep convolutional networks would shrink their input so aggressively that very few layers could be stacked before the image disappeared entirely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Padding (p) | Number of extra border pixels added on each side of the image before convolution |
| Valid padding | No padding at all (p = 0) so the output shrinks by kernel size minus 1 |
| Same padding | Enough padding so the output height and width match the input when stride is 1 |
| Zero padding | Padding where the new border pixels are all 0. The default in PyTorch and Keras |
| Padding mode | How border values are filled. Zeros or reflect or replicate or circular in PyTorch |

### 3.2 Fundamental principles

A filter cannot slide past the image edge so every convolution layer without padding shrinks the output a little. Stacking many layers without padding would shrink the image away entirely.

![A filter unable to slide past the image edge every convolution layer shrinking the output a little and stacking many layers shrinking the image away entirely](../images/padding/1785765264700-543029937.png)

*This shrinking problem is exactly what padding is designed to solve.*

For a square input of size n and a kernel of size k with padding p and stride 1 the output size is n + 2p − k + 1. The stride lesson extends this to the general formula (n + 2p − k) / s + 1.

| Input n | Kernel k | Padding p | Output size |
|---|---|---|---|
| 8 | 3 | 0 | 8 + 0 − 3 + 1 = 6 |
| 8 | 3 | 1 | 8 + 2 − 3 + 1 = 8 |
| 32 | 5 | 2 | 32 + 4 − 5 + 1 = 32 |
| 224 | 7 | 3 | 224 + 6 − 7 + 1 = 224 |

So for any odd kernel size k the same padding value is p = (k − 1) / 2. That gives p = 1 for 3 × 3 and p = 2 for 5 × 5 and p = 3 for 7 × 7. This is one big reason odd kernel sizes are the norm. An even kernel such as 4 × 4 needs 1.5 pixels per side which cannot be split evenly so frameworks add the extra row and column on one side only.

### 3.3 Important components

- Zero padding the most common approach adding rows and columns of zero values around the image.
- Padding amount controlling how many border pixels are added.
- Output size directly affected by the padding choice for a given filter size.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide how much padding is needed based on filter size and desired output size.
> - Add that many rows and columns of zero values around the image border.
> - Apply the convolution operation covered in an earlier lesson to this padded image.
> - The resulting output size now depends on both the original image size and the padding added.

### 4.2 Internal processing

Internally padding is applied before the convolution operation runs. The filter then has valid positions to slide into even near what was originally the image edge.

In PyTorch nn.Conv2d does not build a new padded tensor for the default zero mode. The convolution kernel simply treats positions outside the image as zero which saves memory. Other modes such as reflect are applied as a real padding step before the convolution.

### 4.3 Data flow

The original image flows into a padding step first. This produces a slightly larger image which then flows into the convolution operation covered in an earlier lesson. With same padding the shape that comes out of the layer equals the shape that went in.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Adding a border of zeros around the image gives the filter room to center on edge pixels allowing the output size to match the input size.

![Adding a border of zeros around the image the filter now having room to center on edge pixels and output size being able to match input size](../images/padding/1785765266140-115338181.png)

*This is exactly how same padding one of the two common padding choices preserves image dimensions through a convolution layer.*

### 5.2 Component interaction

- Padding directly affects the output size of the convolution operation covered in an earlier lesson.
- Stride covered in the next lesson is another setting that also controls output size but through a different mechanism.
- Padding is especially important for very deep architectures covered in later modules where output size needs to be carefully managed.

### 5.3 Scalability considerations

Padding adds a small amount of extra computation for the border pixels but this cost is negligible compared to the benefit of preserving image size across many layers.

### 5.4 Where it fits in production

Same padding is a common default in production convolutional architectures especially when many layers need to be stacked together.

---

## 6. Examples

### 6.1 Beginner example

Here F.pad adds one ring of zeros around a 3 × 3 image so you can see exactly what the filter will slide over. The argument (1, 1, 1, 1) means left right top bottom.

```python
import torch
import torch.nn.functional as F

image = torch.arange(1.0, 10.0).reshape(1, 1, 3, 3)
padded = F.pad(image, (1, 1, 1, 1))

print("Before:", tuple(image.shape))
print("After:", tuple(padded.shape))
print(padded[0, 0])

```

```text
Before: (1, 1, 3, 3)
After: (1, 1, 5, 5)
tensor([[0., 0., 0., 0., 0.],
        [0., 1., 2., 3., 0.],
        [0., 4., 5., 6., 0.],
        [0., 7., 8., 9., 0.],
        [0., 0., 0., 0., 0.]])
```

### 6.2 Intermediate example

This example compares zero padding with reflect padding. Reflect mirrors the pixels next to the border instead of inventing black pixels which avoids a dark frame effect in image generation models. It also uses padding='same' which PyTorch accepts when stride is 1.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

image = torch.arange(1.0, 10.0).reshape(1, 1, 3, 3)
print(F.pad(image, (1, 1, 1, 1), mode="reflect")[0, 0])

conv = nn.Conv2d(3, 16, kernel_size=5, padding="same")
x = torch.rand(1, 3, 32, 32)
print("same padding with a 5 x 5 kernel:", tuple(conv(x).shape))

```

```text
tensor([[5., 4., 5., 6., 5.],
        [2., 1., 2., 3., 2.],
        [5., 4., 5., 6., 5.],
        [8., 7., 8., 9., 8.],
        [5., 4., 5., 6., 5.]])
same padding with a 5 x 5 kernel: (1, 16, 32, 32)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ResNet from Microsoft Research uses padding = 1 on every 3 × 3 convolution so height and width stay fixed inside each block. The size only changes where the designers want it to through a stride of 2. Its first layer is a 7 × 7 convolution with padding = 3 and stride 2 which turns a 224 × 224 image into 112 × 112.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example comparing padding options with PyTorch. Shapes do not depend on the random weights so the output below is exact.

```python
import torch
import torch.nn as nn

image = torch.rand(1, 1, 8, 8)

conv_no_padding = nn.Conv2d(1, 1, kernel_size=3, padding=0)
conv_same_padding = nn.Conv2d(1, 1, kernel_size=3, padding=1)
conv_same_string = nn.Conv2d(1, 1, kernel_size=3, padding="same")

print("No padding output shape:", conv_no_padding(image).shape)
print("Same padding output shape:", conv_same_padding(image).shape)
print("padding='same' output shape:", conv_same_string(image).shape)

```

```text
No padding output shape: torch.Size([1, 1, 6, 6])
Same padding output shape: torch.Size([1, 1, 8, 8])
padding='same' output shape: torch.Size([1, 1, 8, 8])
```

### 7.2 Code explanation

- padding=0 leaves the output 6 × 6 since 8 + 0 − 3 + 1 = 6.
- padding=1 adds one pixel of border on each side so 8 + 2 − 3 + 1 = 8 and the output keeps the input size.
- padding='same' asks PyTorch to work out the padding for you. It only works with stride 1 and raises a ValueError for strided convolutions.

### 7.3 Best coding practices

- Calculate the required padding based on filter size when a specific output size like matching the input is needed.
- Use consistent padding choices across a network to keep output sizes predictable while designing an architecture.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing a padding parameter on nn.Conv2d that accepts an integer or a tuple or the strings 'valid' and 'same' plus a padding_mode argument.
- TensorFlow and Keras providing 'valid' and 'same' as string options on their Conv2D layer. 'valid' is the Keras default while PyTorch defaults to padding=0 which is the same thing.
- torch.nn.functional.pad for padding a tensor by hand with constant or reflect or replicate or circular modes.

### 8.2 Frameworks

Every major deep learning framework provides straightforward padding configuration directly as part of its convolution layer.

### 8.3 Tools

torchinfo prints the output shape of every layer from one dummy input with summary(model, input_size=(1, 3, 224, 224)). A quick forward pass with print statements does the same job without any extra library.

### 8.4 When to use each

Use same padding when preserving spatial size through many layers matters. Use no padding when a specific gradual size reduction is intentional.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Preserves image size through convolution making it easier to stack many layers.
- Gives edge pixels many more filter positions than they get without padding. With a 3 × 3 filter and p = 1 a corner pixel is covered 4 times instead of once while an interior pixel is covered 9 times.

### 9.2 Drawbacks

- Adds a small amount of extra computation for processing the padded border.
- Zero-valued padding introduces artificial values not present in the original image. This can leave visible border artefacts in image to image models which is why many of them use reflect padding.
- Even kernel sizes cannot be padded symmetrically so the output shifts by half a pixel.

### 9.3 Trade-offs

Padding trades a small amount of extra computation and artificial border values for predictable output sizes and fairer treatment of edge pixels.

### 9.4 Common mistakes

- Forgetting that convolution without padding shrinks output size causing unexpected shape mismatches deeper in the network.
- Using inconsistent padding choices across layers making output sizes hard to predict.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice commonly uses same padding throughout most layers of a convolutional architecture for predictable consistent output sizes.

### 10.2 Optimization techniques

Calculate expected output shapes carefully when designing a new architecture accounting for padding at every layer.

### 10.3 Performance recommendations

Use a shape calculator or a quick test forward pass to verify padding choices produce the expected output size before full-scale training.

---

## 11. Real Company Usage

### 11.1 VGG from Oxford

The VGG networks from the Visual Geometry Group at Oxford (2014) use only 3 × 3 convolutions with stride 1 and padding 1. Every convolution keeps the size and only the pooling layers halve it. This made the design very easy to reason about.

### 11.2 ResNet from Microsoft Research

ResNet (2015) pads every 3 × 3 convolution by 1 and its 7 × 7 stem by 3. Same padding is what lets the skip connection add the block input to the block output because both have exactly the same shape.

### 11.3 U-Net without padding

The original U-Net paper (2015) used valid convolutions with no padding at all. A 572 × 572 input gave a 388 × 388 segmentation map and large scans were processed in overlapping tiles with mirrored borders. Many modern U-Net code bases switch to padding 1 so input and output sizes match.

### 11.4 Reflection padding in CycleGAN

The CycleGAN image translation code (2017) uses ReflectionPad2d instead of zero padding in its generator. This reduces dark or odd looking borders in the generated images.

### 11.5 ConvNeXt from Meta AI

ConvNeXt (2022) uses 7 × 7 depthwise convolutions with padding 3 so each block keeps its spatial size. Its implementation is public in the facebookresearch GitHub organisation and in TorchVision.

### 11.6 Porting TensorFlow models

TensorFlow 'same' padding puts the extra row and column on the bottom and right when the total padding is odd. The timm library has special 'same' padding layers for its tf_ EfficientNet weights so the PyTorch port gives the same outputs as the Google originals.

### 11.7 Production architecture

Production computer vision networks pick padding at every layer so shapes are predictable. Most use same padding inside blocks and change the size only through strided layers or pooling.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small stack of convolution layers with and without padding and compare how the output size changes across the stack.

### 12.2 Step-by-step implementation

1. Build a stack of three convolution layers without any padding.
2. Pass a sample image through and record the output size after each layer.
3. Rebuild the same stack using same padding at every layer.
4. Compare the output sizes between the two versions.

```python
import torch
import torch.nn as nn

def trace(padding):
    x = torch.rand(1, 3, 32, 32)
    sizes = [x.shape[-1]]
    for i in range(3):
        x = nn.Conv2d(x.shape[1], 8, kernel_size=5, padding=padding)(x)
        sizes.append(x.shape[-1])
    return sizes

print("padding=0:", trace(0))
print("padding=2:", trace(2))

```

```text
padding=0: [32, 28, 24, 20]
padding=2: [32, 32, 32, 32]
```

### 12.3 Production-ready approach

A production-ready approach chooses padding deliberately at every layer verifying expected output shapes before committing to a full architecture.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting that convolution without padding shrinks the output leading to a shape mismatch error several layers later.

### 13.2 Debugging techniques

If a shape mismatch occurs deep in a convolutional network trace back through each layer's padding setting to find where the size diverged from expectations.

### 13.3 Monitoring

Monitor output shapes at each layer during architecture development to catch padding-related sizing issues early.

### 13.4 Logging

Log the padding setting and resulting output shape for each convolutional layer when debugging architecture issues.

### 13.5 Security

Padding has no security role of its own. The practical risk is a model that silently accepts the wrong image size. Check the input shape at the API boundary so a resized or cropped upload does not produce wrong shapes deep inside the network.

### 13.6 Cost optimization

Padding adds only a small computational overhead generally a worthwhile cost given the flexibility it provides in architecture design.

---

## 14. Summary

### 14.1 Key takeaways

- Padding adds extra border pixels around an image before convolution.
- It prevents the output from shrinking too aggressively across many layers.
- Same padding preserves image size while no padding lets the output shrink naturally.

### 14.2 Important points to remember

- Without padding edge pixels receive less attention than interior pixels.
- Padding choice directly affects output size important for deep architectures.
- The next lesson covers stride another setting that controls output size differently.

### 14.3 Quick revision

Padding adds a border of extra pixels around an image. With stride 1 the output size is n + 2p − k + 1 and p = (k − 1) / 2 keeps the size unchanged for odd kernels. The next lesson covers stride which controls output size by changing how far the filter steps between positions.

