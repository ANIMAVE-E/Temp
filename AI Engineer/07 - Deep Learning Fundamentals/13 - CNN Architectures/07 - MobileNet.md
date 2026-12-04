# MobileNet

*AI Engineer › Deep Learning Fundamentals › CNN Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/mobilenet

The previous lesson covered DenseNet which squeezes more accuracy out of each parameter through dense connections. MobileNet changes the goal. It is built to run fast on phones and other small devices even if that costs some accuracy.

![A standard convolution replaced by depthwise separable convolutions efficient enough for mobile devices as in MobileNet](../images/mobilenet/1785843463377-888348714.png)

*This is exactly what MobileNet does: it replaces standard convolutions with a much more efficient alternative suited to mobile devices.*

---

## 1. Introduction

### 1.1 What is it?

MobileNet is a family of convolutional architectures from Google designed to run efficiently on mobile phones and other resource constrained devices. Its core trick is to replace almost every standard convolution with a depthwise separable convolution which you met in the depthwise and separable convolution lessons of the CNN module.

There are four main versions. MobileNetV1 (Howard and colleagues 2017) introduced the depthwise separable design with width and resolution multipliers. MobileNetV2 (2018) added inverted residual blocks with linear bottlenecks. MobileNetV3 (2019) was tuned with neural architecture search and added squeeze and excitation and the hard swish activation. MobileNetV4 (2024) added a universal inverted bottleneck block aimed at many kinds of mobile chips.

### 1.2 Why does it exist?

VGG ResNet and DenseNet from the earlier lessons need billions of multiply add operations per image. VGG-16 needs about 15.5 GFLOPs and ResNet-50 about 4.1. A phone app that runs a camera feature 30 times a second on battery cannot afford that. It also cannot always send images to a server because of latency privacy and network cost.

MobileNetV1 needed only about 569 million multiply adds and 4.2 million parameters for 70.6 percent ImageNet top-1 accuracy which is close to VGG-16 at around a thirtieth of the compute.

### 1.3 Why should you learn it?

MobileNet is essential for understanding how to deploy computer vision models on real-world devices a common and important practical requirement.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Packing for a backpacking trip requires choosing lightweight compact gear rather than the heaviest most feature-rich equipment available. MobileNet applies this same lightweight compact philosophy to designing a network for phones.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to run a computer vision feature directly on a user's phone without relying on a server but their existing model is far too large and slow. MobileNet directly solves this by being specifically designed for exactly this constraint.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without architectures like MobileNet running real-time computer vision directly on phones and similar devices would be impractical for most applications.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| MobileNet | A family of efficient CNNs (V1 to V4) from Google for mobile and edge devices |
| Depthwise convolution | One 3 by 3 filter per input channel. It filters each channel spatially but does not mix channels |
| Pointwise convolution | A 1 by 1 convolution that mixes channels at each pixel |
| Depthwise separable convolution | A depthwise convolution followed by a pointwise convolution. It replaces one standard convolution at a fraction of the cost |
| Width multiplier α | A number such as 1.0 0.75 0.5 or 0.25 that scales the channels of every layer. Compute and parameters shrink roughly by α squared |
| Resolution multiplier ρ | Using a smaller input such as 160 by 160 instead of 224 by 224. Compute shrinks roughly by ρ squared |
| Inverted residual block | The MobileNetV2 block. Expand channels with 1 by 1 then depthwise 3 by 3 then project back down with a linear 1 by 1 and add a skip when shapes match |

### 3.2 Fundamental principles

VGG ResNet and DenseNet were designed mainly for maximum accuracy. Phones and edge devices have limited compute memory and battery so a different priority is needed efficiency first.

![VGG ResNet and DenseNet being designed mainly for maximum accuracy phones and edge devices having limited compute memory and battery and a different priority being needed efficiency first](../images/mobilenet/1785766760299-833820568.png)

*This priority shift toward efficiency is the entire motivation behind MobileNet's design.*

The saving is easy to compute. For a K by K kernel with M input channels and N output channels on an H by W feature map a standard convolution costs K × K × M × N × H × W multiply adds. A depthwise separable convolution costs K × K × M × H × W for the depthwise part plus M × N × H × W for the pointwise part. The ratio is 1/N + 1/K². With K = 3 and N in the hundreds that is about 8 to 9 times cheaper.

### 3.3 Important components

- Depthwise separable convolution. Used in place of nearly every standard convolution. Each part is followed by batch normalization and ReLU in V1.
- Width multiplier α. Thins every layer uniformly so one design gives a whole range of model sizes.
- Resolution multiplier ρ. Runs the same network on smaller images for a further saving.
- Inverted residual with linear bottleneck (V2 onwards). A ReLU6 is used inside the block but the final projection has no activation because ReLU on a narrow layer throws away information.
- Squeeze and excitation and hard swish (V3). Small additions that improve accuracy at very low cost on phone hardware.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a regular 3 by 3 stride 2 convolution on the image.
> - Stack depthwise separable blocks (V1) or inverted residual blocks (V2 and V3). Some use stride 2 to halve the size while channels grow.
> - Pick the width multiplier and input resolution that meet the latency budget of the target device.
> - End with global average pooling and a linear classifier or use the network as the backbone of a detector or segmenter.
> - Convert and usually quantize the model for an on-device runtime such as LiteRT Core ML or ExecuTorch and measure speed on the real phone.

### 4.2 Internal processing

In MobileNetV1 about 95 percent of the compute sits in the 1 by 1 pointwise convolutions. That is good news because 1 by 1 convolutions are just matrix multiplications which phone CPUs GPUs and neural accelerators run very efficiently.

MobileNetV2 flips the ResNet bottleneck. ResNet squeezes channels then expands. A V2 block expands a thin input by a factor of 6 does the cheap depthwise filtering in the wide space and then projects back to a thin output. The skip connection joins the thin ends so the tensors that move between blocks stay small which saves memory bandwidth.

### 4.3 Data flow

An image enters a regular stem convolution and then flows through a stack of depthwise separable or inverted residual blocks. Height and width shrink from 224 to 7 while channels grow. Global average pooling then gives one vector and a final linear layer outputs the class scores.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Using separable convolution instead of standard convolution results in far fewer calculations per layer producing a model small and fast enough for phones.

![Separable convolution instead of standard convolution resulting in far fewer calculations per layer and producing a model small and fast enough for phones](../images/mobilenet/1785766761768-165752466.png)

*This dramatic efficiency gain from separable convolution covered in an earlier module is the entire foundation of MobileNet's design.*

### 5.2 Component interaction

- MobileNet builds directly on separable convolution covered in an earlier module as its core building block.
- It prioritizes efficiency differently from VGG ResNet and DenseNet all covered in earlier lessons that focus primarily on accuracy.
- EfficientNet covered in the next lesson offers a more systematic way to balance efficiency and accuracy compared to MobileNet's hand-designed approach.

### 5.3 Scalability considerations

The multipliers and later versions give a smooth range of sizes. Figures below are from TorchVision for ImageNet top-1 at 224 by 224.

| Model | Parameters | GFLOPs | Top-1 |
|---|---|---|---|
| MobileNetV2 | 3.5M | 0.30 | 72.2% |
| MobileNetV3 Small | 2.5M | 0.06 | 67.7% |
| MobileNetV3 Large | 5.5M | 0.22 | 75.3% |
| ResNet-50 (for comparison) | 25.6M | 4.1 | 80.9% |

MobileNetV3 Large uses about one nineteenth of ResNet-50's compute. The accuracy gap is real but for many phone features such as scene detection or a first pass filter it is acceptable.

### 5.4 Where it fits in production

MobileNet is very often used as a backbone rather than as a classifier on its own. SSDLite with a MobileNet backbone is a classic on-device object detector and DeepLabV3 or LR-ASPP with MobileNetV3 is used for real time segmentation such as background blur.

---

## 6. Examples

### 6.1 Beginner example

Count the parameters and multiply adds of one standard 3 by 3 convolution and of its depthwise separable replacement on a 56 by 56 feature map with 128 input and 128 output channels.

```python
import torch
import torch.nn as nn

M, N, K, H, W = 128, 128, 3, 56, 56

standard = nn.Conv2d(M, N, K, padding=1, bias=False)
depthwise = nn.Conv2d(M, M, K, padding=1, groups=M, bias=False)
pointwise = nn.Conv2d(M, N, 1, bias=False)

x = torch.rand(1, M, H, W)
assert standard(x).shape == pointwise(depthwise(x)).shape

std_params = standard.weight.numel()
sep_params = depthwise.weight.numel() + pointwise.weight.numel()
std_madds = K * K * M * N * H * W
sep_madds = K * K * M * H * W + M * N * H * W

print("standard params: ", std_params, " multiply adds:", std_madds)
print("separable params:", sep_params, " multiply adds:", sep_madds)
print(f"saving: {std_madds / sep_madds:.1f}x  formula 1/(1/N + 1/K^2) = {1 / (1 / N + 1 / K**2):.1f}x")
```

```text
standard params:  147456  multiply adds: 462422016
separable params: 17536  multiply adds: 54992896
saving: 8.4x  formula 1/(1/N + 1/K^2) = 8.4x
```

### 6.2 Intermediate example

Now the width multiplier. TorchVision's mobilenet_v2 accepts width_mult. Parameters shrink by roughly α squared in the body of the network. The final classifier layer still has 1000 outputs so the total shrinks a little less than α squared.

```python
from torchvision.models import mobilenet_v2

for alpha in [1.0, 0.75, 0.5, 0.35]:
    model = mobilenet_v2(weights=None, width_mult=alpha)
    body = sum(p.numel() for p in model.features.parameters()) / 1e6
    total = sum(p.numel() for p in model.parameters()) / 1e6
    print(f"alpha {alpha:<4}  body {body:.2f}M  total {total:.2f}M")
```

```text
alpha 1.0   body 2.22M  total 3.50M
alpha 0.75  body 1.36M  total 2.64M
alpha 0.5   body 0.69M  total 1.97M
alpha 0.35  body 0.40M  total 1.68M
```

Going from 1.0 to 0.5 cuts the body from 2.22M to 0.69M parameters which is about 31 percent. That is close to the α squared value of 25 percent. It is not exact because TorchVision keeps the last 1280 channel layer at full width when α is below 1. Always check accuracy too. At α = 0.35 the network becomes too thin for many tasks.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The official TensorFlow Lite (now LiteRT) object detection example apps for Android and iOS shipped with a quantized SSD MobileNet model that runs live on the phone camera feed. Its segmentation example used DeepLabV3 with a MobileNetV2 backbone.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here are the two key MobileNet blocks in PyTorch with batch normalization: the V1 depthwise separable block and the V2 inverted residual block.

```python
import torch
import torch.nn as nn


class DepthwiseSeparable(nn.Module):
    def __init__(self, in_channels, out_channels, stride=1):
        super().__init__()
        self.block = nn.Sequential(
            nn.Conv2d(in_channels, in_channels, 3, stride=stride, padding=1, groups=in_channels, bias=False),
            nn.BatchNorm2d(in_channels), nn.ReLU(),
            nn.Conv2d(in_channels, out_channels, 1, bias=False),
            nn.BatchNorm2d(out_channels), nn.ReLU(),
        )

    def forward(self, x):
        return self.block(x)


class InvertedResidual(nn.Module):
    def __init__(self, in_channels, out_channels, stride=1, expand=6):
        super().__init__()
        hidden = in_channels * expand
        self.use_skip = stride == 1 and in_channels == out_channels
        self.block = nn.Sequential(
            nn.Conv2d(in_channels, hidden, 1, bias=False), nn.BatchNorm2d(hidden), nn.ReLU6(),
            nn.Conv2d(hidden, hidden, 3, stride=stride, padding=1, groups=hidden, bias=False),
            nn.BatchNorm2d(hidden), nn.ReLU6(),
            nn.Conv2d(hidden, out_channels, 1, bias=False), nn.BatchNorm2d(out_channels),
        )

    def forward(self, x):
        out = self.block(x)
        return x + out if self.use_skip else out


model = nn.Sequential(
    nn.Conv2d(3, 32, 3, stride=2, padding=1, bias=False), nn.BatchNorm2d(32), nn.ReLU(),
    DepthwiseSeparable(32, 64),
    InvertedResidual(64, 24, stride=2),
    InvertedResidual(24, 24),
    nn.AdaptiveAvgPool2d(1), nn.Flatten(), nn.Linear(24, 10),
)

image = torch.rand(1, 3, 224, 224)
print("output shape:", tuple(model(image).shape))
print("parameters:", sum(p.numel() for p in model.parameters()))
```

```text
output shape: (1, 10)
parameters: 51370
```

### 7.2 Code explanation

- groups=in_channels makes the 3 by 3 convolution depthwise so each channel has its own filter. The following 1 by 1 convolution is the pointwise step.
- InvertedResidual first expands channels by 6 with a 1 by 1 convolution then filters depthwise then projects down with a 1 by 1 convolution that has no activation (the linear bottleneck).
- The skip connection is only used when stride is 1 and the channel count does not change exactly like the identity shortcut in ResNet.
- The whole toy model has about 51 thousand parameters. A single standard 3 by 3 convolution from 64 to 384 channels (the expanded width inside the first inverted block) would need about 221 thousand on its own.

### 7.3 Best coding practices

- Choose an appropriate width multiplier based on the target device's actual capabilities.
- Benchmark inference speed directly on the target device since compute characteristics vary significantly across hardware.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision. mobilenet_v2 mobilenet_v3_small and mobilenet_v3_large plus SSDLite and LR-ASPP models built on them.
- timm (PyTorch Image Models). Includes MobileNetV4 and many other efficient backbones.
- Keras. keras.applications.MobileNet MobileNetV2 and MobileNetV3Small and Large.
- LiteRT (the new name of TensorFlow Lite since 2024) Core ML Tools ExecuTorch and ONNX Runtime Mobile for running the converted model on phones.

### 8.2 Frameworks

A typical path is to train or fine-tune in PyTorch or Keras then export to an on-device format. LiteRT is used on Android and many embedded boards. Core ML is used on iPhone and Mac. ExecuTorch is PyTorch's own on-device runtime. Most of these also support 8 bit integer quantization which shrinks the model about four times and is covered in the Quantization lessons.

### 8.3 Tools

Mobile profiling tools can measure actual inference speed and battery usage on target devices essential for validating MobileNet deployments.

### 8.4 When to use each

Use MobileNet or similar efficient architectures whenever deploying computer vision directly on phones or other resource-constrained devices.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Runs efficiently on phones and other resource-constrained devices.
- Scales smoothly to different device capabilities using width and resolution multipliers.

### 9.2 Drawbacks

- Generally achieves somewhat lower accuracy than larger architectures like ResNet on the same task.
- Requires careful tuning of its scaling multipliers to balance accuracy and efficiency for a specific device.

### 9.3 Trade-offs

MobileNet trades some raw accuracy for dramatically improved efficiency a trade-off well justified whenever on-device deployment is a hard requirement.

### 9.4 Common mistakes

- Using a full-size architecture like VGG or ResNet for on-device deployment when MobileNet would be far more appropriate.
- Not tuning width and resolution multipliers appropriately for the specific target device.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses MobileNet or similar efficient architectures as the default choice for on-device computer vision applications.

### 10.2 Optimization techniques

Tune width and resolution multipliers based on the specific accuracy and speed requirements of the target application.

### 10.3 Performance recommendations

Benchmark on real target hardware rather than relying solely on parameter counts since actual device performance can vary.

---

## 11. Real Company Usage

### 11.1 Google research

All four MobileNet versions were published by Google researchers (V1 2017 V2 2018 V3 2019 V4 2024) with open weights. MobileNetV3 was found with platform aware neural architecture search that measured real latency on Pixel phones.

### 11.2 TensorFlow Lite and LiteRT examples

Google's official on-device examples used SSD MobileNet for live object detection and DeepLabV3 with MobileNetV2 for segmentation. Many Android apps started from these examples.

### 11.3 Apple Core ML models

Apple has offered MobileNetV2 as a ready to use Core ML image classification model on its developer site so iOS developers can add on-device classification without training anything.

### 11.4 PyTorch TorchVision

TorchVision ships SSDLite320 with MobileNetV3 for detection and LR-ASPP and DeepLabV3 with MobileNetV3 for segmentation. These were added specifically as mobile friendly options next to the larger ResNet based models.

### 11.5 Production architecture

A common production setup is a MobileNet backbone with a small task head that is fine-tuned in PyTorch or Keras then quantized to 8 bits and shipped inside the app. Latency is measured on the slowest phone the app supports.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small MobileNet-style architecture and compare its parameter count and speed against a VGG-style architecture covered in an earlier lesson.

### 12.2 Step-by-step implementation

1. Build a small MobileNet-style architecture using separable convolution blocks.
2. Build an equivalent VGG-style architecture covered in an earlier lesson using standard convolutions.
3. Compare parameter counts and measured inference time between the two.
4. Train both on the same task and compare accuracy alongside efficiency.

### 12.3 Production-ready approach

A production-ready approach uses MobileNet or a similar efficient architecture whenever on-device deployment constraints require it tuning multipliers for the target hardware.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing a width multiplier or input size that is too large for the slowest target device which causes dropped frames and battery drain. Another is forgetting that the exported model needs exactly the same resizing and normalization as in training so on-device accuracy falls silently.

### 13.2 Debugging techniques

If an on-device model runs too slowly try reducing the width or resolution multiplier before considering a completely different architecture.

### 13.3 Monitoring

Monitor actual on-device inference time and battery usage not just theoretical parameter counts when validating a mobile deployment.

### 13.4 Logging

Log width multiplier resolution multiplier and measured on-device performance for every deployment configuration tested.

### 13.5 Security

Consider securing on-device models against extraction or tampering since they are physically present on user devices.

### 13.6 Cost optimization

Running inference on-device with MobileNet avoids server compute costs entirely shifting the cost to the user's own device instead.

---

## 14. Summary

### 14.1 Key takeaways

- MobileNet is designed specifically for efficient inference on phones and edge devices.
- It uses separable convolution covered in an earlier module throughout to reduce computation.
- Width and resolution multipliers let it scale to different device capabilities.

### 14.2 Important points to remember

- MobileNet trades some accuracy for significant efficiency gains.
- Always benchmark on real target hardware not just parameter counts.
- The next lesson covers EfficientNet a more systematic way to balance efficiency and accuracy.

### 14.3 Quick revision

MobileNet uses separable convolution throughout to run efficiently on phones and edge devices trading some accuracy for dramatic efficiency gains. The next lesson covers EfficientNet that offers a more systematic principled way to balance efficiency and accuracy together.

