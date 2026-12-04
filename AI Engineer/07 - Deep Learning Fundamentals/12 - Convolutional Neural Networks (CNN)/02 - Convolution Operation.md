# Convolution Operation

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/convolution-operation

The previous lesson covered how an image gets represented as numbers a network can use. The convolution operation is the actual computation that processes those numbers forming the core building block of convolutional neural networks.

![A small filter sliding across an image computing dot products producing a new feature map](../images/convolution-operation/1785843384161-67201150.png)

*This is exactly what the convolution operation does: it slides a small filter across the image detecting patterns as it goes.*

---

## 1. Introduction

### 1.1 What is it?

The convolution operation slides a small grid of numbers called a filter across an image. At every position it multiplies each filter value by the pixel under it and adds all the products into one number. Collecting these numbers for every position gives a new grid called a feature map.

For a 3 by 3 filter each output value is the sum of 9 products. If the filter is placed over pixels with values 1 2 0 in the first row and 0 1 2 in the second and 1 0 1 in the third and the filter's columns are 1 then 0 then minus 1 then the result is (1 + 0 + 1) minus (0 + 2 + 1) which is minus 1. Section 6.1 computes this exact case in code.

### 1.2 Why does it exist?

Convolution exists because useful image patterns like edges and corners and textures are local. They depend on how a pixel relates to its close neighbours. A fully connected layer from an earlier module connects every pixel to every output and ignores this structure. Convolution looks at small neighbourhoods and reuses the same filter everywhere so a pattern learned in one place is recognised in every other place too.

### 1.3 Why should you learn it?

The convolution operation is the single defining computation behind convolutional neural networks which the rest of this module builds on. Padding and stride and pooling and feature maps in the coming lessons all describe how convolution is applied or what happens to its output.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sliding a small magnifying glass across a printed page examining a small patch of text at a time lets someone notice local patterns like letter shapes more easily than staring at the whole page at once. Convolution slides a small filter across an image in this same local patch-by-patch way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a network to recognize edges and shapes in images patterns that depend on how nearby pixels relate to each other. Convolution is designed specifically to capture exactly this kind of local relationship.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without convolution a network would need to treat every pixel independently missing the local structure that makes images meaningful in the first place.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Convolution | Sliding a small filter across an image and multiplying and summing overlapping values at each position |
| Filter or kernel | The small grid of learnable values used in convolution. Covered further in the next lesson |
| Local neighbourhood | The small patch of nearby pixels under the filter at one position. Also called the receptive field of that output |
| Feature map | The output grid produced by one filter |
| Weight sharing | Using the same filter values at every position of the image |
| Cross-correlation | Multiply and sum without flipping the filter. This is what deep learning libraries actually compute |

### 3.2 Fundamental principles

A small filter slides across the image. At each position it multiplies its values against the overlapping image values and sums the results to produce one output value. Without any padding a K by K filter on an H by W image fits in (H minus K plus 1) by (W minus K plus 1) positions. So a 3 by 3 filter on a 5 by 5 image gives a 3 by 3 output.

A note on naming. In mathematics and signal processing convolution flips the filter before sliding it. Deep learning libraries skip the flip and compute what is technically cross-correlation. Because the filter values are learned the flip makes no practical difference and everyone still calls it convolution.

![A small filter sliding across the image multiplying and summing overlapping values at each position and this producing one output value per position](../images/convolution-operation/1785765101383-29351239.png)

*This sliding multiply and sum process repeated across the entire image is the entire mechanism behind convolution.*

### 3.3 Important components

- The filter which is a small grid of values that slides across the image. It is covered in more depth in the next lesson.
- The sliding window which defines which local neighbourhood is examined at each position.
- The bias which is one learned number added to every output of a filter.
- The output which is a new grid of values showing where the filter's pattern appears in the image.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Place the filter over the top-left corner of the image.
> - Multiply each filter value by the overlapping pixel value and add up all the products. Add the bias.
> - Record this sum as one output value then slide the filter one pixel to the right.
> - At the end of a row move down one pixel and start again from the left.
> - Repeat until the filter has visited every valid position to get the full output grid.

### 4.2 Internal processing

For a colour image the filter is really 3 dimensional. A 3 by 3 filter on an RGB input has shape 3 by 3 by 3 and the multiply and sum runs over all three channels at once to give one number. A layer with 4 filters therefore produces 4 feature maps. The weight tensor in PyTorch has shape (out_channels, in_channels, K, K).

Libraries never run the slow nested loops shown in section 6.1. They rearrange the image patches into a big matrix and use one fast matrix multiplication or use special algorithms such as Winograd. On NVIDIA GPUs PyTorch calls cuDNN which picks the fastest method for each layer shape.

### 4.3 Data flow

The image tensor of shape (N, C_in, H, W) and the filter weights of shape (C_out, C_in, K, K) flow into the multiply and sum at every position. The result is a tensor of shape (N, C_out, H_out, W_out) which usually passes through an activation function such as ReLU from an earlier module before flowing into the next layer.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fully connected layer treats every pixel as a separate input and gives every pixel its own weight to every output. It ignores that nearby pixels are related. Convolution looks at small local neighbourhoods and reuses the same few weights everywhere. It naturally captures local patterns like edges and needs far fewer parameters.

![A fully connected layer treating every pixel independently and ignoring nearby pixel relationships versus convolution looking at small local neighborhoods and naturally capturing local patterns like edges](../images/convolution-operation/1785765102885-983295291.png)

*This local focus is exactly what makes convolution so much more effective for images than a standard fully connected layer covered in an earlier module.*

### 5.2 Component interaction

- Convolution operates directly on the numeric image representation covered in the previous lesson.
- Filters and kernels covered in the next lesson are the actual learnable values used inside the convolution operation.
- Padding and stride covered in upcoming lessons control exactly how the filter slides across the image.

### 5.3 Scalability considerations

Convolution scales well because its parameter count does not depend on image size. A 3 by 3 filter has 9 weights per input channel whether the image is 32 by 32 or 1024 by 1024. The compute does grow with image size because the filter visits every position. For a layer it is roughly H_out times W_out times C_out times C_in times K times K multiply and add operations.

### 5.4 Where it fits in production

Convolution is the building block of classic production vision models such as ResNet and EfficientNet and MobileNet and of the U-Net style models used in medical image segmentation. Even vision transformers usually start with a convolution that cuts the image into patches.

---

## 6. Examples

### 6.1 Beginner example

Computing a convolution by hand with nested loops on a 5 by 5 image and a 3 by 3 filter and checking the answer against PyTorch and SciPy.

```python
import numpy as np
import torch
import torch.nn.functional as F
from scipy.signal import correlate2d, convolve2d

image = np.array([
    [1, 2, 0, 1, 3],
    [0, 1, 2, 3, 1],
    [1, 0, 1, 2, 0],
    [2, 1, 0, 1, 1],
    [0, 2, 1, 0, 2],
], dtype=np.float32)
kernel = np.array([
    [1, 0, -1],
    [1, 0, -1],
    [1, 0, -1],
], dtype=np.float32)

out_h = image.shape[0] - kernel.shape[0] + 1
out_w = image.shape[1] - kernel.shape[1] + 1
manual = np.zeros((out_h, out_w), dtype=np.float32)
for i in range(out_h):
    for j in range(out_w):
        patch = image[i:i + 3, j:j + 3]
        manual[i, j] = np.sum(patch * kernel)

torch_out = F.conv2d(torch.from_numpy(image)[None, None], torch.from_numpy(kernel)[None, None])

print("manual loop:\n", manual)
print("PyTorch matches manual:", np.allclose(torch_out[0, 0].numpy(), manual))
print("matches scipy correlate2d:", np.allclose(correlate2d(image, kernel, mode="valid"), manual))
print("matches scipy convolve2d:", np.allclose(convolve2d(image, kernel, mode="valid"), manual))
```

```text
manual loop:
 [[-1. -3. -1.]
 [ 0. -4.  1.]
 [ 1.  0. -1.]]
PyTorch matches manual: True
matches scipy correlate2d: True
matches scipy convolve2d: False
```

The top-left value minus 1 is the same sum worked out in section 1.1. PyTorch and SciPy's correlate2d agree with the manual loop. SciPy's convolve2d flips the filter first so it gives a different answer. This is the cross-correlation point from section 3.2 in action.

### 6.2 Intermediate example

Applying a vertical edge filter to an image that is dark on the left and bright on the right.

```python
import torch
import torch.nn.functional as F

image = torch.zeros(1, 1, 6, 8)
image[..., :, 4:] = 1.0

vertical_edge = torch.tensor([[[[-1.0, 0.0, 1.0],
                                [-1.0, 0.0, 1.0],
                                [-1.0, 0.0, 1.0]]]])

response = F.conv2d(image, vertical_edge)

print("input row 0:   ", image[0, 0, 0].tolist())
print("output shape:  ", tuple(response.shape))
print("output row 0:  ", response[0, 0, 0].tolist())
```

```text
input row 0:    [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0]
output shape:   (1, 1, 4, 6)
output row 0:   [0.0, 0.0, 3.0, 3.0, 0.0, 0.0]
```

The output is 0 wherever the filter sees a flat region and 3 where the filter straddles the boundary between dark and bright. The 8 pixel wide input gives a 6 wide output because a 3 wide filter fits in 8 minus 3 plus 1 positions. A CNN learns filters like this one by itself during training.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In an image classifier such as ResNet the first convolution layers learn simple filters for edges and colour blobs. Deeper layers apply convolution to those feature maps and so detect combinations such as corners and textures and then object parts. The same multiply and sum operation repeated layer after layer builds this whole hierarchy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that applies a convolution layer with PyTorch to a small RGB input. It prints the shapes and compares the parameter count with a fully connected layer and checks one output value by hand.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
conv = nn.Conv2d(in_channels=3, out_channels=4, kernel_size=3)

image = torch.rand(1, 3, 8, 8)
output = conv(image)

print("Input shape:", tuple(image.shape))
print("Weight shape:", tuple(conv.weight.shape))
print("Output shape:", tuple(output.shape))

conv_params = sum(p.numel() for p in conv.parameters())
dense = nn.Linear(3 * 8 * 8, 4 * 6 * 6)
dense_params = sum(p.numel() for p in dense.parameters())
print("Conv2d parameters:", conv_params)
print("Linear layer with same input and output sizes:", dense_params)

patch = image[0, :, 0:3, 0:3]
by_hand = (patch * conv.weight[0]).sum() + conv.bias[0]
print("Matches by hand:", torch.allclose(by_hand, output[0, 0, 0, 0]))
```

```text
Input shape: (1, 3, 8, 8)
Weight shape: (4, 3, 3, 3)
Output shape: (1, 4, 6, 6)
Conv2d parameters: 112
Linear layer with same input and output sizes: 27792
Matches by hand: True
```

### 7.2 Code explanation

- nn.Conv2d(in_channels=3, out_channels=4, kernel_size=3) creates 4 filters and each filter spans all 3 input channels. That is why the weight shape is (4, 3, 3, 3).
- The 8 by 8 input becomes 6 by 6 because a 3 by 3 filter fits in 8 minus 3 plus 1 positions in each direction. Padding in an upcoming lesson keeps the size the same.
- The layer has 4 times 27 weights plus 4 biases which is 112 parameters. A Linear layer mapping the same 192 inputs to the same 144 outputs needs 27792 parameters.
- The last line multiplies the top-left 3 by 3 patch across all 3 channels by filter 0 and adds its bias. It matches the layer's first output value exactly.

### 7.3 Best coding practices

- Use the framework's built-in convolution layer such as nn.Conv2d rather than writing the sliding loops yourself for real projects.
- Work out the output shape before writing the next layer. Filter size and padding and stride all change it and are covered in upcoming lessons.
- Remember that PyTorch expects input as (N, C, H, W). A single image needs a batch dimension added with unsqueeze(0).

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides nn.Conv2d as a layer and torch.nn.functional.conv2d as a plain function that takes the weights directly.
- Keras provides keras.layers.Conv2D which uses channels last (N, H, W, C) layout by default.
- SciPy provides correlate2d and convolve2d for classic signal processing on NumPy arrays.

### 8.2 Frameworks

Every major deep learning framework calls highly optimised convolution kernels from vendor libraries such as cuDNN on NVIDIA GPUs and oneDNN on Intel CPUs. Setting torch.backends.cudnn.benchmark = True lets PyTorch try several algorithms and keep the fastest one for fixed input sizes.

### 8.3 Tools

Plotting the output of a convolution with matplotlib's imshow is the fastest way to build intuition. Bright regions show where the filter's pattern was found.

### 8.4 When to use each

Use 2D convolution for images. Use 1D convolution such as nn.Conv1d for audio and time series and other sequences. Use 3D convolution such as nn.Conv3d for video and CT scans where depth or time is a third spatial axis.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Naturally captures local patterns like edges and textures.
- Uses far fewer parameters than a fully connected layer processing the same image since the same filter is reused everywhere.

### 9.2 Drawbacks

- A single convolution only sees a small local patch so many layers are needed to see larger structures.
- Choosing filter size and the other settings covered in upcoming lessons requires some experimentation.
- Plain convolution is shift equivariant so a shifted input gives a shifted output. It is not automatically invariant to rotation or scale.

### 9.3 Trade-offs

Convolution trades the flexibility of a fully connected layer from an earlier module for far greater efficiency. In return it makes a strong and useful assumption that nearby pixels matter most and that the same pattern can appear anywhere.

### 9.4 Common mistakes

- Not accounting for the output shrinking after convolution which causes shape mismatches later in the network.
- Passing an image as (H, W, C) when PyTorch expects (N, C, H, W).
- Setting in_channels to a value that does not match the number of channels in the input.
- Using convolution on data without meaningful local structure such as a table of unrelated columns where it offers little benefit.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice uses small 3 by 3 filters stacked in several layers rather than one large filter. Two stacked 3 by 3 layers see a 5 by 5 region with 18 weights per channel pair instead of 25 and add an extra non-linearity in between.

### 10.2 Optimization techniques

Stack multiple convolution layers with activations in between to capture larger and more complex patterns progressively. This is covered further in the later lessons of this module.

### 10.3 Performance recommendations

Rely on the framework's optimised convolution which is many times faster than a manual sliding window loop. Use mixed precision from an earlier module on GPUs to speed up convolution layers further.

---

## 11. Real Company Usage

### 11.1 LeNet

Yann LeCun's LeNet in the 1990s used convolution layers to read handwritten digits. Versions of it were used by banks to read cheques automatically.

### 11.2 AlexNet

AlexNet won the ImageNet challenge in 2012 by a large margin with a deep stack of convolution layers trained on GPUs. That result started the modern deep learning era in computer vision.

### 11.3 ResNet

ResNet from Microsoft Research won ImageNet in 2015 with very deep networks built almost entirely from 3 by 3 convolutions. Its design is still a common backbone in vision systems today.

### 11.4 U-Net

U-Net from 2015 uses convolution layers to label every pixel of medical images. It became a standard architecture for tasks such as tumour and cell segmentation.

### 11.5 Production architecture

In production the convolution layers usually make up most of a vision model's compute. Inference engines such as TensorRT and ONNX Runtime fuse each convolution with its bias and activation to speed it up.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply a simple edge-detection filter to a real image using convolution and visualize the result.

### 12.2 Step-by-step implementation

1. Load a small grayscale image.
2. Define a simple edge-detection filter such as one that highlights vertical edges.
3. Apply this filter using a convolution operation.
4. Visualize the output and confirm it highlights edges in the original image.

### 12.3 Production-ready approach

A production-ready approach uses a framework's optimized convolution layers stacking multiple layers to build increasingly complex feature detectors.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not accounting for the output shape shrinking after convolution which causes a shape mismatch in a later Linear layer. Another is forgetting the batch dimension when running a single image through the model.

### 13.2 Debugging techniques

If a shape error occurs after a convolution layer then print the tensor shape after every layer for one dummy batch. Compare each one with (H minus K plus 1) and the padding and stride rules from the upcoming lessons.

### 13.3 Monitoring

During training monitor the activation statistics of convolution layers. Feature maps that are all zero after ReLU point to dead filters or a learning rate that is too high.

### 13.4 Logging

Log the input and output shapes of each convolution layer when building a new architecture. torchinfo's summary function prints these for the whole model in one call.

### 13.5 Security

The convolution operation itself has no special security risk. Models built from it can be fooled by adversarial examples which are tiny pixel changes that flip a prediction so test robustness for safety critical uses.

### 13.6 Cost optimization

Convolution is far more compute-efficient than an equivalent fully connected layer for image data directly reducing training and inference cost.

---

## 14. Summary

### 14.1 Key takeaways

- Convolution slides a small filter across an image multiplying and summing overlapping values.
- Deep learning libraries actually compute cross-correlation without flipping the filter.
- It captures local patterns like edges and reuses the same weights everywhere.
- It uses far fewer parameters than an equivalent fully connected layer.

### 14.2 Important points to remember

- Without padding the output is (H minus K plus 1) by (W minus K plus 1). Padding is covered in an upcoming lesson.
- A filter spans all input channels and each filter gives one output channel.
- The next lesson covers filters and kernels which are the actual learnable values used in this operation.

### 14.3 Quick revision

The convolution operation slides a small filter across an image multiplying and summing overlapping values to detect local patterns. The next lesson covers filters and kernels the actual learnable values that get slid across the image during this operation.

