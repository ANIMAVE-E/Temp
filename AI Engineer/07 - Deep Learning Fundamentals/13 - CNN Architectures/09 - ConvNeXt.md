# ConvNeXt

*AI Engineer › Deep Learning Fundamentals › CNN Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/convnext

This module has covered a progression of architectures from LeNet through EfficientNet each addressing a specific limitation of what came before. ConvNeXt closes out the module by revisiting classic convolutional design with modern lessons applied.

![Classic CNN design modernized with ideas borrowed from transformers staying competitive as in ConvNeXt](../images/convnext/1785843466389-63932203.png)

*This is exactly what ConvNeXt does: it modernizes the classic CNN design using ideas borrowed from transformer architectures.*

---

## 1. Introduction

### 1.1 What is it?

ConvNeXt is a pure convolutional network published in 2022 by Zhuang Liu Saining Xie and colleagues at Meta AI (FAIR) and UC Berkeley in the paper A ConvNet for the 2020s. It starts from ResNet-50 and changes it step by step using design choices borrowed from vision transformers until it matches them in accuracy.

A vision transformer (ViT) is a different kind of image model. It cuts an image into small square patches (for example 16 by 16 pixels) and processes them with the attention based Transformer architecture that you will study in the Attention and Transformers modules later in this course. The Swin Transformer (2021) made this design hierarchical like a CNN and beat ResNets on most vision benchmarks. ConvNeXt asked whether the CNN itself was the problem or only its old design and training recipe.

### 1.2 Why does it exist?

By 2021 many people believed attention had made convolution obsolete for vision. The ConvNeXt authors noticed that transformers were being compared with ResNets trained with a 2015 recipe. When they gave ResNet-50 a modern training recipe alone its ImageNet top-1 accuracy rose from 76.1 to 78.8 percent without any change to the network.

They then modernised the architecture one change at a time. The final ConvNeXt-T reached 82.1 percent which beat Swin-T (81.3 percent) at similar compute while using only convolutions normalisation and simple MLP layers.

### 1.3 Why should you learn it?

ConvNeXt shows how a classic approach can remain competitive when systematically updated with modern techniques an important lesson for evaluating any established architecture.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A classic recipe updated with modern cooking techniques and better ingredients can taste just as good as or better than a trendy new dish. ConvNeXt applies this same idea modernizing a classic convolutional recipe rather than abandoning it entirely.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wonders whether they need to switch entirely to a newer transformer-based architecture or whether their existing convolutional approach could be updated to stay competitive. ConvNeXt directly demonstrates that careful modernization can keep convolutional networks competitive.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without ConvNeXt's systematic study it might have seemed like transformer-based approaches had made convolutional networks entirely obsolete for cutting-edge performance.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ConvNeXt | A modernised pure CNN that matches vision transformers. Sizes T S B L and XL |
| Vision transformer (ViT) | An image model that splits the image into patches and processes them with self attention |
| Patchify stem | A 4 by 4 convolution with stride 4 at the start that turns the image into non overlapping patches like a ViT |
| Inverted bottleneck | A block whose middle layer is 4 times wider than its input and output (as in MobileNetV2 and transformer MLPs) |
| Large depthwise kernel | A 7 by 7 depthwise convolution in every block giving each layer a wide view of the image |
| Layer normalisation | Normalising each position's channel vector instead of normalising over the batch as batch normalisation does |
| GELU | A smooth activation used in transformers and here in place of ReLU |

### 3.2 Fundamental principles

Transformer architectures covered in a later module became very successful. ConvNeXt asks what happens if a convolutional network borrows their best design ideas resulting in a modernized competitive convolutional design.

![Transformer architectures becoming very successful ConvNeXt asking what if a CNN borrowed their best design ideas and this resulting in a modernized competitive convolutional design](../images/convnext/1785766928845-288730195.png)

*This willingness to borrow good ideas across architecture families is exactly what makes ConvNeXt an interesting and instructive case study.*

The paper's roadmap from ResNet-50 to ConvNeXt-T has five groups of changes. Each was kept only if it helped accuracy at similar compute.

| Step | Change | ImageNet top-1 |
|---|---|---|
| Start | ResNet-50 with the original recipe | 76.1% |
| Training recipe | 300 epochs AdamW Mixup CutMix RandAugment label smoothing stochastic depth | 78.8% |
| Macro design | Stage ratio 3 3 9 3 instead of 3 4 6 3 and a 4 by 4 stride 4 patchify stem | 79.5% |
| ResNeXt-ify | Depthwise convolution and width 96 | 80.5% |
| Inverted bottleneck and large kernel | 4 times wider middle layer and depthwise 7 by 7 moved to the top of the block | 80.6% |
| Micro design | GELU fewer activations and norms layer normalisation separate downsampling layers | 82.0% |

The finished ConvNeXt-T reaches 82.1 percent and Swin-T reaches 81.3 percent at about 4.5 GFLOPs each. The biggest single jump came from the training recipe which is an important lesson. Compare models with the same recipe before blaming the architecture.

### 3.3 Important components

- Patchify stem. A 4 by 4 stride 4 convolution with 96 output channels replaces ResNet's 7 by 7 convolution and max pooling.
- Four stages with 3 3 9 and 3 blocks and 96 192 384 and 768 channels in ConvNeXt-T.
- ConvNeXt block. Depthwise 7 by 7 convolution then layer normalisation then a 1 by 1 expansion to 4 times the channels then GELU then a 1 by 1 projection back then a residual addition.
- Separate downsampling layers. Layer normalisation and a 2 by 2 stride 2 convolution between stages instead of a stride inside the residual block.
- Layer scale and stochastic depth. A small learnable per channel multiplier on each block's output and random block dropping during training help stability for the larger models.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The patchify stem turns a 224 by 224 image into a 56 by 56 grid with 96 channels.
> - Stage 1 applies 3 ConvNeXt blocks at 56 by 56.
> - A downsampling layer halves the size and doubles the channels and stage 2 applies 3 blocks at 28 by 28.
> - Stage 3 applies 9 blocks at 14 by 14 and stage 4 applies 3 blocks at 7 by 7 with 768 channels.
> - Global average pooling layer normalisation and a linear layer give the class scores.

### 4.2 Internal processing

Inside a block the 7 by 7 depthwise convolution mixes information across space separately for each channel. This plays the role that self attention plays in a Swin block. The two 1 by 1 layers then mix information across channels at each position which is exactly the MLP of a transformer block. The block is therefore a transformer block with attention replaced by a large depthwise convolution. Because it is still a convolution it keeps the built in assumptions that nearby pixels matter together and that a pattern means the same thing anywhere in the image.

### 4.3 Data flow

An image flows through the patchify stem and four stages. Resolution goes 56 then 28 then 14 then 7 while channels go 96 then 192 then 384 then 768. Each stage is a stack of ConvNeXt blocks with residual connections just like ResNet's four stages.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

ConvNeXt starts with a standard ResNet-style design then applies modern training and design improvements one by one ending with a strong modern convolutional architecture.

![Starting with a standard ResNet-style design applying modern training and design improvements one by one and ending with a strong modern convolutional architecture](../images/convnext/1785766930597-748589093.png)

*This step-by-step modernization process is exactly how ConvNeXt was systematically developed and validated.*

### 5.2 Component interaction

- ConvNeXt keeps ResNet's four stage residual layout from an earlier lesson as its foundation.
- Its block reuses the inverted bottleneck from MobileNetV2 and the depthwise convolution from MobileNet and EfficientNet covered in the previous lessons.
- Its stem layer normalisation GELU and stage ratio come from vision transformers which you will study properly in the Transformers module.
- It closes this module. The next module uses these backbones for real tasks starting with image classification.

### 5.3 Scalability considerations

ConvNeXt comes in several sizes that keep the same design and change width and depth. Numbers below are from TorchVision for ImageNet-1K training at 224 by 224.

| Model | Channels | Parameters | GFLOPs | Top-1 |
|---|---|---|---|---|
| ConvNeXt-T | 96 to 768 | 28.6M | 4.5 | 82.5% |
| ConvNeXt-S | 96 to 768 | 50.2M | 8.7 | 83.6% |
| ConvNeXt-B | 128 to 1024 | 88.6M | 15.4 | 84.1% |
| ConvNeXt-L | 192 to 1536 | 197.8M | 34.4 | 84.4% |

ConvNeXt-S has the same channels as T but 27 blocks in stage 3 instead of 9. When pretrained on the much larger ImageNet-22K dataset the bigger models gain more which is the same trend seen with vision transformers.

### 5.4 Where it fits in production

ConvNeXt is a strong modern backbone for classification detection and segmentation. Teams pick it when they want transformer level accuracy but also want plain convolutions that run well on almost every hardware and inference engine and handle any input size without special changes.

---

## 6. Examples

### 6.1 Beginner example

Place a ResNet bottleneck block and a ConvNeXt block next to each other at the same width and compare their parameters and output shapes.

```python
import torch
import torch.nn as nn

c = 96

resnet_bottleneck = nn.Sequential(
    nn.Conv2d(c, c // 4, 1, bias=False), nn.BatchNorm2d(c // 4), nn.ReLU(),
    nn.Conv2d(c // 4, c // 4, 3, padding=1, bias=False), nn.BatchNorm2d(c // 4), nn.ReLU(),
    nn.Conv2d(c // 4, c, 1, bias=False), nn.BatchNorm2d(c),
)

convnext_block = nn.Sequential(
    nn.Conv2d(c, c, 7, padding=3, groups=c),
    nn.GroupNorm(1, c),
    nn.Conv2d(c, 4 * c, 1),
    nn.GELU(),
    nn.Conv2d(4 * c, c, 1),
)

x = torch.rand(1, c, 56, 56)
for name, block in [("ResNet bottleneck", resnet_bottleneck), ("ConvNeXt block", convnext_block)]:
    params = sum(p.numel() for p in block.parameters())
    print(f"{name:18} output {tuple(block(x).shape)}  params {params}")
```

```text
ResNet bottleneck  output (1, 96, 56, 56)  params 10080
ConvNeXt block     output (1, 96, 56, 56)  params 79200
```

The ResNet block squeezes to a quarter of the channels in the middle and the ConvNeXt block expands to four times. The ConvNeXt block uses one normalisation and one activation where ResNet uses three of each. At the same width the ConvNeXt block has about eight times the parameters because of its wide middle layer. ConvNeXt balances this with fewer blocks in the early stages and a 4 by 4 stem. GroupNorm with one group is only a rough stand in here because it normalises over all channels and positions together. The real block normalises each pixel's channel vector on its own as section 7.1 shows.

### 6.2 Intermediate example

Inspect TorchVision's ConvNeXt-T to find every design choice from section 3.2 in the real model. weights=None builds it without a download.

```python
from torchvision.models import convnext_tiny

model = convnext_tiny(weights=None)
stem = model.features[0][0]
print("stem:", stem.kernel_size, "stride", stem.stride, "->", stem.out_channels, "channels")

for i in range(1, 8, 2):
    stage = model.features[i]
    block = stage[0].block
    print(f"stage {(i + 1) // 2}: {len(stage)} blocks, depthwise kernel {block[0].kernel_size}, "
          f"width {block[3].in_features} -> {block[3].out_features} -> {block[5].out_features}")

print("norm in block:", type(model.features[1][0].block[2]).__name__)
print("activation:", type(model.features[1][0].block[4]).__name__)
print("downsample:", model.features[2][1])
```

```text
stem: (4, 4) stride (4, 4) -> 96 channels
stage 1: 3 blocks, depthwise kernel (7, 7), width 96 -> 384 -> 96
stage 2: 3 blocks, depthwise kernel (7, 7), width 192 -> 768 -> 192
stage 3: 9 blocks, depthwise kernel (7, 7), width 384 -> 1536 -> 384
stage 4: 3 blocks, depthwise kernel (7, 7), width 768 -> 3072 -> 768
norm in block: LayerNorm
activation: GELU
downsample: Conv2d(96, 192, kernel_size=(2, 2), stride=(2, 2))
```

You can read off the patchify stem the 3 3 9 3 stage depths the 7 by 7 depthwise kernel the 4 times inverted bottleneck layer normalisation GELU and the separate 2 by 2 stride 2 downsampling layer.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The open source OpenCLIP project trained CLIP image and text models with ConvNeXt image encoders on the LAION dataset and published them on Hugging Face. They show that a ConvNeXt can replace a vision transformer even inside large multimodal models.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the real ConvNeXt block in PyTorch including channel wise layer normalisation and layer scale. Then the full ConvNeXt-T from TorchVision is run with random weights.

```python
import torch
import torch.nn as nn
from torchvision.models import convnext_tiny


class ConvNeXtBlock(nn.Module):
    def __init__(self, dim, layer_scale=1e-6):
        super().__init__()
        self.dwconv = nn.Conv2d(dim, dim, kernel_size=7, padding=3, groups=dim)
        self.norm = nn.LayerNorm(dim, eps=1e-6)
        self.pwconv1 = nn.Linear(dim, 4 * dim)
        self.act = nn.GELU()
        self.pwconv2 = nn.Linear(4 * dim, dim)
        self.gamma = nn.Parameter(layer_scale * torch.ones(dim))

    def forward(self, x):
        shortcut = x
        x = self.dwconv(x)
        x = x.permute(0, 2, 3, 1)
        x = self.pwconv2(self.act(self.pwconv1(self.norm(x))))
        x = self.gamma * x
        x = x.permute(0, 3, 1, 2)
        return shortcut + x


block = ConvNeXtBlock(96)
x = torch.rand(2, 96, 56, 56)
print("block output:", tuple(block(x).shape))

model = convnext_tiny(weights=None).eval()
with torch.no_grad():
    output = model(torch.rand(1, 3, 224, 224))
print("ConvNeXt-T output:", tuple(output.shape))
print("ConvNeXt-T parameters:", sum(p.numel() for p in model.parameters()))
```

```text
block output: (2, 96, 56, 56)
ConvNeXt-T output: (1, 1000)
ConvNeXt-T parameters: 28589128
```

### 7.2 Code explanation

- permute(0, 2, 3, 1) moves channels to the last dimension so nn.LayerNorm and nn.Linear act on each pixel's channel vector. A Linear layer applied this way is the same as a 1 by 1 convolution.
- pwconv1 expands 96 channels to 384 and pwconv2 projects back which is the inverted bottleneck.
- gamma is layer scale. It starts tiny (1e-6) so each new block begins close to an identity mapping which keeps training of deep models stable.
- convnext_tiny(weights=None) builds the 28.6M parameter model with random weights. For real use pass weights=ConvNeXt_Tiny_Weights.IMAGENET1K_V1 and use weights.transforms() for preprocessing.

### 7.3 Best coding practices

- Use pretrained ConvNeXt weights for transfer learning rather than training from scratch when possible.
- Compare ConvNeXt against both classic convolutional and transformer-based options for the specific task before committing to one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision. convnext_tiny small base and large with ImageNet weights.
- timm (PyTorch Image Models). ConvNeXt and ConvNeXt V2 with ImageNet-1K and ImageNet-22K weights.
- Hugging Face Transformers. ConvNextForImageClassification with checkpoints such as facebook/convnext-tiny-224.
- Keras. keras.applications.ConvNeXtTiny to ConvNeXtXLarge.

### 8.2 Frameworks

Most major deep learning frameworks provide pretrained ConvNeXt models making it easy to compare against other architectures covered in this module.

### 8.3 Tools

Benchmark comparison tools can directly show ConvNeXt's performance against ResNet EfficientNet and transformer-based models on standard datasets.

### 8.4 When to use each

Consider ConvNeXt when a modern competitive convolutional architecture is preferred over a transformer-based alternative covered in a later module.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Achieves accuracy competitive with modern transformer-based vision models.
- Retains the practical benefits of convolution like strong inductive biases for images.

### 9.2 Drawbacks

- The larger variants need a lot of compute and the full training recipe (300 epochs and heavy augmentation) is expensive to reproduce from scratch.
- Layer normalisation and 7 by 7 depthwise convolutions are less optimised than 3 by 3 convolutions with batch normalisation on some older accelerators so measure real latency.
- Vision transformers still scale better with very large pretraining datasets and fit more naturally into multimodal models that also process text.

### 9.3 Trade-offs

ConvNeXt trades some of ResNet's original simplicity for meaningfully improved accuracy closing much of the gap with transformer-based approaches while retaining convolution's practical advantages.

### 9.4 Common mistakes

- Assuming transformer-based architectures are always superior without comparing against a modernized convolutional option like ConvNeXt.
- Not taking advantage of pretrained ConvNeXt weights when transfer learning would save significant compute.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice considers ConvNeXt as a strong modern convolutional baseline when comparing architecture choices for a new computer vision task.

### 10.2 Optimization techniques

Study ConvNeXt's systematic modernization process as a template for updating other classic architectures with contemporary design lessons.

### 10.3 Performance recommendations

Compare ConvNeXt directly against both classic convolutional and transformer-based options on the specific task before finalizing an architecture choice.

---

## 11. Real Company Usage

### 11.1 Meta AI and UC Berkeley

ConvNeXt was developed at Meta AI (FAIR) with UC Berkeley and released openly in 2022. ConvNeXt V2 (2023) from Meta and KAIST added self supervised masked autoencoder pretraining and a global response normalisation layer.

### 11.2 OpenCLIP and LAION

The OpenCLIP project released CLIP models with ConvNeXt image encoders trained on LAION data. These are used for image search and as building blocks in research systems.

### 11.3 Hugging Face and timm

ConvNeXt checkpoints are among the standard vision backbones on the Hugging Face Hub and in timm which makes them easy to fine-tune for custom classification tasks.

### 11.4 Detection and segmentation toolkits

The ConvNeXt paper reported COCO detection with Mask R-CNN and Cascade Mask R-CNN and ADE20K segmentation with UperNet. Open source toolkits such as MMDetection and MMSegmentation provide these ConvNeXt configurations.

### 11.5 Production architecture

A typical setup fine-tunes a pretrained ConvNeXt-T or ConvNeXt-S as the backbone of a classifier detector or segmenter. It is a natural upgrade from ResNet-50 because the overall four stage layout and the feature map sizes are the same.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare ResNet EfficientNet and ConvNeXt on the same image classification task evaluating accuracy and compute cost together.

### 12.2 Step-by-step implementation

1. Load pretrained ResNet EfficientNet and ConvNeXt models.
2. Fine-tune each on the same image classification dataset.
3. Compare their accuracy parameter count and inference speed.
4. Discuss which architecture offers the best trade-off for the specific task and constraints.

### 12.3 Production-ready approach

A production-ready approach compares ConvNeXt against both classic convolutional and transformer-based alternatives empirically before finalizing a production architecture choice.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is fine-tuning ConvNeXt with an old ResNet recipe (plain SGD and few augmentations) and concluding it is no better. Use AdamW and the preprocessing from the weights enum. Another is assuming a newer architecture always wins without testing it on your own data.

### 13.2 Debugging techniques

If ConvNeXt underperforms expectations verify that pretrained weights and preprocessing steps match what the model expects.

### 13.3 Monitoring

Monitor accuracy and compute cost together when comparing ConvNeXt against alternative architectures for a production decision.

### 13.4 Logging

Log which architecture including specific variant was used alongside performance results for every experiment.

### 13.5 Security

ConvNeXt shares the usual image model risks. Adversarial examples can fool it and pretrained checkpoints should be downloaded only from trusted publishers. Prefer the safetensors format on Hugging Face because older pickle based checkpoint files can run code when loaded.

### 13.6 Cost optimization

Choosing between ConvNeXt and alternative architectures based on empirical accuracy-to-compute trade-offs helps optimize production deployment cost.

---

## 14. Summary

### 14.1 Key takeaways

- ConvNeXt modernizes a classic ResNet-style convolutional design with contemporary lessons.
- It achieves accuracy competitive with modern transformer-based vision models.
- It shows that classic architectural families can remain competitive when systematically updated.

### 14.2 Important points to remember

- Always compare architecture choices empirically rather than assuming newer is always better.
- ConvNeXt retains convolution's practical advantages while closing the gap with transformers.
- This closes out the CNN architectures covered in this module.

### 14.3 Quick revision

ConvNeXt modernises a ResNet with a better training recipe a patchify stem inverted bottlenecks large depthwise kernels layer normalisation and GELU and matches vision transformers while staying a pure CNN. This closes the module on CNN architectures. The next module begins with image classification where these backbones are put to work on real tasks.

