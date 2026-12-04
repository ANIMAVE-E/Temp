# EfficientNet

*AI Engineer › Deep Learning Fundamentals › CNN Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/efficientnet

The previous lesson covered MobileNet that hand-designed efficiency specifically for mobile devices. EfficientNet offers a more systematic principled way to balance efficiency and accuracy together rather than relying purely on manual design choices.

![Depth width and resolution scaled together in balance as in EfficientNet](../images/efficientnet/1785843464906-764957195.png)

*This is exactly what EfficientNet does: it scales a network's depth width and resolution together in careful balance.*

---

## 1. Introduction

### 1.1 What is it?

EfficientNet is a family of convolutional networks (B0 to B7) from Google Brain published by Mingxing Tan and Quoc Le at ICML 2019. All eight models come from one small baseline network B0 which is scaled up with a rule called compound scaling that grows depth width and input resolution together.

The baseline B0 was itself found by neural architecture search. It is built from MBConv blocks which are the MobileNetV2 inverted residual blocks from the previous lesson with squeeze and excitation and the SiLU (also called swish) activation added.

### 1.2 Why does it exist?

Before EfficientNet people scaled networks by hand and usually along one dimension. ResNet-18 to ResNet-152 only adds depth. Wide ResNet only adds width. Using a bigger image only adds resolution. Each of these helps at first but the gain flattens out quickly.

The EfficientNet paper showed that the three dimensions depend on each other. A higher resolution image has more fine detail so it needs more layers to grow the receptive field and more channels to capture the extra patterns. Scaling all three in a fixed balance gave much better accuracy per FLOP. EfficientNet-B7 reached 84.3 percent ImageNet top-1 while being 8.4 times smaller than the best previous CNN.

### 1.3 Why should you learn it?

EfficientNet's compound scaling idea provides a systematic reusable method for scaling any architecture making it broadly useful beyond just the specific EfficientNet models themselves.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Growing a business by only hiring more staff without also expanding the office space or budget proportionally quickly runs into problems. Growing every aspect together in balance tends to work much better. EfficientNet applies this same balanced growth philosophy to scaling a network.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a systematic reliable way to scale their model up or down for different compute budgets rather than guessing at architecture changes by hand. EfficientNet's compound scaling method provides exactly this kind of systematic approach.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a systematic scaling method teams would need to manually experiment with depth width and resolution changes separately an inefficient and less reliable process.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| EfficientNet | A family of CNNs B0 to B7 made by compound scaling one searched baseline |
| Compound scaling | Scaling depth by α^φ width by β^φ and resolution by γ^φ with one coefficient φ |
| Compound coefficient φ | A single number that says how much extra compute to spend. Each step of φ roughly doubles the FLOPs |
| MBConv block | Mobile inverted bottleneck convolution. The MobileNetV2 block plus squeeze and excitation |
| Squeeze and excitation (SE) | A tiny side branch that averages each channel to one number and learns a weight between 0 and 1 to rescale that channel |
| SiLU or swish | The activation x × sigmoid(x) used throughout EfficientNet |

### 3.2 Fundamental principles

A network can be scaled up in three ways depth how many layers width how many filters per layer and resolution how large the input image is. EfficientNet scales all three together.

![Depth how many layers width how many filters per layer and resolution how large the input image is all being three ways to scale a network up](../images/efficientnet/1785766843713-236292387.png)

*These three dimensions scaled independently in earlier architectures are exactly what EfficientNet learns to balance systematically.*

The rule is depth = α^φ width = β^φ and resolution = γ^φ with α = 1.2 β = 1.1 and γ = 1.15. These three numbers were found by a small grid search on B0 under the constraint α × β² × γ² ≈ 2. Width and resolution are squared because doubling the channels or doubling the image side both make a convolution about four times as expensive while doubling depth only doubles it. So every increase of φ by one roughly doubles the FLOPs.

### 3.3 Important components

- Baseline B0. Found by neural architecture search that rewarded both accuracy and low FLOPs (the same approach as MnasNet).
- MBConv blocks. Expand with 1 by 1 then depthwise 3 by 3 or 5 by 5 then squeeze and excitation then project with a linear 1 by 1 and add a skip when shapes match.
- Depth scaling. More MBConv blocks in each stage.
- Width scaling. More channels in every layer like the MobileNet width multiplier from the previous lesson.
- Resolution scaling. Larger input images from 224 by 224 for B0 up to 600 by 600 for B7.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Search for a small efficient baseline (B0) at 224 by 224.
> - Fix φ = 1 and grid search α β and γ such that α × β² × γ² ≈ 2. The paper found 1.2 1.1 and 1.15.
> - Keep α β and γ fixed and increase φ to create B1 B2 and so on up to B7.
> - Train each scaled model. Larger models also use more dropout and stronger augmentation.
> - Pick the smallest member of the family that meets your accuracy target.

### 4.2 Internal processing

Inside each MBConv block the squeeze and excitation branch averages every channel to a single number passes these numbers through two tiny linear layers and a sigmoid and multiplies each channel by its weight. This lets the network turn up useful channels and turn down useless ones for each image at very little cost. Stochastic depth (randomly skipping blocks during training) is also used to regularise the deeper models.

### 4.3 Data flow

A properly scaled input image flows through a network with depth and width both increased proportionally following the same compound scaling ratio throughout.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Scaling only one dimension hits diminishing returns quickly but scaling all three together in balance works better. This balanced approach is called compound scaling.

![Scaling only one dimension hitting diminishing returns quickly scaling all three together in balance working better and this balanced approach being called compound scaling](../images/efficientnet/1785766845134-131472322.png)

*This compound scaling principle is EfficientNet's core contribution and the reason it achieves strong accuracy for its compute budget.*

### 5.2 Component interaction

- EfficientNet builds on separable convolution covered in an earlier module similar to MobileNet covered in the previous lesson.
- Its compound scaling method could in principle be applied to other architectures covered throughout this module as well.
- ConvNeXt covered in the next lesson revisits classic convolutional design with modern lessons including insights from EfficientNet applied.

### 5.3 Scalability considerations

Compound scaling produces the family below. Resolutions are those from the paper and the other numbers are from TorchVision's ImageNet weights.

| Model | Resolution | Parameters | GFLOPs | Top-1 |
|---|---|---|---|---|
| B0 | 224 | 5.3M | 0.39 | 77.7% |
| B1 | 240 | 7.8M | 0.69 | 78.6% |
| B3 | 300 | 12.2M | 1.8 | 82.0% |
| B5 | 456 | 30.4M | 10.3 | 83.4% |
| B7 | 600 | 66.3M | 37.7 | 84.1% |
| ResNet-50 (for comparison) | 224 | 25.6M | 4.1 | 76.1% |

B0 beats the original ResNet-50 with a fifth of the parameters and a tenth of the FLOPs. Notice also that the gains shrink at the top. B5 to B7 more than triples the compute for less than one point.

### 5.4 Where it fits in production

EfficientNet is used when accuracy per FLOP matters such as on CPUs and edge devices and as the backbone of the EfficientDet detectors. On GPUs it is often slower than its FLOPs suggest because depthwise convolutions and large input images use a lot of memory bandwidth. EfficientNetV2 (2021) fixed much of this with fused MBConv blocks in the early layers and trains several times faster.

---

## 6. Examples

### 6.1 Beginner example

Compute the compound scaling multipliers yourself. FLOPs grow with depth × width² × resolution² so each step of φ should roughly double them.

```python
alpha, beta, gamma = 1.2, 1.1, 1.15

print("phi  depth  width  resolution  approx FLOPs vs B0")
for phi in range(0, 5):
    depth = alpha ** phi
    width = beta ** phi
    resolution = gamma ** phi
    flops = depth * width**2 * resolution**2
    print(f"{phi:>3}  {depth:5.2f}  {width:5.2f}  {round(224 * resolution):>10}  {flops:8.2f}x")
```

```text
phi  depth  width  resolution  approx FLOPs vs B0
  0   1.00   1.00         224      1.00x
  1   1.20   1.10         258      1.92x
  2   1.44   1.21         296      3.69x
  3   1.73   1.33         341      7.08x
  4   2.07   1.46         392     13.60x
```

The real B1 to B7 do not follow these numbers exactly because channel and layer counts must be whole numbers and the authors adjusted resolutions by hand. The rule is a guide not an exact recipe.

### 6.2 Intermediate example

Every TorchVision weights enum carries metadata about how the model was trained and evaluated. Reading it needs no download so you can compare the whole family before choosing one.

```python
from torchvision.models import get_model_weights

print("model             crop  params  GFLOPs  top-1")
for name in ["efficientnet_b0", "efficientnet_b2", "efficientnet_b4", "efficientnet_b6", "resnet50"]:
    weights = get_model_weights(name).IMAGENET1K_V1
    meta = weights.meta
    crop = weights.transforms().crop_size[0]
    params = meta["num_params"] / 1e6
    top1 = meta["_metrics"]["ImageNet-1K"]["acc@1"]
    print(f"{name:<16} {crop:>5}  {params:5.1f}M  {meta['_ops']:6.2f}  {top1:.1f}%")
```

```text
model             crop  params  GFLOPs  top-1
efficientnet_b0    224    5.3M    0.39  77.7%
efficientnet_b2    288    9.1M    1.09  80.6%
efficientnet_b4    380   19.3M    4.39  83.4%
efficientnet_b6    528   43.0M   19.07  84.0%
resnet50           224   25.6M    4.09  76.1%
```

The crop size column matters in practice. Each EfficientNet variant expects its own input size so the preprocessing must come from weights.transforms() and not from a fixed 224 by 224 pipeline.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's MediaPipe image classifier task recommends an EfficientNet-Lite0 model for on-device use and its object detector uses EfficientDet-Lite whose backbone is an EfficientNet. The Lite versions remove squeeze and excitation and use ReLU6 so they quantize well on phones.

---

## 7. Code Implementation

### 7.1 Complete implementation

First an MBConv block with squeeze and excitation and SiLU which is the building block of every EfficientNet. Then the full EfficientNet-B0 from TorchVision built with random weights.

```python
import torch
import torch.nn as nn
from torchvision.models import efficientnet_b0


class SqueezeExcite(nn.Module):
    def __init__(self, channels, reduced):
        super().__init__()
        self.fc1 = nn.Conv2d(channels, reduced, 1)
        self.fc2 = nn.Conv2d(reduced, channels, 1)

    def forward(self, x):
        scale = x.mean(dim=(2, 3), keepdim=True)
        scale = torch.sigmoid(self.fc2(nn.functional.silu(self.fc1(scale))))
        return x * scale


class MBConv(nn.Module):
    def __init__(self, in_channels, out_channels, expand=6, kernel=3, stride=1):
        super().__init__()
        hidden = in_channels * expand
        self.use_skip = stride == 1 and in_channels == out_channels
        self.block = nn.Sequential(
            nn.Conv2d(in_channels, hidden, 1, bias=False), nn.BatchNorm2d(hidden), nn.SiLU(),
            nn.Conv2d(hidden, hidden, kernel, stride, kernel // 2, groups=hidden, bias=False),
            nn.BatchNorm2d(hidden), nn.SiLU(),
            SqueezeExcite(hidden, max(1, in_channels // 4)),
            nn.Conv2d(hidden, out_channels, 1, bias=False), nn.BatchNorm2d(out_channels),
        )

    def forward(self, x):
        out = self.block(x)
        return x + out if self.use_skip else out


block = MBConv(40, 40, kernel=5)
x = torch.rand(2, 40, 28, 28)
print("MBConv output:", tuple(block(x).shape))

model = efficientnet_b0(weights=None).eval()
with torch.no_grad():
    output = model(torch.rand(1, 3, 224, 224))
print("B0 output shape:", tuple(output.shape))
print("B0 parameters:", sum(p.numel() for p in model.parameters()))
```

```text
MBConv output: (2, 40, 28, 28)
B0 output shape: (1, 1000)
B0 parameters: 5288548
```

### 7.2 Code explanation

- SqueezeExcite averages each channel over height and width then two 1 by 1 convolutions and a sigmoid produce one weight per channel that rescales x.
- MBConv expands channels by 6 filters depthwise with a 3 by 3 or 5 by 5 kernel applies squeeze and excitation and projects back with a linear 1 by 1 convolution. The skip is used when shapes match.
- efficientnet_b0(weights=None) builds the architecture with random weights and no download. It has the 5.3M parameters of the table in section 5.3. For real predictions pass weights=EfficientNet_B0_Weights.IMAGENET1K_V1 and use weights.transforms() for preprocessing.
- Larger variants such as efficientnet_b3 have the same structure with more blocks more channels and a larger expected input size.

### 7.3 Best coding practices

- Choose an EfficientNet variant that matches the available compute budget for the target deployment.
- Use pretrained EfficientNet weights for transfer learning rather than training from scratch when possible.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision. efficientnet_b0 to efficientnet_b7 and efficientnet_v2_s m and l with ImageNet weights.
- timm (PyTorch Image Models). EfficientNet EfficientNetV2 and EfficientNet-Lite with many weight sets.
- Keras. keras.applications.EfficientNetB0 to B7 and EfficientNetV2 models.
- MediaPipe and LiteRT. EfficientNet-Lite and EfficientDet-Lite models for on-device classification and detection.

### 8.2 Frameworks

Most major deep learning frameworks provide pretrained EfficientNet models making the family easily accessible for transfer learning.

### 8.3 Tools

Benchmark comparison tools can show EfficientNet's accuracy-versus-compute trade-off curve against other architectures covered in this module.

### 8.4 When to use each

Use EfficientNet when a well-balanced trade-off between accuracy and compute is desired choosing a specific variant based on the available budget.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Achieves strong accuracy for a given compute budget through systematic compound scaling.
- Provides a family of models at different sizes easy to match to available resources.

### 9.2 Drawbacks

- Finding the baseline B0 needed an expensive neural architecture search. The compound coefficients themselves came from a cheap grid search on B0.
- Low FLOPs do not always mean low latency. Depthwise convolutions and large inputs make EfficientNet slower on GPUs than a ResNet with more FLOPs.
- The larger variants need large input images (456 to 600 pixels) which uses a lot of training memory.

### 9.3 Trade-offs

EfficientNet trades some initial search complexity for a systematic reusable scaling method that generally outperforms naive single-dimension scaling approaches.

### 9.4 Common mistakes

- Scaling only one dimension like depth when compound scaling across all three would perform better.
- Choosing an EfficientNet variant larger than necessary for the available compute budget.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice considers EfficientNet or similar compound-scaled architectures when a strong accuracy-to-compute ratio is a priority.

### 10.2 Optimization techniques

Choose the smallest EfficientNet variant that meets accuracy requirements rather than defaulting to the largest available.

### 10.3 Performance recommendations

Use pretrained EfficientNet weights and fine-tune for the specific task rather than training from scratch to save significant compute.

---

## 11. Real Company Usage

### 11.1 Google Brain

EfficientNet was published by Google Brain in 2019 and EfficientNetV2 in 2021 with open source code and weights in the TensorFlow model garden.

### 11.2 EfficientDet

Google's EfficientDet object detectors (2020) use EfficientNet backbones with a BiFPN feature network and apply the same compound scaling idea to the whole detector.

### 11.3 MediaPipe on-device tasks

MediaPipe's image classification task ships EfficientNet-Lite models and its object detection task ships EfficientDet-Lite models for Android iOS and the web.

### 11.4 Kaggle competitions

Between 2019 and 2021 EfficientNet backbones appeared in many winning Kaggle computer vision solutions. For example the first place team in the 2020 SIIM-ISIC melanoma classification competition used an ensemble of EfficientNet models.

### 11.5 Production architecture

In production EfficientNet is usually used as a pretrained backbone that is fine-tuned. Teams pick the smallest variant that meets their accuracy target and remember to serve it at its own input resolution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare accuracy and compute cost across several EfficientNet variants on the same image classification task.

### 12.2 Step-by-step implementation

1. Load several EfficientNet variants of different sizes.
2. Fine-tune each on the same image classification dataset.
3. Record accuracy and parameter count for each variant.
4. Discuss the trade-off curve between accuracy and compute cost across the family.

### 12.3 Production-ready approach

A production-ready approach chooses the smallest EfficientNet variant that meets accuracy requirements for the specific deployment budget.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is feeding every EfficientNet variant 224 by 224 images. B3 expects 300 and B7 expects 600 so a fixed pipeline quietly loses accuracy. Another is choosing a larger variant than needed which wastes compute for a fraction of a point.

### 13.2 Debugging techniques

If an EfficientNet model is too slow for deployment try a smaller variant in the family rather than modifying the architecture manually.

### 13.3 Monitoring

Monitor accuracy versus compute cost across variants to select the most appropriate one for a given deployment.

### 13.4 Logging

Log which EfficientNet variant was used alongside accuracy and resource usage for easier comparison across experiments.

### 13.5 Security

EfficientNet classifiers share the usual CNN risks. Adversarial examples can flip predictions with invisible pixel changes and pretrained checkpoints should be loaded only from trusted sources. On-device EfficientNet-Lite models can also be copied out of an app so do not treat the model file as a secret.

### 13.6 Cost optimization

Choosing the right EfficientNet variant directly optimizes the trade-off between accuracy and compute cost for a given deployment budget.

---

## 14. Summary

### 14.1 Key takeaways

- EfficientNet scales depth width and resolution together using compound scaling.
- This systematic balanced scaling achieves better results than scaling any single dimension alone.
- It provides a family of models at different sizes easy to match to available compute.

### 14.2 Important points to remember

- Choose the smallest variant that meets accuracy requirements for the deployment budget.
- Compound scaling could in principle be applied to other architectures as well.
- The next lesson covers ConvNeXt that revisits classic convolutional design with modern lessons applied.

### 14.3 Quick revision

EfficientNet systematically scales depth width and resolution together through compound scaling achieving a strong balance between accuracy and compute cost. The next lesson covers ConvNeXt that revisits classic convolutional design applying modern lessons learned from architectures throughout this module.

