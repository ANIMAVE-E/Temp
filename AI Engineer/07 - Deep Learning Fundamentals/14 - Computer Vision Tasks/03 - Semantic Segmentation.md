# Semantic Segmentation

*AI Engineer › Deep Learning Fundamentals › Computer Vision Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/semantic-segmentation

The previous lesson covered object detection drawing a box around each object. Semantic segmentation goes further still labeling every single pixel in the image instead of just drawing a rough box.

![Every pixel of an image labeled by class with no distinction between separate objects](../images/semantic-segmentation/1785843508049-488385903.png)

*This is exactly what semantic segmentation does: it labels every pixel by class without separating individual object instances.*

---

## 1. Introduction

### 1.1 What is it?

Semantic segmentation assigns a class label to every pixel of an image. The result is a mask with the same height and width as the image where each value is a class number such as 0 for background 1 for road and 2 for person.

It is called semantic because it labels what kind of thing each pixel is but not which individual object. Two people standing side by side become one connected region labelled person. Telling them apart is instance segmentation which comes after this lesson.

### 1.2 Why does it exist?

Bounding boxes from the previous lesson only approximate where an object is and always include some background. Many tasks need the exact shape. A self driving car needs the precise drivable road area. A radiologist needs the exact outline of a tumour to measure its size. A satellite analyst needs the exact area of farmland or flood water.

### 1.3 Why should you learn it?

Semantic segmentation is essential for tasks requiring precise spatial understanding like medical image analysis and autonomous driving where exact boundaries matter.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Coloring in every part of a picture with a specific crayon for each type of object road in gray sky in blue tree in green gives a much more precise map than simply drawing a rough box around each object. Semantic segmentation does this same precise pixel-by-pixel coloring automatically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a self-driving car system needs to know the exact drivable road area not just a rough box around it. Semantic segmentation provides exactly this precise pixel-level understanding of the scene.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without semantic segmentation tasks requiring precise object boundaries like medical imaging or autonomous driving would have to rely on the much cruder approximation of a bounding box.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Semantic segmentation | Assigning a class label to every pixel in an image |
| Segmentation mask | An H by W map of class numbers one per pixel |
| Encoder and decoder | The encoder (a CNN backbone) shrinks the image into rich features and the decoder upsamples them back to full resolution |
| Skip connections (U-Net) | Links that copy high resolution encoder features to the decoder so fine edges are not lost |
| Dilated (atrous) convolution | A convolution with gaps between kernel taps that sees a wider area without shrinking the feature map. Used by DeepLab |
| Pixel accuracy | The fraction of pixels labelled correctly. Misleading when one class such as background dominates |
| IoU and mIoU | Per class intersection over union of predicted and true pixels and its mean over all classes. mIoU is the standard metric |
| Ignore index | A label value (often 255) for pixels that should not count in the loss such as unlabelled borders |

### 3.2 Fundamental principles

A bounding box only approximates an object's rough location and the box includes background pixels around the object too. Precise shape needs a finer-grained answer that is exactly what semantic segmentation provides.

![A bounding box only approximating an object's rough location the box including background pixels around the object too and precise shape needing a finer-grained answer](../images/semantic-segmentation/1785767208351-53035216.png)

*This exact limitation of bounding boxes is what motivates the pixel-level precision of semantic segmentation.*

Semantic segmentation is classification done at every pixel. The network outputs a tensor of shape (batch classes H W). Softmax over the class dimension gives each pixel its own probability distribution and the training loss is ordinary cross entropy averaged over all pixels. The challenge is that a CNN backbone shrinks the image by 8 to 32 times so the model must recover full resolution detail at the end.

### 3.3 Important components

- An encoder. A convolutional backbone from the CNN Architectures module such as ResNet or MobileNet usually pretrained on ImageNet.
- A decoder that restores resolution using bilinear upsampling or transposed convolution (covered in the CNN module).
- Skip connections (U-Net) or multi scale context modules such as DeepLab's atrous spatial pyramid pooling (ASPP) that combine fine detail with wide context.
- A final 1 by 1 convolution that gives one score map per class and an argmax over classes that gives the mask.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the image through an encoder a convolutional backbone covered in an earlier module to extract features.
> - Use a decoder often involving transposed convolution covered in an earlier module to grow this representation back to the original image size.
> - Assign each pixel its own class label based on this decoded representation.
> - Produce the final segmentation mask a full-resolution map of pixel-level class labels.

### 4.2 Internal processing

The encoder reduces a 512 by 512 image to perhaps 16 by 16 feature maps that know what is in each region but have lost exact edges. Three classic designs solve this. FCN (2015) upsamples the coarse scores and adds scores from earlier layers. U-Net (2015) mirrors the encoder with a decoder and concatenates encoder features at every scale through skip connections which gives sharp boundaries. DeepLab uses dilated convolutions so the feature maps shrink only 8 or 16 times and ASPP to see context at several sizes at once.

More recent models such as SegFormer and Mask2Former use transformer components but keep the same idea of producing a score for every class at every pixel.

### 4.3 Data flow

An image flows through the encoder to a compact feature representation then through the decoder back to full resolution producing a class label for every pixel.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every pixel in the input image gets assigned its own class label producing a full pixel-level map rather than a single label or a rough box.

![Every pixel in the input image being assigned its own class label and this producing a full pixel-level map](../images/semantic-segmentation/1785767209819-261300938.png)

*This complete pixel-level map is the defining output that separates semantic segmentation from both classification and detection covered in earlier lessons.*

### 5.2 Component interaction

- It uses transposed convolution from the CNN module or simple bilinear upsampling to grow feature maps back to full resolution.
- It uses the same pretrained backbones as classification and detection from the earlier lessons.
- Instance segmentation in the next lesson separates individual objects of the same class and is usually built on top of an object detector.

### 5.3 Scalability considerations

Cost depends mostly on the backbone and the output resolution. The table shows TorchVision models evaluated on COCO images using the 20 Pascal VOC classes plus background.

| Model | Parameters | GFLOPs | mIoU | Pixel accuracy |
|---|---|---|---|---|
| LR-ASPP MobileNetV3 | 3.2M | 2.1 | 57.9 | 91.2 |
| DeepLabV3 MobileNetV3 | 11.0M | 10.5 | 60.3 | 91.2 |
| FCN ResNet-50 | 35.3M | 152.7 | 60.5 | 91.4 |
| DeepLabV3 ResNet-50 | 42.0M | 178.7 | 66.4 | 92.4 |

Notice that pixel accuracy barely changes between models while mIoU moves by more than 8 points. Pixel accuracy is dominated by large easy regions like background so always report mIoU. Dense high resolution outputs also need a lot of memory during training so batch sizes are usually small.

### 5.4 Where it fits in production

Semantic segmentation powers road and lane understanding in driver assistance tumour and organ outlining in medical imaging land use and flood mapping from satellite images and background blur or replacement in video calls.

---

## 6. Examples

### 6.1 Beginner example

Why is pixel accuracy not enough? Take a 6 by 6 image where a small object covers 4 pixels. A lazy model that predicts background everywhere still gets almost 90 percent pixel accuracy but mIoU exposes it.

```python
import torch

target = torch.zeros(6, 6, dtype=torch.long)
target[2:4, 2:4] = 1

lazy = torch.zeros(6, 6, dtype=torch.long)
good = target.clone()
good[2, 2] = 0


def scores(pred, target, classes=2):
    pixel_acc = (pred == target).float().mean().item()
    ious = []
    for c in range(classes):
        inter = ((pred == c) & (target == c)).sum().item()
        union = ((pred == c) | (target == c)).sum().item()
        ious.append(inter / union)
    return round(pixel_acc, 3), [round(i, 3) for i in ious], round(sum(ious) / classes, 3)


print("lazy model  pixel acc, IoU per class, mIoU:", scores(lazy, target))
print("good model  pixel acc, IoU per class, mIoU:", scores(good, target))
```

```text
lazy model  pixel acc, IoU per class, mIoU: (0.889, [0.889, 0.0], 0.444)
good model  pixel acc, IoU per class, mIoU: (0.972, [0.97, 0.75], 0.86)
```

The lazy model scores 0.889 pixel accuracy but an object IoU of 0 and a mIoU of 0.444. The good model that misses one object pixel gets an object IoU of 0.75. In medical images where a tumour may be under 1 percent of the pixels this difference is everything. Dice loss or class weights in the cross entropy are common fixes for such imbalance.

### 6.2 Intermediate example

Now train a tiny U-Net on synthetic scenes with a circle (class 1) and a square (class 2) on a noisy background. It has one downsampling step a transposed convolution to upsample and a skip connection that concatenates the full resolution encoder features.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


def make_scenes(n, size=32):
    images = torch.rand(n, 1, size, size) * 0.2
    masks = torch.zeros(n, size, size, dtype=torch.long)
    yy, xx = torch.meshgrid(torch.arange(size), torch.arange(size), indexing="ij")
    for i in range(n):
        cy, cx, r = torch.randint(8, 24, (2,)).tolist() + [torch.randint(4, 8, (1,)).item()]
        circle = (yy - cy) ** 2 + (xx - cx) ** 2 <= r * r
        top, left = torch.randint(0, 24, (2,)).tolist()
        square = torch.zeros(size, size, dtype=torch.bool)
        square[top:top + 8, left:left + 8] = True
        masks[i][square] = 2
        masks[i][circle] = 1
        images[i, 0][square] += 0.5
        images[i, 0][circle] += 0.8
    return images, masks


class TinyUNet(nn.Module):
    def __init__(self, classes=3):
        super().__init__()
        self.enc1 = nn.Sequential(nn.Conv2d(1, 16, 3, padding=1), nn.ReLU())
        self.enc2 = nn.Sequential(nn.MaxPool2d(2), nn.Conv2d(16, 32, 3, padding=1), nn.ReLU())
        self.up = nn.ConvTranspose2d(32, 16, kernel_size=2, stride=2)
        self.dec = nn.Sequential(nn.Conv2d(32, 16, 3, padding=1), nn.ReLU(), nn.Conv2d(16, classes, 1))

    def forward(self, x):
        skip = self.enc1(x)
        deep = self.enc2(skip)
        up = self.up(deep)
        return self.dec(torch.cat([up, skip], dim=1))


def mean_iou(pred, target, classes=3):
    ious = []
    for c in range(classes):
        inter = ((pred == c) & (target == c)).sum().item()
        union = ((pred == c) | (target == c)).sum().item()
        ious.append(inter / union)
    return sum(ious) / classes, ious


train_x, train_y = make_scenes(128)
test_x, test_y = make_scenes(64)
model = TinyUNet()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.CrossEntropyLoss()

for step in range(60):
    optimizer.zero_grad()
    loss = loss_fn(model(train_x), train_y)
    loss.backward()
    optimizer.step()

with torch.no_grad():
    pred = model(test_x).argmax(dim=1)
miou, per_class = mean_iou(pred, test_y)
print("logits shape:", tuple(model(test_x[:1]).shape))
print(f"pixel accuracy {(pred == test_y).float().mean().item():.3f}")
print("IoU background circle square:", [round(v, 3) for v in per_class])
print(f"mean IoU {miou:.3f}")
```

```text
logits shape: (1, 3, 32, 32)
pixel accuracy 0.994
IoU background circle square: [0.999, 0.943, 0.881]
mean IoU 0.941
```

The model outputs one score map per class at full 32 by 32 resolution. Pixel accuracy is above 99 percent but the per class IoU shows that the square class is clearly the weakest which the single accuracy number hides. In segmentation most mistakes sit along object boundaries and that fine boundary detail is what the skip connection carries to the decoder.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Medical imaging systems use semantic segmentation to precisely outline organs or tumors in scans providing far more detail than a simple bounding box could offer.

---

## 7. Code Implementation

### 7.1 Complete implementation

TorchVision segmentation models return a dictionary whose 'out' entry holds per pixel class scores at the input resolution. This example builds DeepLabV3 with a MobileNetV3 backbone for 4 classes with random weights so it runs without a download and shows one training step with an ignore index and one prediction.

```python
import torch
import torch.nn as nn
from torchvision.models.segmentation import deeplabv3_mobilenet_v3_large

torch.manual_seed(0)
model = deeplabv3_mobilenet_v3_large(weights=None, weights_backbone=None, num_classes=4)

images = torch.rand(2, 3, 256, 320)
masks = torch.randint(0, 4, (2, 256, 320))
masks[:, :10, :] = 255

model.train()
logits = model(images)["out"]
loss = nn.CrossEntropyLoss(ignore_index=255)(logits, masks)
loss.backward()
print("logits shape:", tuple(logits.shape))
print(f"training loss: {loss.item():.3f}")

model.eval()
with torch.no_grad():
    pred = model(images[:1])["out"].argmax(dim=1)
print("predicted mask shape:", tuple(pred.shape))
print("parameters:", sum(p.numel() for p in model.parameters()))
```

```text
logits shape: (2, 4, 256, 320)
training loss: 1.469
predicted mask shape: (1, 256, 320)
parameters: 11021108
```

To segment real photos load the pretrained weights. They predict the 20 Pascal VOC classes plus background and download about 45 MB the first time.

```python
import torch
from torchvision.models.segmentation import deeplabv3_mobilenet_v3_large, DeepLabV3_MobileNet_V3_Large_Weights

weights = DeepLabV3_MobileNet_V3_Large_Weights.COCO_WITH_VOC_LABELS_V1
model = deeplabv3_mobilenet_v3_large(weights=weights).eval()
preprocess = weights.transforms()

image = torch.randint(0, 256, (3, 400, 600), dtype=torch.uint8)
batch = preprocess(image).unsqueeze(0)
with torch.no_grad():
    mask = model(batch)["out"].argmax(dim=1)[0]

categories = weights.meta["categories"]
for class_id, count in zip(*mask.unique(return_counts=True)):
    print(categories[class_id], round(count.item() / mask.numel(), 3))
```

### 7.2 Code explanation

- weights_backbone=None stops TorchVision from downloading ImageNet backbone weights. Without it even weights=None triggers a download.
- The logits have shape (batch classes H W) at the input size. CrossEntropyLoss works on this shape directly with a mask of shape (batch H W).
- ignore_index=255 makes the loss skip pixels marked 255 which is how unlabelled or border pixels are handled in datasets such as Pascal VOC.
- argmax over the class dimension turns scores into the final mask. The pretrained example prints the share of the image covered by each predicted class.

### 7.3 Best coding practices

- Apply the same geometric augmentation (flip crop rotate) to the image and its mask together and resize masks with nearest neighbour interpolation so class numbers are not blended.
- Use a pretrained encoder and fine-tune the whole model for the new classes.
- Overlay predicted masks on the original image to sanity check results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision. FCN DeepLabV3 and LR-ASPP with pretrained weights.
- segmentation_models_pytorch. U-Net U-Net++ FPN DeepLabV3+ and more with many pretrained encoders and ready made Dice and focal losses.
- Hugging Face Transformers. SegFormer Mask2Former and UperNet models for semantic segmentation.
- MMSegmentation (OpenMMLab). A large toolkit of segmentation models and configs. For medical images nnU-Net configures a U-Net automatically for a new dataset.

### 8.2 Frameworks

Most major deep learning frameworks provide semantic segmentation support often building on the same backbones used for classification and detection.

### 8.3 Tools

Segmentation visualization tools overlay predicted masks on original images helping evaluate model quality visually.

### 8.4 When to use each

Use semantic segmentation when precise pixel-level boundaries matter more than a rough bounding box location.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides precise pixel-level object boundaries.
- Well suited for tasks needing exact shape information like medical imaging.

### 9.2 Drawbacks

- Labelling is expensive because every pixel needs a label. Drawing one detailed mask can take many minutes.
- It does not separate individual objects of the same class. Instance segmentation in the next lesson addresses this.
- High resolution outputs use a lot of memory especially for training.

### 9.3 Trade-offs

Semantic segmentation trades speed and simplicity for pixel-level precision a trade-off well justified whenever exact boundaries genuinely matter for the task.

### 9.4 Common mistakes

- Reporting only pixel accuracy which hides poor results on small classes.
- Using semantic segmentation when a bounding box would be enough which costs far more labelling effort.
- Resizing masks with bilinear interpolation which creates invalid in between class values.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice fine-tunes a pretrained segmentation architecture rather than training one from scratch given the task's complexity.

### 10.2 Optimization techniques

Use an efficient encoder backbone covered in an earlier module when computational resources are limited for segmentation tasks.

### 10.3 Performance recommendations

Evaluate segmentation quality using metrics that account for pixel-level accuracy across all classes not just overall pixel accuracy.

---

## 11. Real Company Usage

### 11.1 U-Net in medical imaging

U-Net was published in 2015 by Olaf Ronneberger and colleagues at the University of Freiburg for biomedical image segmentation. The nnU-Net framework from the German Cancer Research Center (DKFZ) built on it has won or placed highly in many medical segmentation challenges.

### 11.2 Google Meet background effects

Google described in a 2020 research blog post how Google Meet runs a lightweight segmentation model in the browser to separate the person from the background for blur and replacement.

### 11.3 Microsoft building footprints

Microsoft's open Global ML Building Footprints dataset was created by running semantic segmentation on satellite imagery to find building pixels and then turning them into polygons. It covers many countries including India.

### 11.4 Cityscapes and driving

The Cityscapes dataset (2016) from Daimler and German universities provides pixel level labels of urban street scenes and is the standard benchmark for segmentation in driver assistance and self driving research.

### 11.5 Production architecture

A typical production system fine-tunes a pretrained encoder decoder model on its own labelled masks. Lightweight models such as LR-ASPP run on phones and in browsers while larger DeepLab or transformer based models run on GPUs for offline medical or satellite analysis.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use a pretrained segmentation model to generate and visualize pixel-level masks for a set of images.

### 12.2 Step-by-step implementation

1. Load a pretrained semantic segmentation model.
2. Run it on a set of images containing several distinct object categories.
3. Convert the model's output into a segmentation mask using argmax.
4. Visualize the mask overlaid on the original image for each example.

### 12.3 Production-ready approach

A production-ready approach fine-tunes a pretrained segmentation model validates against pixel-level accuracy metrics and optimizes for the target deployment's compute constraints.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is mismatching the number of output classes with the actual dataset causing incorrect or nonsensical segmentation masks.

### 13.2 Debugging techniques

If segmentation results look wrong visualize the raw per-pixel class scores before applying argmax to isolate whether the issue is in prediction or post-processing.

### 13.3 Monitoring

Monitor per class IoU on a labelled sample of production images and the share of pixels assigned to each class. A sudden change in class proportions often signals a camera or lighting change.

### 13.4 Logging

Log summary statistics of predicted segmentation masks like class proportions for monitoring over time.

### 13.5 Security

Segmentation models can be fooled by adversarial perturbations that make a region such as a pedestrian disappear from the mask so safety critical systems should combine several sensors and models. Medical and satellite images can also be sensitive so control who can access them and the predicted masks.

### 13.6 Cost optimization

Choosing an efficient encoder backbone and a lightweight decoder design keeps semantic segmentation inference cost manageable.

---

## 14. Summary

### 14.1 Key takeaways

- Semantic segmentation assigns a class label to every pixel in an image.
- It provides much more precise spatial detail than bounding boxes from object detection.
- It uses an encoder-decoder structure to produce a full-resolution output.

### 14.2 Important points to remember

- Report mIoU not only pixel accuracy.
- Semantic segmentation does not distinguish between separate instances of the same class.
- The next lesson covers instance segmentation that also separates individual objects.

### 14.3 Quick revision

Semantic segmentation assigns a class label to every pixel providing precise object boundaries far beyond what a bounding box can offer. The next lesson covers instance segmentation that builds on this by also separating individual objects of the same class from each other.

