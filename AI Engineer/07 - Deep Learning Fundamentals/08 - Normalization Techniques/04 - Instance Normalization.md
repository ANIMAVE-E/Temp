# Instance Normalization

*AI Engineer › Deep Learning Fundamentals › Normalization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/instance-normalization

The previous lesson covered layer normalization that normalizes every feature of a single example together. Instance normalization narrows this further normalizing per channel per example that is especially useful for image style tasks.

![One channel of one sample normalized independently common in style transfer tasks](../images/instance-normalization/1785843195851-500135659.png)

*This is exactly what instance normalization does: it normalizes each sample and channel independently that suits tasks like style transfer.*

---

## 1. Introduction

### 1.1 What is it?

Instance normalization normalizes each channel of each individual example separately. For an image tensor of shape batch by channels by height by width it computes one mean and one variance for every image and channel pair using only the height and width positions. Dmitry Ulyanov Andrea Vedaldi and Victor Lempitsky introduced it in 2016 for fast neural style transfer.

### 1.2 Why does it exist?

In style transfer the output should not depend on how bright or how contrasty the input photo was. Normalizing each channel of each image by its own statistics removes that per image contrast information. Batch normalization cannot do this because its statistics depend on the other images in the batch and at inference it uses fixed running averages instead.

### 1.3 Why should you learn it?

Instance normalization is the standard normalization technique in many style transfer and image generation architectures making it important for generative computer vision work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adjusting the brightness of each individual photo in an album separately rather than applying one single brightness adjustment to the whole album at once respects each photo's own unique lighting conditions. Instance normalization treats each image's channels this same individual way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building an image style transfer system finds that batch or layer normalization blends style information across images in ways that hurt the desired effect. Instance normalization keeps each image's own channel statistics separate avoiding this blending.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without instance normalization style-sensitive tasks like image generation could have style information leak or blend unpredictably across different examples.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Instance normalization | Normalizing a single channel of a single example independently over its spatial positions |
| Channel | One feature map within an image such as one color component or learned filter output |
| Style transfer | Redrawing a content image in the visual style of another image |
| Feature statistics | The per channel mean and standard deviation of a feature map. Style transfer research shows these carry much of an image's style |
| AdaIN | Adaptive instance normalization which normalizes content features and then applies the style image's per channel mean and standard deviation |

### 3.2 Fundamental principles

Research on style transfer found that the per channel mean and standard deviation of a feature map capture a lot of an image's style such as colour cast and texture strength. Instance normalization strips exactly these numbers from each image while keeping the spatial layout of the content. Batch and layer normalization do not remove them per channel per image so the style of each input leaks through.

![Batch and layer normalization mixing statistics across whole examples this blending an image's style information and instance normalization keeping each channel's style separate](../images/instance-normalization/1785763343201-791347484.png)

*This separation of individual channel statistics is exactly why instance normalization suits style-sensitive tasks so well.*

### 3.3 Important components

- Per-channel statistics calculated independently for every channel of every example.
- Spatial dimensions such as an image's height and width averaged together within each channel.
- Style information the specific property instance normalization is designed to isolate and control.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take one specific channel of one specific example.
> - Calculate the mean and variance across that channel's spatial values only.
> - Normalize that channel using these statistics.
> - Repeat this process independently for every channel of every example.

### 4.2 Internal processing

For input x of shape N by C by H by W instance normalization computes mean[n, c] and variance[n, c] over the H times W positions. It outputs (x - mean) / sqrt(variance + epsilon). That gives N times C separate pairs of statistics. Instance normalization is the same as group normalization with one channel per group which the next lesson covers.

> 💡 **PyTorch defaults differ from batch normalization**
> 
> nn.InstanceNorm2d uses affine=False and track_running_stats=False by default. So it has no gamma and beta and no running statistics unless you ask for them. Pass affine=True if you want learnable scale and shift.

### 4.3 Data flow

Each channel of each example flows through its own independent normalization step with no information shared across channels or across the batch.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Instance normalization takes one image and one specific channel normalizes it using only that channel's own statistics and repeats this independently for every channel.

![One image and one specific channel being normalized using only that channel's own statistics repeated independently for every channel](../images/instance-normalization/1785763344642-29177331.png)

*This channel-by-channel independence is what gives instance normalization its distinctive behavior compared to batch and layer normalization.*

### 5.2 Component interaction

- Instance normalization narrows the scope from layer normalization covered in the previous lesson down to individual channels.
- Group normalization covered next sits between instance and layer normalization grouping a few channels together.
- It is commonly used in generative adversarial networks and style transfer architectures covered in later modules of this course.

### 5.3 Scalability considerations

Instance normalization is independent of batch size similar to layer normalization since it never uses statistics from other examples.

### 5.4 Where it fits in production

Instance normalization is used in production image style transfer and certain image generation systems though less broadly than batch or layer normalization.

---

## 6. Examples

### 6.1 Beginner example

Normalize a single image with two channels of 2 by 2 pixels by hand and compare with nn.InstanceNorm2d.

```python
import torch
import torch.nn as nn

img = torch.tensor([[[[1.0, 2.0],
                      [3.0, 4.0]],
                     [[100.0, 100.0],
                      [100.0, 140.0]]]])

mean = img.mean(dim=(2, 3), keepdim=True)
var = img.var(dim=(2, 3), keepdim=True, unbiased=False)
manual = (img - mean) / torch.sqrt(var + 1e-5)

inorm = nn.InstanceNorm2d(2)
print("channel means:", mean.flatten().tolist())
print("channel variances:", var.flatten().tolist())
print("manual matches PyTorch:", torch.allclose(manual, inorm(img), atol=1e-4))
print(inorm(img).round(decimals=3))
```

Output:

```python
channel means: [2.5, 110.0]
channel variances: [1.25, 300.0]
manual matches PyTorch: True
tensor([[[[-1.3420, -0.4470],
          [ 0.4470,  1.3420]],

         [[-0.5770, -0.5770],
          [-0.5770,  1.7320]]]])
```

The second channel had values near 100 and the first near 2. After instance normalization both channels sit around zero with unit spread. The overall brightness of each channel is gone and only the pattern remains.

### 6.2 Intermediate example

Adaptive instance normalization from Huang and Belongie in 2017 is the step that makes arbitrary style transfer work. It instance normalizes the content features and then gives them the mean and standard deviation of the style features.

```python
import torch
import torch.nn.functional as F

def adain(content, style, eps=1e-5):
    c_mean = content.mean(dim=(2, 3), keepdim=True)
    c_std = (content.var(dim=(2, 3), keepdim=True, unbiased=False) + eps).sqrt()
    s_mean = style.mean(dim=(2, 3), keepdim=True)
    s_std = (style.var(dim=(2, 3), keepdim=True, unbiased=False) + eps).sqrt()
    return s_std * (content - c_mean) / c_std + s_mean

torch.manual_seed(0)
content = torch.randn(1, 3, 16, 16)
style = torch.randn(1, 3, 16, 16) * 4 + 2

out = adain(content, style)
same_as_instance_norm = F.instance_norm(content)
print("style channel means:", [round(v, 2) for v in style.mean(dim=(2, 3)).flatten().tolist()])
print("output channel means:", [round(v, 2) for v in out.mean(dim=(2, 3)).flatten().tolist()])
print("style channel stds:", [round(v, 2) for v in style.std(dim=(2, 3), unbiased=False).flatten().tolist()])
print("output channel stds:", [round(v, 2) for v in out.std(dim=(2, 3), unbiased=False).flatten().tolist()])
print("content layout kept:", torch.allclose((out - out.mean(dim=(2, 3), keepdim=True)) / out.std(dim=(2, 3), keepdim=True, unbiased=False), same_as_instance_norm, atol=1e-3))
```

Output:

```python
style channel means: [1.77, 2.13, 2.37]
output channel means: [1.77, 2.13, 2.37]
style channel stds: [4.09, 4.12, 4.1]
output channel stds: [4.09, 4.12, 4.1]
content layout kept: True
```

The output now carries the style's statistics while its normalized pattern is still the content's pattern. In a real system content and style are feature maps from a pretrained network and a decoder turns the result back into an image.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The CycleGAN and pix2pix image translation models from UC Berkeley use instance normalization in their generators. NVIDIA's first StyleGAN used AdaIN to inject style at every layer before StyleGAN2 replaced it with weight demodulation.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using instance normalization with PyTorch.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
instance_norm = nn.InstanceNorm2d(num_features=8)

X = torch.rand(4, 8, 32, 32)
normalized = instance_norm(X)

print("Normalized shape:", tuple(normalized.shape))
print("Per-channel mean for first image:", [round(v, 3) + 0.0 for v in normalized[0].mean(dim=(1, 2)).tolist()])
print("Per-channel std for first image:", [round(v, 3) for v in normalized[0].std(dim=(1, 2), unbiased=False).tolist()])
print("Learnable parameters:", sum(p.numel() for p in instance_norm.parameters()))
```

Output:

```python
Normalized shape: (4, 8, 32, 32)
Per-channel mean for first image: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
Per-channel std for first image: [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
Learnable parameters: 0
```

### 7.2 Code explanation

- nn.InstanceNorm2d normalizes each of the eight channels independently for each of the four images in the batch.
- The per channel mean of 0 and standard deviation of 1 confirm each channel of one image was normalized on its own.
- Learnable parameters is 0 because affine defaults to False. Use nn.InstanceNorm2d(8, affine=True) to get 8 gammas and 8 betas.

### 7.3 Best coding practices

- Use instance normalization for style transfer or image generation tasks where per-image style separation matters.
- Prefer batch or layer normalization for standard classification tasks where instance normalization is less commonly beneficial.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing InstanceNorm1d InstanceNorm2d and InstanceNorm3d plus the functional F.instance_norm.
- Keras provides GroupNormalization. Setting the number of groups equal to the number of channels gives instance normalization. The older TensorFlow Addons InstanceNormalization layer is no longer maintained.

### 8.2 Frameworks

Most major frameworks provide instance normalization as a standard easily configurable layer type.

### 8.3 Tools

Image generation visualization tools can help confirm instance normalization is producing the expected style separation between images.

### 8.4 When to use each

Use instance normalization specifically for style transfer and certain image generation tasks. Use layer normalization covered in the previous lesson for transformers and sequence models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps each image's style information cleanly separated ideal for style transfer.
- Works independently of batch size like layer normalization.

### 9.2 Drawbacks

- Less effective than batch normalization for standard image classification because it throws away contrast information that can help recognise objects.
- On a feature map of 1 by 1 pixels there is only one value per channel so the variance is zero and the output carries no information.

### 9.3 Trade-offs

Instance normalization trades general-purpose classification performance for excellent style separation making it a specialized rather than general-purpose choice.

### 9.4 Common mistakes

- Using instance normalization for standard classification tasks where batch normalization usually performs better.
- Assuming instance normalization behaves the same as layer normalization when its scope is narrower per channel rather than per example.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reserves instance normalization for style transfer and certain generative image tasks rather than general classification.

### 10.2 Optimization techniques

Compare instance normalization against batch or group normalization covered next on the specific task to confirm it provides a genuine benefit.

### 10.3 Performance recommendations

Reserve instance normalization specifically for tasks where per-image style separation is the goal.

---

## 11. Real Company Usage

### 11.1 Google

Researchers at Google Brain published A Learned Representation for Artistic Style in 2017. It introduced conditional instance normalization where each painting style gets its own gamma and beta so one network can apply many styles.

### 11.2 UC Berkeley

The CycleGAN and pix2pix image translation models from UC Berkeley use instance normalization in their generators. Many open source photo to painting and day to night tools are built on this code.

### 11.3 NVIDIA

NVIDIA's first StyleGAN face generator used AdaIN to inject a style vector at every layer. StyleGAN2 later replaced AdaIN with weight demodulation to remove blob shaped artefacts.

### 11.4 ONNX and on device apps

Instance normalization is a standard operator called InstanceNormalization in the ONNX specification. This lets style transfer and photo filter models trained in PyTorch run inside mobile apps.

### 11.5 Production architecture

Instance normalization appears in production style transfer and image to image translation generators rather than general purpose classification systems.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a small style transfer model using instance normalization against one using batch normalization.

### 12.2 Step-by-step implementation

1. Build a small convolutional network intended for a style-sensitive image task.
2. Add instance normalization to one version of the network.
3. Add batch normalization to another version of the network.
4. Compare the visual consistency of style across generated outputs between the two versions.

### 12.3 Production-ready approach

A production-ready approach uses instance normalization specifically for style transfer and generative image tasks reserving other normalization types for general classification.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is assuming nn.InstanceNorm2d has learnable gamma and beta like nn.BatchNorm2d. With the default affine=False the layer has no parameters so the network cannot rescale its output. Another bug is applying it to very small feature maps late in a network where only a few pixels remain and the statistics become meaningless.

### 13.2 Debugging techniques

If a style transfer model produces inconsistent style across outputs check whether the normalization technique used is actually instance normalization.

### 13.3 Monitoring

Monitor per-channel activation statistics to confirm instance normalization is behaving as expected across different images.

### 13.4 Logging

Log which normalization technique is used at each layer especially in generative architectures that might combine multiple types.

### 13.5 Security

Instance normalization has no special security concern. Like layer normalization it never mixes information between images in a batch which is a nice property for multi user serving.

### 13.6 Cost optimization

Instance normalization adds minimal computational overhead similar to other normalization techniques covered in this module.

---

## 14. Summary

### 14.1 Key takeaways

- Instance normalization normalizes each channel of each example independently.
- It keeps per-image style information cleanly separated ideal for style transfer.
- It is less commonly used for standard classification tasks compared to batch normalization.

### 14.2 Important points to remember

- Reserve instance normalization for style-sensitive tasks like style transfer and image generation.
- It works independently of batch size similar to layer normalization.
- The next lesson covers group normalization that sits between instance and layer normalization.

### 14.3 Quick revision

Instance normalization normalizes each channel of each example independently keeping style information cleanly separated across images. The next lesson covers group normalization that normalizes small groups of channels together instead of one channel at a time.

