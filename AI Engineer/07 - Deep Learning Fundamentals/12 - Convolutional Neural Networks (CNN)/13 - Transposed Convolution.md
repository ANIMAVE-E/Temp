# Transposed Convolution

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/transposed-convolution

Everything covered so far in this module (convolution pooling flattening and global average pooling in the previous lesson) has focused on shrinking data down. Transposed convolution does the opposite. It grows the spatial size of a feature map with learnable weights which is essential for tasks like segmentation and image generation.

![A small feature map upsampled by transposed convolution into a larger output map](../images/transposed-convolution/1785843401268-24682992.png)

*This is exactly what transposed convolution does: it upsamples a smaller feature map into a larger one the reverse of a normal convolution.*

---

## 1. Introduction

### 1.1 What is it?

Transposed convolution is a learnable layer that increases the spatial size of its input. It reverses the shape change of a strided convolution. It does not reverse the values. Running a convolution and then a transposed convolution with the same kernel does not give back the original image. That is why the older name deconvolution is misleading. In mathematics a deconvolution is a true inverse and this layer is not one.

The name comes from linear algebra. Any convolution can be written as a matrix C multiplied by the flattened input. A transposed convolution multiplies by the transpose of that matrix (C transposed) which maps the small output shape back to the large input shape. Some papers call it fractionally strided convolution.

### 1.2 Why does it exist?

Transposed convolution exists because some tasks like generating or reconstructing images need to increase spatial size that regular convolution covered in an earlier lesson cannot do.

### 1.3 Why should you learn it?

Transposed convolution is a key building block in image generation segmentation and other tasks covered in later modules that require growing spatial dimensions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Projecting a small slide onto a large screen spreads the image out to cover a much bigger area than the original slide itself. Transposed convolution spreads a small input out to cover a larger output area in this same kind of way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building an image generation model needs to grow a small compact representation back into a full-sized image. Transposed convolution provides exactly the growing operation needed for this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without transposed convolution tasks requiring larger output than input like image generation or upsampling would lack a learnable way to grow spatial size.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transposed convolution | A learnable operation that increases spatial size by multiplying with the transpose of a convolution matrix |
| Upsampling | Any technique for increasing spatial resolution such as nearest neighbour bilinear or transposed convolution |
| Overlap and add | How transposed convolution combines contributions from multiple input positions |
| Deconvolution | An older and misleading name for transposed convolution; it is not a mathematical inverse |
| output_padding | An extra argument that adds rows and columns on one side to pick between output sizes that are otherwise ambiguous |
| Checkerboard artifact | A grid pattern caused by uneven overlap when the kernel size is not divisible by the stride |

### 3.2 Fundamental principles

Some tasks need larger output than input like image generation but regular convolution only shrinks or preserves size. A different operation is needed to grow size that is exactly what transposed convolution provides.

![Some tasks needing larger output than input like image generation regular convolution only shrinking or preserving size and a different operation being needed to grow size](../images/transposed-convolution/1785765990133-479619807.png)

*This exact need for a size-growing operation is what transposed convolution was specifically designed to fill.*

### 3.3 Important components

- Learnable filters similar to regular convolution covered in an earlier lesson but applied in reverse.
- Stride that in transposed convolution controls how much the output grows rather than shrinks.
- Overlapping contributions that combine together where the growing regions from different input positions overlap.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take each value in the small input.
> - Spread its influence across a larger region of the output scaled by a learnable filter.
> - Where these spread-out regions overlap add their contributions together.
> - The result is a larger output than the original input.

### 4.2 Internal processing

Internally transposed convolution reverses the connections used in regular convolution. A regular convolution gathers a window of inputs into one output. A transposed convolution takes one input and scatters it into a window of outputs scaled by the kernel.

This is exactly the computation PyTorch runs when it backpropagates through a regular convolution. The snippet below checks it: the gradient of conv2d with respect to its input equals conv_transpose2d applied to the incoming gradient.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
x = torch.rand(1, 1, 5, 5, requires_grad=True)
w = torch.rand(1, 1, 3, 3)

y = F.conv2d(x, w, stride=2)
g = torch.rand_like(y)
y.backward(g)

spread = F.conv_transpose2d(g, w, stride=2)
print("conv2d output:", tuple(y.shape))
print("conv_transpose2d output:", tuple(spread.shape))
print("Equals the gradient of conv2d:", torch.allclose(spread, x.grad))
```

```text
conv2d output: (1, 1, 2, 2)
conv_transpose2d output: (1, 1, 5, 5)
Equals the gradient of conv2d: True
```

The output height follows this rule in PyTorch: H_out = (H_in − 1) × stride − 2 × padding + dilation × (kernel_size − 1) + output_padding + 1. With kernel_size 2 and stride 2 and no padding this gives exactly 2 × H_in.

### 4.3 Data flow

A small input flows into the transposed convolution spreading its values outward according to learnable filter weights producing a larger output feature map.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each input value spreads its influence across a larger output region and overlapping regions add together producing the final larger output.

![Each input value spreading its influence across a larger output region and overlapping regions adding together](../images/transposed-convolution/1785765991583-204407610.png)

*This spread-and-add mechanism is the core computational idea behind transposed convolution.*

### 5.2 Component interaction

- Transposed convolution reverses the size-reducing effect of regular convolution covered in an earlier lesson.
- It is commonly used in image generation and segmentation architectures covered in later modules of this course.
- Depthwise convolution covered in the next lesson addresses a different concern reducing computation rather than changing spatial size.

### 5.3 Scalability considerations

Transposed convolution costs about the same as a regular convolution with the same kernel and channel counts working in the opposite direction. The cost that matters is where it runs. Each upsampling step multiplies the number of output positions by four for stride 2 so layers near full resolution dominate memory and compute in a decoder.

### 5.4 Where it fits in production

Transposed convolution is used in production image generation and segmentation systems wherever spatial resolution needs to be increased.

---

## 6. Examples

### 6.1 Beginner example

A 2 × 2 input and a 2 × 2 kernel of ones. With stride 1 each input value is stamped into a 2 × 2 patch and the patches overlap so the centre collects 1 + 2 + 3 + 4 = 10. With stride 2 the patches sit side by side with no overlap and the output is exactly twice the size.

```python
import torch
import torch.nn.functional as F

x = torch.tensor([[[[1.0, 2.0],
                    [3.0, 4.0]]]])
kernel = torch.ones(1, 1, 2, 2)

print("stride=1 (overlaps add up):")
print(F.conv_transpose2d(x, kernel, stride=1)[0, 0])

print("stride=2 (no overlap):")
print(F.conv_transpose2d(x, kernel, stride=2)[0, 0])
```

```text
stride=1 (overlaps add up):
tensor([[ 1.,  3.,  2.],
        [ 4., 10.,  6.],
        [ 3.,  7.,  4.]])
stride=2 (no overlap):
tensor([[1., 1., 2., 2.],
        [1., 1., 2., 2.],
        [3., 3., 4., 4.],
        [3., 3., 4., 4.]])
```

The stride 1 output is uneven. The centre gets four contributions and the corners get one. When the stride does not divide the kernel size this unevenness repeats across the image and shows up as a checkerboard pattern.

### 6.2 Intermediate example

A small encoder shrinks a 32 × 32 image to 8 × 8 with two stride 2 convolutions. A decoder grows it back to 32 × 32 with two ConvTranspose2d layers using kernel_size 4 stride 2 and padding 1 which exactly doubles the size each time. The second half shows why output_padding exists.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

encoder = nn.Sequential(
    nn.Conv2d(1, 8, kernel_size=3, stride=2, padding=1),
    nn.ReLU(),
    nn.Conv2d(8, 16, kernel_size=3, stride=2, padding=1),
    nn.ReLU(),
)
decoder = nn.Sequential(
    nn.ConvTranspose2d(16, 8, kernel_size=4, stride=2, padding=1),
    nn.ReLU(),
    nn.ConvTranspose2d(8, 1, kernel_size=4, stride=2, padding=1),
)

image = torch.rand(1, 1, 32, 32)
code = encoder(image)
rebuilt = decoder(code)
print("Image:  ", tuple(image.shape))
print("Encoded:", tuple(code.shape))
print("Decoded:", tuple(rebuilt.shape))

down = nn.Conv2d(1, 1, kernel_size=3, stride=2, padding=1)
for size in [7, 8]:
    print(f"Conv on {size}x{size} ->", tuple(down(torch.rand(1, 1, size, size)).shape[-2:]))

up = nn.ConvTranspose2d(1, 1, kernel_size=3, stride=2, padding=1)
up_fixed = nn.ConvTranspose2d(1, 1, kernel_size=3, stride=2, padding=1, output_padding=1)
small = torch.rand(1, 1, 4, 4)
print("ConvTranspose2d on 4x4 ->", tuple(up(small).shape[-2:]))
print("With output_padding=1 ->", tuple(up_fixed(small).shape[-2:]))
```

```text
Image:   (1, 1, 32, 32)
Encoded: (1, 16, 8, 8)
Decoded: (1, 1, 32, 32)
Conv on 7x7 -> (4, 4)
Conv on 8x8 -> (4, 4)
ConvTranspose2d on 4x4 -> (7, 7)
With output_padding=1 -> (8, 8)
```

A stride 2 convolution maps both 7 × 7 and 8 × 8 to 4 × 4. So going back up from 4 × 4 is ambiguous. PyTorch picks the smaller size (7 × 7) and output_padding=1 asks for the larger one (8 × 8).

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> U-Net style segmentation models used in medical imaging shrink a scan to a compact representation and then use 2 × 2 transposed convolutions with stride 2 (called up-convolutions in the original paper) to grow it back to full resolution. Each upsampled map is joined with the matching encoder map so every pixel can get its own label.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using transposed convolution with PyTorch.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

transposed_conv = nn.ConvTranspose2d(in_channels=4, out_channels=1, kernel_size=2, stride=2)

small_input = torch.rand(1, 4, 8, 8)
output = transposed_conv(small_input)

print("Input shape:", tuple(small_input.shape))
print("Output shape:", tuple(output.shape))
print("Weight shape:", tuple(transposed_conv.weight.shape))
```

```text
Input shape: (1, 4, 8, 8)
Output shape: (1, 1, 16, 16)
Weight shape: (4, 1, 2, 2)
```

### 7.2 Code explanation

- nn.ConvTranspose2d with kernel_size=2 and stride=2 exactly doubles the spatial size: (8 − 1) × 2 + 2 = 16.
- The channel count changes from 4 to 1 just like in a regular convolution.
- The weight shape is (in_channels, out_channels, kH, kW). This is the reverse of Conv2d which stores (out_channels, in_channels, kH, kW). Keep this in mind when you copy or initialise weights by hand.

### 7.3 Best coding practices

- Calculate the expected output size with the formula in section 4.2 since the exact shape depends on stride padding kernel size and output_padding together.
- Prefer a kernel size that is divisible by the stride such as kernel 4 with stride 2 or kernel 2 with stride 2. This keeps the overlap even and reduces checkerboard artifacts.
- Pass a dummy tensor through an encoder and decoder pair and assert the final shape matches the input before training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.ConvTranspose1d nn.ConvTranspose2d and nn.ConvTranspose3d plus the functional form F.conv_transpose2d.
- TensorFlow and Keras providing Conv2DTranspose with equivalent functionality.
- PyTorch also provides nn.Upsample and F.interpolate for fixed nearest or bilinear resizing which is often followed by a normal Conv2d as an alternative.

### 8.2 Frameworks

Every major deep learning framework provides a built-in transposed convolution layer as a standard building block for upsampling.

### 8.3 Tools

Visualization tools can help identify checkerboard artifacts sometimes introduced by transposed convolution guiding better kernel and stride choices.

### 8.4 When to use each

Use transposed convolution when a learnable way to grow spatial size is needed and the kernel and stride can be chosen to overlap evenly. Use resize followed by a regular convolution when checkerboard artifacts are visible in generated images. Use plain bilinear upsampling without weights when you only need to match sizes such as resizing a segmentation mask.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a learnable way to increase spatial size unlike simple upsampling methods.
- Widely applicable to generation segmentation and other tasks needing larger output.

### 9.2 Drawbacks

- Can introduce checkerboard-like visual artifacts if kernel size and stride are not chosen carefully.
- Layers that run near full resolution are expensive in memory and compute because the output has many more positions than the input.

### 9.3 Trade-offs

Transposed convolution trades some additional computation and potential artifacts for a learnable flexible way to grow spatial size valuable for many generation-oriented tasks.

### 9.4 Common mistakes

- Choosing kernel size and stride combinations known to cause checkerboard artifacts without addressing them.
- Miscalculating the expected output size leading to shape mismatches in the following layer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice carefully chooses kernel size and stride for transposed convolution to minimize visual artifacts in generated outputs.

### 10.2 Optimization techniques

Consider alternative upsampling approaches like simple resizing followed by regular convolution when checkerboard artifacts are a concern.

### 10.3 Performance recommendations

Calculate expected output shapes carefully when stacking multiple transposed convolution layers to reach a target output resolution.

---

## 11. Real Company Usage

### 11.1 Fully Convolutional Networks (2015)

Long Shelhamer and Darrell at UC Berkeley used learnable upsampling layers (initialised as bilinear interpolation) in their Fully Convolutional Networks paper to turn a classification CNN into a pixel by pixel segmentation model. This paper made transposed convolution a standard part of segmentation.

### 11.2 U-Net (2015)

Ronneberger Fischer and Brox at the University of Freiburg built U-Net for biomedical image segmentation. Its decoder uses 2 × 2 up-convolutions to double the resolution at each step. U-Net and its variants are still widely used for organ and tumour segmentation.

### 11.3 DCGAN (2015)

The DCGAN paper by Radford Metz and Chintala built a GAN generator that grows a random vector into a 64 × 64 image using fractionally strided convolutions which is another name for transposed convolution.

### 11.4 Checkerboard artifacts research (2016)

Odena Dumoulin and Olah from Google Brain published Deconvolution and Checkerboard Artifacts on Distill. They showed that uneven overlap in transposed convolution causes grid patterns and recommended resize followed by convolution. Many later image generators including the autoencoder decoder in Stable Diffusion use nearest neighbour upsampling plus a convolution for this reason.

### 11.5 Production architecture

Transposed convolution is a standard component in production image segmentation and generation architectures needing to grow spatial resolution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small network that compresses an image down and then reconstructs it back up using transposed convolution.

### 12.2 Step-by-step implementation

1. Build a small stack of regular convolution and pooling layers that shrink an image.
2. Build a matching stack of transposed convolution layers that grow the compressed representation back up.
3. Pass an image through the full pipeline and compare the final output size to the original.
4. Discuss how closely the reconstructed image resembles the original.

### 12.3 Production-ready approach

A production-ready approach carefully tunes transposed convolution settings to avoid visual artifacts testing generated or reconstructed outputs visually.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing a kernel size that is not divisible by the stride such as kernel 3 with stride 2. The overlap becomes uneven which is a known cause of checkerboard artifacts. Another common bug is a decoder output that is one pixel smaller than the encoder input because output_padding was not set for odd sizes.

### 13.2 Debugging techniques

If generated images show a regular grid-like artifact pattern check the kernel size and stride settings of the transposed convolution layers.

### 13.3 Monitoring

Monitor generated output quality visually during development to catch artifacts introduced by transposed convolution early.

### 13.4 Logging

Log kernel size stride and padding settings for every transposed convolution layer when documenting a new architecture.

### 13.5 Security

There are no special security concerns unique to transposed convolution.

### 13.6 Cost optimization

Place transposed convolutions only where spatial size actually needs to grow and keep channel counts small in the highest resolution decoder layers because those layers dominate memory use.

---

## 14. Summary

### 14.1 Key takeaways

- Transposed convolution increases spatial size reversing the shape change of a strided convolution but not its values.
- It works by spreading each input value across a larger output region and adding overlaps together.
- It can introduce checkerboard artifacts if the kernel size is not divisible by the stride.

### 14.2 Important points to remember

- Transposed convolution is essential for image generation and segmentation tasks.
- Careful kernel and stride choice helps avoid visual artifacts.
- The next lesson covers depthwise convolution that reduces computation rather than changing spatial size.

### 14.3 Quick revision

Transposed convolution grows spatial size by spreading input values outward and adding overlapping contributions reversing what regular convolution does. The next lesson covers depthwise convolution that reduces computation by changing how channels combine rather than changing spatial size.

