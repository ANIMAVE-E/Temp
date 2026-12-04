# Group Normalization

*AI Engineer › Deep Learning Fundamentals › Normalization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/group-normalization

The previous lesson covered instance normalization that normalizes one channel at a time. Group normalization takes a middle path normalizing small groups of channels together instead of either all channels or just one.

![Channels split into small groups each normalized independently sitting between instance and layer normalization](../images/group-normalization/1785843197555-812459301.png)

*This is exactly what group normalization does: it normalizes within small groups of channels a middle ground between batch and layer norm.*

---

## 1. Introduction

### 1.1 What is it?

Group normalization divides a layer's channels into G groups and normalizes each group together independently for each example without relying on batch statistics. Yuxin Wu and Kaiming He at Facebook AI Research introduced it in 2018. Their default is G equal to 32.

### 1.2 Why does it exist?

Object detection and segmentation models work on large images so each GPU often holds only one or two images. Batch normalization breaks down at that size. Layer normalization treats all channels as one group and instance normalization treats every channel alone and neither matches batch normalization on convolutional networks. Grouping related channels gives the batch independence of both with accuracy much closer to batch normalization.

### 1.3 Why should you learn it?

Group normalization is especially useful when batch sizes must be small such as in tasks with very large images or limited memory common in production computer vision systems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Organizing a large team into small working groups often balances coordination better than either having every person work completely alone or forcing the entire team to coordinate on everything together. Group normalization applies this same middle-ground grouping to a layer's channels.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a large image model with very limited memory can only use small batch sizes making batch normalization unreliable. Group normalization solves this since it never depends on batch size at all.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without group normalization teams with memory constraints forcing small batch sizes would have fewer good normalization options for convolutional architectures.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Group normalization | Normalizing a group of channels together independently for each example |
| Channel group | A fixed size subset of a layer's channels normalized together. With 64 channels and 32 groups each group has 2 channels |
| num_groups | The G hyperparameter. G equal to 1 gives layer normalization and G equal to the channel count gives instance normalization |
| Batch independence | Not requiring statistics from other examples in the batch |

### 3.2 Fundamental principles

Layer normalization treats all channels together and instance normalization treats every channel completely alone. Group normalization sits between the two normalizing a small fixed-size group of channels together.

![Layer normalization treating all channels together instance normalization treating each channel completely alone and group normalization sitting between the two](../images/group-normalization/1785763416305-199623663.png)

*This position between the two extremes is exactly why group normalization is described as a flexible middle ground.*

### 3.3 Important components

- The number of groups a hyperparameter controlling how many channels are normalized together.
- Per-example statistics calculated independently for each example similar to layer and instance normalization.
- Batch independence shared with layer and instance normalization covered in the previous two lessons.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a number of groups to divide a layer's channels into.
> - For each example divide its channels into these groups.
> - Calculate mean and variance within each group and normalize accordingly.
> - Apply a learnable scale and shift similar to batch and layer normalization covered in earlier lessons.

### 4.2 Internal processing

For input of shape N by C by H by W group normalization reshapes it to N by G by (C / G times H times W). It computes one mean and variance per row which means per example per group. It normalizes with (x - mean) / sqrt(variance + epsilon) and reshapes back. Finally it applies a gamma and beta for each of the C channels.

Like layer and instance normalization there are no running statistics. The layer computes the same thing in training and in inference and the result for one image never depends on other images in the batch.

### 4.3 Data flow

Each example's channels flow through the group-based normalization step independently with statistics calculated fresh for each example's own channel groups.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Batch normalization struggles with very small batches. Group normalization never uses batch statistics at all so it works equally well at any batch size.

![Batch normalization struggling with very small batches group normalization never using batch statistics at all and it working equally well at any batch size](../images/group-normalization/1785763417785-157019111.png)

*This batch size independence is the primary practical advantage group normalization offers over batch normalization.*

### 5.2 Component interaction

- Group normalization generalizes both layer normalization and instance normalization covered in the previous two lessons as special cases of grouping.
- Weight normalization covered next takes a different approach entirely normalizing weights rather than activations.
- It is often used as a drop-in alternative to batch normalization in memory-constrained convolutional architectures.

### 5.3 Scalability considerations

Group normalization scales well to any batch size including very small batches making it well suited to memory-constrained training setups.

### 5.4 Where it fits in production

Group normalization is used in production computer vision systems where memory constraints force small batch sizes such as with very high resolution images.

---

## 6. Examples

### 6.1 Beginner example

Split six channels into three groups by hand using reshape and check that it matches nn.GroupNorm. Each group holds 2 channels of 4 by 4 pixels which is 32 values.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
x = torch.randn(1, 6, 4, 4) * 5 + 3

G = 3
xg = x.reshape(1, G, -1)
mean = xg.mean(dim=2, keepdim=True)
var = xg.var(dim=2, keepdim=True, unbiased=False)
manual = ((xg - mean) / torch.sqrt(var + 1e-5)).reshape_as(x)

gn = nn.GroupNorm(num_groups=G, num_channels=6)
print("values per group:", xg.shape[2])
print("manual matches PyTorch:", torch.allclose(manual, gn(x), atol=1e-5))
```

Output:

```python
values per group: 32
manual matches PyTorch: True
```

### 6.2 Intermediate example

Confirm the two special cases from this module. One group gives layer normalization over channels and pixels. One channel per group gives instance normalization. Also check batch independence and the error for a bad group count.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
x = torch.randn(2, 8, 5, 5)

one_group = nn.GroupNorm(1, 8, affine=False)(x)
layer_norm = F.layer_norm(x, x.shape[1:])
print("GroupNorm with 1 group equals LayerNorm:", torch.allclose(one_group, layer_norm, atol=1e-5))

per_channel = nn.GroupNorm(8, 8, affine=False)(x)
instance_norm = F.instance_norm(x)
print("GroupNorm with 8 groups equals InstanceNorm:", torch.allclose(per_channel, instance_norm, atol=1e-5))

gn = nn.GroupNorm(4, 8)
print("GroupNorm same for image alone and in batch:", torch.allclose(gn(x[:1]), gn(x)[:1], atol=1e-6))

try:
    nn.GroupNorm(5, 8)
except ValueError as e:
    print("Error:", e)
```

Output:

```python
GroupNorm with 1 group equals LayerNorm: True
GroupNorm with 8 groups equals InstanceNorm: True
GroupNorm same for image alone and in batch: True
Error: num_channels (8) must be divisible by num_groups (5)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the original paper a ResNet-50 trained on ImageNet with only 2 images per GPU had about 10.6 percent lower error with group normalization than with batch normalization. Stable Diffusion's U-Net and VAE use GroupNorm with 32 groups in their residual blocks because diffusion training often runs with small per GPU batches.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using group normalization with PyTorch.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
group_norm = nn.GroupNorm(num_groups=4, num_channels=16)

X = torch.rand(2, 16, 32, 32)
normalized = group_norm(X)

groups = normalized.reshape(2, 4, -1)
print("Normalized shape:", tuple(normalized.shape))
print("Mean of each group in image 0:", [round(v, 3) + 0.0 for v in groups[0].mean(dim=1).tolist()])
print("Std of each group in image 0:", [round(v, 3) for v in groups[0].std(dim=1, unbiased=False).tolist()])
print("Learnable parameters:", sum(p.numel() for p in group_norm.parameters()))
```

Output:

```python
Normalized shape: (2, 16, 32, 32)
Mean of each group in image 0: [0.0, 0.0, 0.0, 0.0]
Std of each group in image 0: [1.0, 1.0, 1.0, 1.0]
Learnable parameters: 32
```

### 7.2 Code explanation

- nn.GroupNorm(num_groups=4, num_channels=16) divides the sixteen channels into four groups of four channels each and normalizes each group of each image independently.
- reshape(2, 4, -1) puts each group's 4 times 32 times 32 values in one row so we can check that every group has mean 0 and standard deviation 1.
- The 32 learnable parameters are 16 gammas and 16 betas. They are per channel not per group.
- This works even with the small batch size of two shown here unlike batch normalization.

### 7.3 Best coding practices

- Choose a number of groups that divides evenly into the total channel count. PyTorch raises a ValueError otherwise.
- Start with 32 groups as in the paper or a fixed 16 channels per group when channel counts are small.
- Consider group normalization whenever memory constraints force small batch sizes in convolutional architectures.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.GroupNorm and the functional F.group_norm.
- Keras providing a built in keras.layers.GroupNormalization layer with a groups argument.

### 8.2 Frameworks

Most major frameworks provide group normalization as a standard easily configurable layer type.

### 8.3 Tools

Model architecture visualization tools can show how channels are divided into groups for normalization.

### 8.4 When to use each

Use group normalization when batch sizes are forced to be small in convolutional architectures. Use batch normalization covered earlier in this module when large stable batches are available.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Works equally well at any batch size including very small batches.
- Often performs closer to batch normalization than instance normalization does for convolutional tasks.

### 9.2 Drawbacks

- Requires choosing the number of groups an extra hyperparameter to tune.
- Can still underperform batch normalization when large stable batches are actually available.

### 9.3 Trade-offs

Group normalization trades the potential extra performance of batch normalization at large batch sizes for reliable batch-size-independent behavior.

### 9.4 Common mistakes

- Choosing a number of groups that does not divide evenly into the channel count.
- Defaulting to group normalization even when large stable batches are available missing out on batch normalization's potential advantage there.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reaches for group normalization specifically when memory constraints limit batch size in convolutional architectures.

### 10.2 Optimization techniques

Experiment with different group counts and compare validation performance to find the best setting for the specific task.

### 10.3 Performance recommendations

Use group normalization as a reliable fallback whenever batch normalization is not practical due to small batch sizes.

---

## 11. Real Company Usage

### 11.1 Meta

Group normalization was introduced by Yuxin Wu and Kaiming He at Facebook AI Research now Meta AI in 2018. Meta's Detectron2 detection library offers GN as a normalization option for Mask R-CNN backbones and heads.

### 11.2 Stability AI

Stable Diffusion's U-Net and autoencoder use GroupNorm with 32 groups throughout. The Hugging Face diffusers library exposes this as the norm_num_groups setting.

### 11.3 Medical imaging

3D segmentation networks for CT and MRI scans often fit only one or two volumes per GPU. Frameworks such as MONAI let these networks use group or instance normalization instead of batch normalization for this reason.

### 11.4 Production architecture

Group normalization appears in detection segmentation and diffusion models where each GPU holds only a few large images.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a convolutional model using group normalization against one using batch normalization at a very small batch size.

### 12.2 Step-by-step implementation

1. Build a small convolutional network architecture.
2. Train it with batch normalization using a very small batch size such as two.
3. Train an identical network with group normalization instead.
4. Compare training stability and final performance between the two versions.

### 12.3 Production-ready approach

A production-ready approach uses group normalization as a reliable default whenever batch size is constrained by memory limits.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing a number of groups that does not evenly divide the channel count that causes an error when building the layer.

### 13.2 Debugging techniques

If a model with a small batch size trains unstably try replacing batch normalization with group normalization as a first troubleshooting step.

### 13.3 Monitoring

Monitor activation statistics across groups to confirm group normalization is keeping them stable across training.

### 13.4 Logging

Log the number of groups used alongside training and validation results for easier comparison across experiments.

### 13.5 Security

Group normalization has no special security concern. Because statistics come from one example only a request's output cannot be influenced by other requests batched with it.

### 13.6 Cost optimization

Group normalization allows training with smaller batch sizes that can reduce memory costs without sacrificing normalization quality.

---

## 14. Summary

### 14.1 Key takeaways

- Group normalization normalizes small groups of channels together independently for each example.
- It works equally well at any batch size unlike batch normalization.
- It sits between layer normalization and instance normalization as a flexible middle ground.

### 14.2 Important points to remember

- Choose a number of groups that evenly divides the channel count.
- Use group normalization when memory constraints force small batch sizes.
- The next lesson covers weight normalization that normalizes weights instead of activations.

### 14.3 Quick revision

Group normalization normalizes small groups of channels together working equally well at any batch size sitting between layer and instance normalization. The next lesson covers weight normalization that normalizes the weights themselves instead of activations.

