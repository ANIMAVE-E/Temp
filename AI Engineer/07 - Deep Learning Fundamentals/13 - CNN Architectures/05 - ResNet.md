# ResNet

*AI Engineer › Deep Learning Fundamentals › CNN Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/resnet

The previous lesson covered GoogLeNet that captures multiple pattern scales in one block. ResNet solves a different more fundamental problem one that clever block design alone cannot fix by making it possible to train networks far deeper than before.

![Input passing through layers with a skip connection adding the input back making very deep networks trainable as in ResNet](../images/resnet/1785843460290-908311024.png)

*This is exactly what ResNet introduced: skip connections that let very deep networks actually be trained successfully.*

---

## 1. Introduction

### 1.1 What is it?

ResNet (short for Residual Network) is a deep convolutional architecture that introduces skip connections. A skip connection adds a block's input directly to its output. This one change made it possible to train networks with 50 100 and even 152 layers successfully.

It was published in 2015 by Kaiming He Xiangyu Zhang Shaoqing Ren and Jian Sun at Microsoft Research in the paper Deep Residual Learning for Image Recognition. An ensemble of ResNets (the deepest with 152 layers) won the ImageNet (ILSVRC) 2015 classification challenge with a top-5 error of 3.57 percent.

### 1.2 Why does it exist?

Before ResNet people expected that a deeper network would always be at least as good as a shallower one. In practice simply stacking more plain convolution layers made things worse. In the ResNet paper a 56 layer plain network had higher training error than a 20 layer one on CIFAR-10.

This was not overfitting because the training error itself went up. It was an optimisation problem. The deeper network could in theory copy the shallow one and set the extra layers to do nothing but gradient descent could not find that solution. ResNet makes "do nothing" the easiest thing for a block to learn so extra depth can only help or stay neutral.

### 1.3 Why should you learn it?

ResNet's skip connection idea is one of the most influential concepts in deep learning appearing throughout many modern architectures covered in later modules of this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A relay race with a direct shortcut path alongside the main track lets a runner's baton reach the finish line reliably even if part of the main track is difficult to navigate. A skip connection gives gradients this same kind of reliable shortcut path through a deep network.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team tries adding more layers to their network hoping for better performance but instead finds training becomes harder and accuracy gets worse. ResNet's skip connections directly solve this counterintuitive problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without skip connections very deep networks would remain difficult or impossible to train effectively limiting how much depth could actually help performance.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ResNet | Residual Network. A deep convolutional architecture built from residual blocks with skip connections |
| Skip connection (shortcut) | A path that carries a block's input around the block and adds it to the block's output |
| Residual function F(x) | What the layers inside a block learn. The block outputs F(x) + x so F only has to learn the change from the input |
| Identity shortcut | A shortcut that passes x through unchanged. Used when the input and output shapes match |
| Projection shortcut | A 1 by 1 convolution on the shortcut path that changes the channel count or spatial size so the addition is valid |
| Bottleneck block | A 1 by 1 then 3 by 3 then 1 by 1 convolution block used in ResNet-50 and deeper versions to save compute |
| Degradation problem | Training accuracy getting worse as more plain layers are added even though the deeper model could copy the shallower one |

### 3.2 Fundamental principles

Stacking more plain layers eventually makes a network harder to optimise. Training error rises with depth even though a deeper network could always copy a shallower one and leave its extra layers as identity mappings. This is called the degradation problem. The ResNet authors used batch normalization so signals were not simply vanishing. The real issue was that plain layers find it hard to learn an identity mapping.

![Stacking more and more layers gradients struggling to flow back through so many layers and very deep networks actually getting harder to train](../images/resnet/1785766597794-856748709.png)

*This exact degradation problem is what ResNet was specifically designed to overcome.*

ResNet changes what each block has to learn. Suppose the ideal output of a block is H(x). A plain block must learn H(x) directly. A residual block learns F(x) = H(x) - x and then outputs F(x) + x. If the best thing to do is nothing the block only needs to push its weights towards zero which is easy for gradient descent. Most blocks in a trained ResNet make small corrections to their input rather than complete transformations.

### 3.3 Important components

- Residual blocks. Two 3 by 3 convolutions with batch normalization and ReLU plus a skip connection (the basic block used in ResNet-18 and ResNet-34).
- Bottleneck blocks. A 1 by 1 convolution reduces channels then a 3 by 3 convolution works on the smaller tensor then another 1 by 1 convolution expands channels again. ResNet-50 101 and 152 use these.
- Identity and projection shortcuts. The shortcut is a plain identity when shapes match and a 1 by 1 convolution with stride 2 when a stage halves the size and doubles the channels.
- Stem and head. A 7 by 7 stride 2 convolution and max pooling at the start and global average pooling plus one linear layer at the end.
- Batch normalization after every convolution which keeps activations in a stable range during training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the input x to a residual block.
> - Pass it through convolution then batch normalization then ReLU then a second convolution and batch normalization. This gives F(x).
> - Prepare the shortcut. Keep x as it is or pass it through a 1 by 1 convolution if the shape changes.
> - Add the two paths element by element and apply ReLU to get the block output.
> - Repeat in four stages. Each new stage halves the height and width and doubles the channels (64 then 128 then 256 then 512 in ResNet-18).

### 4.2 Internal processing

The skip connection also helps backpropagation. If a block outputs y = x + F(x) then the gradient of y with respect to x is 1 + dF/dx. Even when dF/dx is tiny the 1 survives. So the gradient from the loss can travel back through the chain of shortcuts to the early layers without being multiplied by many small numbers on the way.

Another way to see it is that a ResNet behaves like a collection of many paths of different lengths. Some paths skip most blocks and some go through all of them. The short paths make training easy early on and the long paths add capacity.

### 4.3 Data flow

An input flows through both the main convolutional path and a parallel skip path simultaneously with the two combining by simple addition at the end of each residual block.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A skip connection takes the input to a block and adds it directly to the block's output creating a shortcut path for gradients to flow through during training.

![The input to a block being added directly to the block's output creating a shortcut path for gradients to flow through](../images/resnet/1785766599273-765248769.png)

*This simple addition is the entire mechanism behind ResNet's ability to train networks far deeper than previous architectures like VGG covered in an earlier lesson.*

### 5.2 Component interaction

- ResNet directly addresses a limitation that affects deep versions of any architecture including VGG and GoogLeNet covered in earlier lessons.
- It works alongside backpropagation and gradient descent both covered in an earlier module improving how well gradients flow through very deep networks.
- DenseNet covered in the next lesson takes this skip connection idea even further connecting layers even more extensively.

### 5.3 Scalability considerations

Skip connections let ResNet scale to over a hundred layers. The standard family below uses the same four stage design with different numbers of blocks. Numbers are from the TorchVision model registry (ImageNet top-1 accuracy at 224 by 224 with the original V1 weights).

| Model | Block type | Blocks per stage | Parameters | GFLOPs | Top-1 |
|---|---|---|---|---|---|
| ResNet-18 | Basic | 2 2 2 2 | 11.7M | 1.8 | 69.8% |
| ResNet-34 | Basic | 3 4 6 3 | 21.8M | 3.7 | 73.3% |
| ResNet-50 | Bottleneck | 3 4 6 3 | 25.6M | 4.1 | 76.1% |
| ResNet-101 | Bottleneck | 3 4 23 3 | 44.5M | 7.8 | 77.4% |
| ResNet-152 | Bottleneck | 3 8 36 3 | 60.2M | 11.5 | 78.3% |

Compare this with VGG-16 from an earlier lesson which has 138M parameters and needs about 15.5 GFLOPs for 71.6 percent. ResNet-152 is ten times deeper yet smaller and more accurate. TorchVision also ships newer V2 weights trained with a modern recipe that lift ResNet-50 to about 80.9 percent without changing the architecture.

### 5.4 Where it fits in production

ResNet is still a default backbone. Detection and segmentation models such as Faster R-CNN Mask R-CNN and DeepLab are commonly built on a ResNet-50 or ResNet-101 feature extractor. ResNet-50 has also long been the image classification workload in the MLPerf benchmark suite that hardware vendors use to compare chips.

---

## 6. Examples

### 6.1 Beginner example

Why is identity easy for a residual block? Below the last convolution of a block is set to zero which is roughly where weight decay pushes unused blocks. A plain block then outputs only zeros and destroys the signal. The residual block passes its (non negative) input through unchanged.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
conv1 = nn.Conv2d(4, 4, kernel_size=3, padding=1)
conv2 = nn.Conv2d(4, 4, kernel_size=3, padding=1)
nn.init.zeros_(conv2.weight)
nn.init.zeros_(conv2.bias)

x = torch.relu(torch.randn(1, 4, 5, 5))
f_x = conv2(torch.relu(conv1(x)))

plain_out = torch.relu(f_x)
residual_out = torch.relu(f_x + x)

print("plain block keeps input:   ", torch.allclose(plain_out, x))
print("residual block keeps input:", torch.allclose(residual_out, x))
print("plain output sum:", plain_out.sum().item())
```

```text
plain block keeps input:    False
residual block keeps input: True
plain output sum: 0.0
```

### 6.2 Intermediate example

Now the degradation problem itself. The same 30 layer network is trained twice on a toy task (vertical line or horizontal line) once with plain layers and once with a skip around every layer. Only the skip changes.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


def make_images(n):
    images = torch.rand(n, 1, 16, 16) * 0.3
    labels = torch.randint(0, 2, (n,))
    for i in range(n):
        pos = torch.randint(2, 14, (1,)).item()
        if labels[i] == 0:
            images[i, 0, :, pos] = 1.0
        else:
            images[i, 0, pos, :] = 1.0
    return images, labels


class Layer(nn.Module):
    def __init__(self, width, skip):
        super().__init__()
        self.conv = nn.Conv2d(width, width, 3, padding=1)
        self.skip = skip

    def forward(self, x):
        out = torch.relu(self.conv(x))
        return x + out if self.skip else out


def build(depth, skip, width=8):
    return nn.Sequential(
        nn.Conv2d(1, width, 3, padding=1),
        *[Layer(width, skip) for _ in range(depth)],
        nn.AdaptiveAvgPool2d(1),
        nn.Flatten(),
        nn.Linear(width, 2),
    )


train_x, train_y = make_images(128)
for skip in [False, True]:
    torch.manual_seed(1)
    model = build(depth=30, skip=skip)
    optimizer = torch.optim.Adam(model.parameters(), lr=0.003)
    loss_fn = nn.CrossEntropyLoss()
    for step in range(80):
        optimizer.zero_grad()
        loss = loss_fn(model(train_x), train_y)
        loss.backward()
        optimizer.step()
    accuracy = (model(train_x).argmax(dim=1) == train_y).float().mean().item()
    name = "with skips" if skip else "plain"
    print(f"{name:10} 30 layers: train loss {loss.item():.3f} train accuracy {accuracy:.2f}")
```

```text
plain      30 layers: train loss 0.690 train accuracy 0.54
with skips 30 layers: train loss 0.000 train accuracy 1.00
```

The plain 30 layer network is stuck at chance level (loss 0.69 is log 2 for two classes). Its training accuracy is about 50 percent so it is not overfitting. It simply cannot be optimised. The residual version with exactly the same layers learns the task fully. This is the ResNet paper's finding in miniature.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ResNet-based architectures are widely used as reliable well-understood backbones across countless production computer vision systems.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a basic residual block as used in ResNet-18 and ResNet-34. It includes batch normalization and a projection shortcut so it also works when a stage changes the number of channels or halves the image size.

```python
import torch
import torch.nn as nn


class BasicBlock(nn.Module):
    def __init__(self, in_channels, out_channels, stride=1):
        super().__init__()
        self.conv1 = nn.Conv2d(in_channels, out_channels, 3, stride=stride, padding=1, bias=False)
        self.bn1 = nn.BatchNorm2d(out_channels)
        self.conv2 = nn.Conv2d(out_channels, out_channels, 3, padding=1, bias=False)
        self.bn2 = nn.BatchNorm2d(out_channels)
        self.relu = nn.ReLU()
        self.shortcut = nn.Identity()
        if stride != 1 or in_channels != out_channels:
            self.shortcut = nn.Sequential(
                nn.Conv2d(in_channels, out_channels, 1, stride=stride, bias=False),
                nn.BatchNorm2d(out_channels),
            )

    def forward(self, x):
        identity = self.shortcut(x)
        out = self.relu(self.bn1(self.conv1(x)))
        out = self.bn2(self.conv2(out))
        return self.relu(out + identity)


same = BasicBlock(64, 64)
down = BasicBlock(64, 128, stride=2)

x = torch.rand(2, 64, 56, 56)
y = same(x)
z = down(y)
print("same shape block:", tuple(y.shape))
print("downsample block:", tuple(z.shape))
print("parameters:", sum(p.numel() for p in same.parameters()), "and", sum(p.numel() for p in down.parameters()))
```

```text
same shape block: (2, 64, 56, 56)
downsample block: (2, 128, 28, 28)
parameters: 73984 and 230144
```

### 7.2 Code explanation

- self.shortcut is nn.Identity when shapes match. When stride is 2 or the channel count changes it becomes a 1 by 1 convolution plus batch normalization (a projection shortcut) so out + identity has matching shapes.
- bias=False is used on convolutions that are followed by batch normalization because batch normalization already has its own shift parameter.
- out + identity is the skip connection. The final ReLU is applied after the addition as in the original ResNet.
- The downsample block turns a 64 by 56 by 56 tensor into 128 by 28 by 28 which is exactly what happens between the first and second stage of ResNet-18.

### 7.3 Best coding practices

- Ensure input and output channel dimensions match before adding them together using a small adjustment layer if they differ.
- Use pretrained ResNet models for transfer learning rather than training extremely deep versions from scratch when possible.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision. resnet18 to resnet152 plus ResNeXt and Wide ResNet with ImageNet weights.
- timm (PyTorch Image Models). Many ResNet variants with stronger modern training recipes.
- Keras. keras.applications.ResNet50 and ResNet50V2 with ImageNet weights.
- Hugging Face Transformers. microsoft/resnet-50 through AutoModelForImageClassification.

Current TorchVision uses a weights enum instead of the old pretrained=True flag. The enum also gives you the exact preprocessing the weights were trained with.

```python
import torch
from torchvision.models import resnet50, ResNet50_Weights

weights = ResNet50_Weights.IMAGENET1K_V2
model = resnet50(weights=weights).eval()
preprocess = weights.transforms()

image = torch.randint(0, 256, (3, 300, 400), dtype=torch.uint8)
with torch.no_grad():
    logits = model(preprocess(image).unsqueeze(0))
print(weights.meta["categories"][logits.argmax().item()])
```

Running this downloads about 100 MB of weights the first time. With a random image the printed label is meaningless but the same code works on a real photo loaded with torchvision.io.decode_image.

### 8.2 Frameworks

Every major deep learning framework provides pretrained ResNet models making it one of the most accessible architectures for transfer learning.

### 8.3 Tools

Training visualization tools can compare loss curves with and without skip connections clearly showing their stabilizing effect on very deep networks.

### 8.4 When to use each

Use ResNet or its skip connection design whenever building a very deep network since it makes training substantially more reliable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables training networks far deeper than was previously practical.
- Widely available as pretrained models making transfer learning easy and effective.

### 9.2 Drawbacks

- Very deep ResNet variants still require significant compute and memory to train.
- Skip connections add a small amount of extra complexity compared to a purely sequential architecture.

### 9.3 Trade-offs

ResNet trades a small amount of architectural complexity for a dramatic improvement in trainability at great depth a trade-off that has proven hugely valuable across computer vision.

### 9.4 Common mistakes

- Forgetting to match channel dimensions before adding the skip connection causing a shape mismatch error.
- Not using pretrained ResNet weights when transfer learning would save significant training time and compute.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice defaults to ResNet or similar skip-connection-based designs whenever training very deep computer vision architectures.

### 10.2 Optimization techniques

Use pretrained ResNet weights for transfer learning on new tasks fine-tuning rather than training from scratch when possible.

### 10.3 Performance recommendations

Choose a ResNet depth appropriate to the task and available compute since deeper variants offer more capacity at higher cost.

---

## 11. Real Company Usage

### 11.1 Microsoft Research

ResNet was created at Microsoft Research Asia. In 2015 the same residual networks won first place in ImageNet classification detection and localisation and in COCO detection and segmentation.

### 11.2 DeepMind AlphaGo Zero

AlphaGo Zero (Nature 2017) used a deep residual network as its single policy and value network to evaluate Go board positions. Residual blocks were chosen because they trained reliably at that depth.

### 11.3 Meta Detectron2

Meta's open source Detectron2 library ships detection and segmentation models whose most common backbones are ResNet-50 and ResNet-101 with a feature pyramid network on top.

### 11.4 Residual connections in Transformers

The Transformer architecture behind GPT and BERT wraps every attention and feed forward sublayer in a residual connection. The residual connections lesson in the Transformers module builds directly on this idea.

### 11.5 MLPerf benchmark

MLCommons has long used ResNet-50 on ImageNet as the image classification task in its MLPerf benchmarks so chips from NVIDIA Google Intel and others are compared on how fast they run a ResNet.

### 11.6 Production architecture

A typical production pipeline loads a pretrained ResNet-50 removes its final linear layer and uses the 2048 number vector from global average pooling as an image embedding or as the input to a small task specific head.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a very deep network with and without skip connections and compare their training stability and final accuracy.

### 12.2 Step-by-step implementation

1. Build a very deep network using plain sequential convolution blocks without skip connections.
2. Build an identical depth network using residual blocks with skip connections.
3. Train both on the same image classification dataset.
4. Compare training stability and final accuracy between the two versions.

### 12.3 Production-ready approach

A production-ready approach uses pretrained ResNet models as a reliable well-tested starting point for most computer vision tasks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting to match channel counts between the input and output of a residual block causing a shape mismatch when adding them together.

### 13.2 Debugging techniques

If a very deep network trains poorly consider whether adding skip connections would help gradients flow more effectively.

### 13.3 Monitoring

Monitor gradient magnitudes across layers to confirm skip connections are helping gradients flow through a very deep network.

### 13.4 Logging

Log architecture depth and whether skip connections were used when comparing different model configurations.

### 13.5 Security

Like any image classifier a ResNet is vulnerable to adversarial examples. Tiny pixel changes that a person cannot see can flip its prediction. If a ResNet makes decisions with real consequences such as content moderation or document checks test it against such attacks and do not trust a single high confidence score. Also load pretrained weights only from trusted sources since a tampered checkpoint can hide a backdoor.

### 13.6 Cost optimization

Using pretrained ResNet weights for transfer learning avoids the significant compute cost of training a very deep network entirely from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- ResNet introduces skip connections adding a block's input directly to its output.
- This solves the degradation problem making very deep networks trainable.
- It is one of the most influential and widely used architecture ideas in deep learning.

### 14.2 Important points to remember

- Skip connections create a direct path for gradients to flow through during backpropagation.
- ResNet is widely available as pretrained models ideal for transfer learning.
- The next lesson covers DenseNet an even more connected version of this same idea.

### 14.3 Quick revision

ResNet introduces skip connections that add a block's input directly to its output solving the degradation problem and enabling much deeper trainable networks. The next lesson covers DenseNet that takes this skip connection idea even further with an even more densely connected design.

