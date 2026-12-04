# VGG

*AI Engineer › Deep Learning Fundamentals › CNN Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/vgg

The previous lesson covered AlexNet which used only eight layers and large 11 × 11 and 5 × 5 filters in its early layers. VGG scaled up in a different way. It used a much deeper and more uniform structure built from small repeating 3 × 3 blocks.

![Many small 3x3 filters stacked uniformly into a very deep simple design as in VGG](../images/vgg/1785843456965-317581510.png)

*This is exactly what VGG showed: that stacking many small filters uniformly could build a very deep effective network.*

---

## 1. Introduction

### 1.1 What is it?

VGG is a deep convolutional architecture built almost entirely from 3 × 3 convolution filters stacked in a simple uniform pattern. It was proposed by Karen Simonyan and Andrew Zisserman of the Visual Geometry Group (VGG) at the University of Oxford in the 2014 paper Very Deep Convolutional Networks for Large-Scale Image Recognition.

The two famous versions are VGG-16 (13 convolutional layers and 3 fully connected layers) and VGG-19 (16 convolutional and 3 fully connected). VGG-16 has about 138 million parameters. In ILSVRC 2014 the VGG team came second in classification behind GoogLeNet and first in localisation.

### 1.2 Why does it exist?

VGG exists to explore whether simply increasing network depth using small uniform filters throughout could outperform architectures like AlexNet covered in the previous lesson that used larger more varied filter sizes.

### 1.3 Why should you learn it?

VGG's simple uniform design became a hugely influential template and its pretrained features are still commonly used in various computer vision applications today.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Building a tall structure from many identical simple building blocks rather than a few large custom-shaped pieces can be easier to design reason about and extend. VGG applies this same philosophy building depth from many identical small convolution blocks.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Researchers wanted to know whether depth alone using simple small filters throughout could match or beat architectures using larger more complex filter choices like AlexNet. VGG directly tested and confirmed this hypothesis.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without VGG's systematic exploration it might have taken longer to establish that simple deep uniform architectures could be highly effective for computer vision tasks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| VGG-16 and VGG-19 | The 16 and 19 weight layer versions of VGG; the number counts conv and FC layers |
| 3 × 3 convolution | The small uniform filter size used consistently throughout VGG with padding 1 so size is kept |
| VGG block | Two to four 3 × 3 conv layers with ReLU followed by 2 × 2 max pooling |
| Receptive field | The patch of the input image that one output value depends on |
| Depth | The number of layers stacked in a network a primary focus of VGG's design |
| Perceptual loss | A loss that compares images through pretrained VGG feature maps instead of raw pixels |

### 3.2 Fundamental principles

Every convolution in VGG uses the same 3 × 3 filter with stride 1 and padding 1 so it keeps the spatial size. A few of these are stacked into a block followed by 2 × 2 max pooling which halves the size. After each pooling the number of filters doubles from 64 to 128 to 256 to 512 until it stops at 512. This creates a simple predictable repeating pattern throughout the network.

![Every convolution using the same small three by three filter blocks stacked repeatedly followed by pooling and this creating a simple predictable repeating pattern](../images/vgg/1785766441010-151348287.png)

*This predictable repeating structure makes VGG one of the easiest architectures in this module to understand and reproduce.*

### 3.3 Important components

- Small three by three filters covered in an earlier module used exclusively throughout the network.
- Repeated convolution blocks stacked to achieve significant depth.
- Max pooling covered in an earlier module placed between blocks to reduce spatial size.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Apply several small three by three convolution layers in a row covered in an earlier module.
> - Follow this block with a max pooling layer covered in an earlier module to reduce spatial size.
> - Repeat this pattern several times increasing the number of filters at each stage.
> - Finish with fully connected layers covered in an earlier module for final classification.

### 4.2 Internal processing

Internally stacking small convolution layers achieves the same receptive field as one larger filter. Two 3 × 3 layers see a 5 × 5 patch and three see a 7 × 7 patch. The stack uses fewer weights: three 3 × 3 layers with C channels need 27C² weights while one 7 × 7 layer needs 49C² which is about 81 percent more. The stack also has three ReLUs instead of one so it can model more complex functions.

### 4.3 Data flow

An input image flows through many repeated blocks of small convolutions and pooling gradually building up increasingly abstract features before reaching the final classification layers.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

AlexNet used fewer wider layers with large filters while VGG used many more layers all using small uniform filters. These represent two different philosophies for scaling up a network.

![AlexNet using fewer wider layers with large filters VGG using many more layers with small uniform filters representing two different philosophies for scaling up](../images/vgg/1785766442445-832336578.png)

*This contrast in philosophy is exactly what makes comparing AlexNet and VGG so instructive for understanding architecture design choices.*

### 5.2 Component interaction

- VGG contrasts directly with AlexNet covered in the previous lesson in how it approaches scaling up.
- It relies on the same convolution and pooling building blocks covered in an earlier module just arranged more uniformly.
- GoogLeNet covered in the next lesson took yet another approach using more intricate specialized blocks.

### 5.3 Scalability considerations

VGG's depth comes at a significant computational and memory cost. VGG-16 needs about 15.5 billion multiply-add operations for one 224 × 224 image which is roughly 20 times AlexNet. The early layers are the expensive part for activations because they run 64 channels at full 224 × 224 resolution so training memory grows quickly with batch size.

### 5.4 Where it fits in production

VGG's pretrained features are still used in production for tasks like style transfer super-resolution and image quality metrics where a perceptual loss compares images through VGG feature maps. As a backbone for new classifiers it has been replaced by ResNet and more efficient designs.

---

## 6. Examples

### 6.1 Beginner example

We stack one two and three 3 × 3 layers and use backpropagation from the centre output to find which input pixels it depends on. Then we compare weight counts for a 256 channel layer.

```python
import torch
import torch.nn as nn


def receptive_field(num_layers):
    layers = [nn.Conv2d(1, 1, kernel_size=3, padding=1, bias=False) for _ in range(num_layers)]
    for layer in layers:
        nn.init.constant_(layer.weight, 1.0)
    stack = nn.Sequential(*layers)
    x = torch.zeros(1, 1, 15, 15, requires_grad=True)
    stack(x)[0, 0, 7, 7].backward()
    touched = x.grad[0, 0] != 0
    rows = touched.any(dim=1).sum().item()
    cols = touched.any(dim=0).sum().item()
    return f"{rows}x{cols}"


for n in [1, 2, 3]:
    print(f"{n} stacked 3x3 conv layers see a {receptive_field(n)} input patch")

c = 256
print(f"Weights for {c} -> {c} channels:")
print(f"  two 3x3 layers:   {2 * 9 * c * c:,}")
print(f"  one 5x5 layer:    {25 * c * c:,}")
print(f"  three 3x3 layers: {3 * 9 * c * c:,}")
print(f"  one 7x7 layer:    {49 * c * c:,}")
```

```text
1 stacked 3x3 conv layers see a 3x3 input patch
2 stacked 3x3 conv layers see a 5x5 input patch
3 stacked 3x3 conv layers see a 7x7 input patch
Weights for 256 -> 256 channels:
  two 3x3 layers:   1,179,648
  one 5x5 layer:    1,638,400
  three 3x3 layers: 1,769,472
  one 7x7 layer:    3,211,264
```

Two 3 × 3 layers cover the same 5 × 5 area as one 5 × 5 layer with 28 percent fewer weights. Three 3 × 3 layers cover the 7 × 7 area of one 7 × 7 layer with 45 percent fewer weights.

### 6.2 Intermediate example

VGG-16 built from a configuration list just like torchvision does. We trace the shape after each of the five blocks and split the parameter count between the convolutional and fully connected parts.

```python
import torch
import torch.nn as nn

VGG16 = [64, 64, "M", 128, 128, "M", 256, 256, 256, "M", 512, 512, 512, "M", 512, 512, 512, "M"]


def make_features(config):
    layers, in_channels = [], 3
    for value in config:
        if value == "M":
            layers.append(nn.MaxPool2d(2))
        else:
            layers += [nn.Conv2d(in_channels, value, kernel_size=3, padding=1), nn.ReLU()]
            in_channels = value
    return nn.Sequential(*layers)


features = make_features(VGG16)
classifier = nn.Sequential(
    nn.Flatten(),
    nn.Linear(512 * 7 * 7, 4096), nn.ReLU(), nn.Dropout(0.5),
    nn.Linear(4096, 4096), nn.ReLU(), nn.Dropout(0.5),
    nn.Linear(4096, 1000),
)

x = torch.rand(1, 3, 224, 224)
for layer in features:
    x = layer(x)
    if isinstance(layer, nn.MaxPool2d):
        print("after block:", tuple(x.shape))

conv = sum(p.numel() for p in features.parameters())
fc = sum(p.numel() for p in classifier.parameters())
print(f"Conv layers: {sum(isinstance(m, nn.Conv2d) for m in features)}  FC layers: 3")
print(f"Conv parameters: {conv:,}")
print(f"FC parameters:   {fc:,}")
print(f"Total:           {conv + fc:,}")
```

```text
after block: (1, 64, 112, 112)
after block: (1, 128, 56, 56)
after block: (1, 256, 28, 28)
after block: (1, 512, 14, 14)
after block: (1, 512, 7, 7)
Conv layers: 13  FC layers: 3
Conv parameters: 14,714,688
FC parameters:   123,642,856
Total:           138,357,544
```

The total of 138,357,544 matches torchvision's vgg16. About 89 percent of the parameters sit in the three fully connected layers and the first one alone (25,088 × 4,096) has over 102 million. AlexNet from the previous lesson has about 61 million in total.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Neural style transfer by Gatys Ecker and Bethge (2015) uses the feature maps of a pretrained VGG-19 to measure content and style. The perceptual loss of Johnson Alahi and Fei-Fei (2016) uses VGG-16 features. Both ideas are still used in image restoration super-resolution and image generation pipelines.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete small VGG-style classifier for 32 × 32 images such as CIFAR-10. It uses three VGG blocks and replaces VGG's huge fully connected layers with global average pooling from the previous module.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


def vgg_block(in_channels, out_channels, num_convs):
    layers = []
    for _ in range(num_convs):
        layers.append(nn.Conv2d(in_channels, out_channels, kernel_size=3, padding=1))
        layers.append(nn.ReLU())
        in_channels = out_channels
    layers.append(nn.MaxPool2d(2))
    return nn.Sequential(*layers)


model = nn.Sequential(
    vgg_block(3, 64, 2),
    vgg_block(64, 128, 2),
    vgg_block(128, 256, 3),
    nn.AdaptiveAvgPool2d(1),
    nn.Flatten(),
    nn.Linear(256, 10),
)

image = torch.rand(1, 3, 32, 32)
x = image
for i, block in enumerate(model[:3], start=1):
    x = block(x)
    print(f"after block {i}:", tuple(x.shape))
print("Output shape:", tuple(model(image).shape))
print("Parameters:", f"{sum(p.numel() for p in model.parameters()):,}")
```

```text
after block 1: (1, 64, 16, 16)
after block 2: (1, 128, 8, 8)
after block 3: (1, 256, 4, 4)
Output shape: (1, 10)
Parameters: 1,738,058
```

### 7.2 Code explanation

- vgg_block repeats a 3 × 3 convolution with padding 1 several times so the size stays the same and then applies max pooling to halve it.
- The channels double at each block (64 then 128 then 256) while the spatial size halves (32 then 16 then 8 then 4).
- AdaptiveAvgPool2d(1) and one Linear layer replace VGG's three fully connected layers. The whole model has about 1.7 million parameters instead of 138 million.

### 7.3 Best coding practices

- Use a helper function or a configuration list for repeating blocks to keep uniform architecture code clean.
- Add nn.BatchNorm2d after each convolution (torchvision calls these vgg16_bn) so deep VGG-style networks train reliably from scratch.
- Consider using pretrained VGG features for tasks like style transfer rather than training the full architecture from scratch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchvision.models provides vgg11 vgg13 vgg16 and vgg19 plus _bn versions with BatchNorm and pretrained weights such as VGG16_Weights.IMAGENET1K_V1.
- TensorFlow and Keras provide keras.applications.VGG16 and VGG19 with ImageNet weights.
- The LPIPS image similarity metric offers VGG and AlexNet based variants.

### 8.2 Frameworks

Most major deep learning frameworks provide pretrained VGG models commonly used for transfer learning and feature extraction tasks.

### 8.3 Tools

Style transfer tools commonly rely on pretrained VGG feature maps to measure content and style similarity between images.

### 8.4 When to use each

Use pretrained VGG features for style transfer or as a general-purpose feature extractor but consider more efficient architectures covered in upcoming lessons for training new models from scratch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple uniform and easy to understand and implement.
- Its pretrained features work particularly well for style transfer and similar tasks.

### 9.2 Drawbacks

- About 138 million parameters most of them in its fully connected layers making it large to store and deploy (about 528 MB of float32 weights).
- About 15.5 billion multiply-adds per image which is slower than later architectures covered in upcoming lessons that reach better accuracy with less compute.

### 9.3 Trade-offs

VGG's simplicity and uniformity make it easy to understand but this same design leads to a very large parameter count compared to more modern efficient architectures covered later in this module.

### 9.4 Common mistakes

- Training VGG from scratch for a new task when a more efficient modern architecture would perform as well with far less compute.
- Training a deep plain VGG without BatchNorm and with a poor initialisation. The original authors trained the shallow VGG-11 first and used its weights to initialise deeper versions.
- Forgetting ImageNet normalisation (mean and standard deviation) when using pretrained VGG features for a perceptual loss.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses pretrained VGG features for specific tasks like style transfer while favoring more efficient architectures for general classification.

### 10.2 Optimization techniques

Use pretrained VGG weights rather than training the full architecture from scratch whenever possible to save significant compute.

### 10.3 Performance recommendations

Consider more parameter-efficient architectures covered in upcoming lessons for new production classification tasks rather than VGG.

---

## 11. Real Company Usage

### 11.1 ILSVRC 2014

Simonyan and Zisserman's VGG team took second place in the ILSVRC 2014 classification task and first place in localisation. Their paper also showed that VGG features transfer well to other datasets which made VGG a popular backbone.

### 11.2 Object detection backbones

Faster R-CNN (2015) from Microsoft Research and SSD (2016) both reported their main results with a VGG-16 backbone. Later detectors moved to ResNet backbones.

### 11.3 Style transfer and perceptual loss

Gatys and colleagues used VGG-19 for neural style transfer and Johnson and colleagues at Stanford used VGG-16 for perceptual loss. VGG feature losses are still common in super-resolution and image restoration models.

### 11.4 LPIPS

The LPIPS metric from UC Berkeley and Adobe Research measures how similar two images look to humans by comparing deep features. Its VGG and AlexNet variants are widely used to evaluate image generation models.

### 11.5 Production architecture

VGG's pretrained features remain in occasional production use for tasks like style transfer even as the full architecture has become less common for new training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small VGG-style architecture using repeated small convolution blocks and compare it against AlexNet covered in the previous lesson.

### 12.2 Step-by-step implementation

1. Build a small VGG-style architecture using a helper function for repeated blocks.
2. Train it on an image classification dataset.
3. Compare its parameter count and accuracy against a simplified AlexNet-style architecture on the same task.
4. Discuss the trade-offs between the two design philosophies.

### 12.3 Production-ready approach

A production-ready approach uses pretrained VGG features for tasks well suited to them like style transfer while choosing more efficient architectures for general classification needs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is underestimating VGG's memory needs. The weights alone are about 528 MB in float32 and the early full resolution activations make training batches large. Another common bug is feeding images without the ImageNet normalisation that the pretrained weights expect.

### 13.2 Debugging techniques

If VGG runs out of memory during training consider reducing batch size covered in an earlier module or using a smaller variant of the architecture.

### 13.3 Monitoring

Monitor memory usage carefully when working with VGG given its large parameter count relative to more modern architectures.

### 13.4 Logging

Log architecture configuration and resource usage when comparing VGG against alternative architectures.

### 13.5 Security

There are no special security concerns unique to VGG.

### 13.6 Cost optimization

Using pretrained VGG weights rather than training from scratch or choosing a more efficient alternative architecture can significantly reduce compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- VGG scales up depth using small uniform three by three convolution filters throughout.
- Its simple repeating structure makes it easy to understand and implement.
- It has a very large parameter count compared to more modern efficient architectures.

### 14.2 Important points to remember

- VGG's pretrained features remain useful for tasks like style transfer.
- More efficient architectures covered in upcoming lessons are generally preferred for new production tasks.
- The next lesson covers GoogLeNet that scaled up using a more intricate specialized block design.

### 14.3 Quick revision

VGG scaled up depth using small uniform convolution filters stacked repeatedly proving depth alone with simple filters could be highly effective. The next lesson covers GoogLeNet that scales up using a more intricate specialized block design instead of VGG's simple uniformity.

