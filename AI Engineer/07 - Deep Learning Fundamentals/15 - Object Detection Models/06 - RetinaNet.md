# RetinaNet

*AI Engineer › Deep Learning Fundamentals › Object Detection Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/retinanet

The previous lesson covered SSD detecting objects at multiple scales in one pass. RetinaNet fixes a subtle accuracy issue that single-stage detectors like SSD and YOLO covered in earlier lessons tend to share.

![Background versus object class imbalance addressed by focal loss focusing on hard examples staying single stage and accurate as in RetinaNet](../images/retinanet/1785843564872-992304659.png)

*This is exactly what RetinaNet solved: using focal loss to handle class imbalance while staying a fast single-stage detector.*

---

## 1. Introduction

### 1.1 What is it?

RetinaNet is a single-stage object detector introduced in the 2017 paper Focal Loss for Dense Object Detection by Tsung-Yi Lin and colleagues at Facebook AI Research. It pairs a feature pyramid backbone with two small prediction subnets and trains them with focal loss. Focal loss is a modified cross entropy that fixes the extreme imbalance between background and object anchors in single-stage detectors like SSD and YOLO.

### 1.2 Why does it exist?

RetinaNet exists because single-stage detectors covered in the previous two lessons process a huge number of candidate locations most of which contain no object overwhelming standard loss functions and hurting accuracy.

### 1.3 Why should you learn it?

RetinaNet shows that a training problem can hide behind what looks like an architecture problem. The authors found that the main reason single-stage detectors trailed two-stage ones was the loss being swamped by easy background examples. Fixing the loss let a simple dense detector beat the two-stage detectors of its time. Focal loss is now used well beyond detection for any heavily imbalanced classification task.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher grading a huge stack of near-identical easy homework answers alongside a handful of genuinely tricky ones might spend too much attention on the easy pile and too little on the tricky ones that actually need careful thought. Focal loss redirects a model's training attention in this same way toward the genuinely hard cases.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team using a single-stage detector like SSD or YOLO covered in earlier lessons notices its accuracy lags behind two-stage detectors like Faster R-CNN on the same task. RetinaNet's focal loss directly addresses this gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without focal loss single-stage detectors would continue struggling with the overwhelming imbalance between easy empty background locations and rare genuinely informative object locations.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| RetinaNet | A single-stage detector built from a feature pyramid network and two subnets trained with focal loss |
| Focal loss | Cross entropy multiplied by (1 - p_t) to the power gamma so easy well-classified examples contribute almost nothing |
| p_t | The probability the model gives to the correct answer for one example |
| Gamma | The focusing parameter where 0 gives plain cross entropy and the paper found 2 works best |
| Alpha | A class weight for positives that the paper set to 0.25 when gamma is 2 |
| Class imbalance | A situation where one outcome such as background vastly outnumbers others |

### 3.2 Fundamental principles

A RetinaNet image of about 800 pixels gives roughly 100000 anchors but only a handful match real objects. Nearly all of the rest are easy background that the model already classifies correctly. Each easy example has a small loss but there are so many of them that their sum dominates the total loss and the gradient. The network then spends its effort on examples it has already learned.

![Most candidate locations in an image containing no object at all the loss function getting overwhelmed by these easy empty cases and the network learning less from the few genuinely hard useful cases](../images/retinanet/1785768082064-317722702.png)

*This exact imbalance problem is what RetinaNet's focal loss was specifically designed to solve.*

### 3.3 Important components

- A ResNet backbone with a feature pyramid network that gives five feature maps P3 to P7 with strides 8 to 128.
- Nine anchors per location on every pyramid level from three sizes and three aspect ratios.
- A classification subnet of four 3x3 convolutions followed by a layer that outputs one sigmoid score per anchor per class.
- A separate box subnet with the same shape that outputs four box offsets per anchor.
- Focal loss on the class scores and Smooth L1 loss on the box offsets of positive anchors.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Extract multi-scale features from the image similar to SSD covered in the previous lesson.
> - Predict class scores and box adjustments for candidate locations at every scale.
> - Calculate focal loss instead of standard cross entropy loss covered in an earlier module reducing the influence of easy confident predictions.
> - Update the network using this loss focusing training more on hard informative examples.

### 4.2 Internal processing

Focal loss is FL(p_t) = -alpha_t (1 - p_t)^gamma log(p_t). When an example is already easy p_t is close to 1 so (1 - p_t)^gamma is close to 0 and the loss almost vanishes. With gamma = 2 an example at p_t = 0.9 gets 100 times less loss than with plain cross entropy while a hard example at p_t = 0.1 keeps most of its loss.

### 4.3 Data flow

Predictions and true labels flow into the focal loss calculation instead of standard cross entropy covered in an earlier module changing how much each example contributes to the training update.

### 4.4 Training details that matter

1. Anchor assignment: an anchor with IoU of at least 0.5 to a ground truth box is a positive. IoU below 0.4 is background. Anchors in between are ignored during training.
2. Normalisation: the total focal loss is divided by the number of positive anchors and not by the total number of anchors.
3. Prior initialisation: the bias of the last classification layer is set so every anchor starts with a foreground probability of about 0.01. Without it the huge number of background anchors makes the first iterations unstable.
4. Inference: the model keeps at most 1000 top-scoring boxes per pyramid level above a score of 0.05 and then merges them with non-maximum suppression at IoU 0.5.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Standard loss treats every example equally but focal loss reduces the weight of easy confident examples so training focuses more on the hard informative ones.

![Standard loss treating every example equally focal loss reducing the weight of easy confident examples and training focusing more on the hard informative ones](../images/retinanet/1785768083329-901984277.png)

*This reweighting is the entire mechanism behind focal loss and RetinaNet's improved accuracy over other single-stage detectors.*

### 5.2 Component interaction

- RetinaNet builds on the multi-scale feature approach shared with SSD covered in the previous lesson.
- Its focal loss addresses a training issue that affects single-stage detectors generally including YOLO covered in an earlier lesson.
- DETR covered in the next lesson takes a completely different approach rethinking detection entirely around a transformer architecture.

### 5.3 Scalability considerations

RetinaNet scales similarly to other single-stage detectors with focal loss adding negligible extra computation during training.

### 5.4 Where it fits in production

RetinaNet is used in production applications wanting single-stage detection speed with improved accuracy compared to earlier single-stage approaches.

---

## 6. Examples

### 6.1 Beginner example

Compare plain cross entropy and focal loss with gamma = 2 for examples that range from very easy to very hard.

```python
import math

gamma = 2.0
for p_t in [0.99, 0.9, 0.5, 0.1]:
    ce = -math.log(p_t)
    fl = (1 - p_t) ** gamma * ce
    print(f"p_t={p_t:<4}  CE={ce:.4f}  FL={fl:.6f}  CE/FL={ce / fl:,.1f}x")
```

Output: at p_t = 0.99 focal loss is 10000 times smaller than cross entropy and at p_t = 0.9 it is 100 times smaller. At p_t = 0.5 it is 4 times smaller and at p_t = 0.1 only 1.2 times smaller. Easy examples are silenced while hard ones keep their voice.

### 6.2 Intermediate example

Simulate one image with 10000 easy background anchors and 10 hard positive anchors and see who controls the loss. The same code shows the prior bias used to initialise the classifier.

```python
import math
import torch
import torch.nn.functional as F

def focal_terms(logits, targets, alpha=0.25, gamma=2.0):
    p = torch.sigmoid(logits)
    ce = F.binary_cross_entropy_with_logits(logits, targets, reduction="none")
    p_t = p * targets + (1 - p) * (1 - targets)
    alpha_t = alpha * targets + (1 - alpha) * (1 - targets)
    return alpha_t * (1 - p_t) ** gamma * ce

def focal_loss(logits, targets, alpha=0.25, gamma=2.0):
    num_positives = targets.sum().clamp(min=1.0)
    return focal_terms(logits, targets, alpha, gamma).sum() / num_positives

torch.manual_seed(0)
logits = torch.cat([torch.full((10000,), -4.6), torch.randn(10) * 0.5])
targets = torch.cat([torch.zeros(10000), torch.ones(10)])

ce = F.binary_cross_entropy_with_logits(logits, targets, reduction="none")
fl = focal_terms(logits, targets)
print(f"Share of CE from 10000 easy negatives: {ce[:10000].sum() / ce.sum():.1%}")
print(f"Share of FL from 10000 easy negatives: {fl[:10000].sum() / fl.sum():.1%}")
print(f"Focal loss per positive: {focal_loss(logits, targets).item():.4f}")

prior = 0.01
bias = -math.log((1 - prior) / prior)
print(f"Classifier bias init: {bias:.2f} gives p = {torch.sigmoid(torch.tensor(bias)).item():.2f}")
```

Output: easy negatives make up 92.6 percent of the cross entropy but only 1.1 percent of the focal loss. The focal loss per positive is 0.0702 and the prior bias of -4.60 makes every anchor start at a probability of 0.01.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the paper RetinaNet with a ResNet-101 FPN backbone reached 39.1 AP on COCO test-dev. That was higher than every single-stage and two-stage detector reported at the time including Faster R-CNN with FPN at 36.2 AP. It ended the belief that single-stage detectors must trade accuracy for speed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete RetinaNet head in PyTorch. It runs the two subnets over a five-level feature pyramid for a 512x512 image and applies the prior initialisation. Random tensors stand in for real FPN features so it runs on any laptop.

```python
import math
import torch
import torch.nn as nn

def subnet(out_channels, channels=256):
    layers = []
    for _ in range(4):
        layers += [nn.Conv2d(channels, channels, 3, padding=1), nn.ReLU()]
    layers.append(nn.Conv2d(channels, out_channels, 3, padding=1))
    return nn.Sequential(*layers)

class RetinaNetHead(nn.Module):
    def __init__(self, num_classes=80, num_anchors=9, prior=0.01):
        super().__init__()
        self.num_classes = num_classes
        self.cls_subnet = subnet(num_anchors * num_classes)
        self.box_subnet = subnet(num_anchors * 4)
        nn.init.constant_(self.cls_subnet[-1].bias, -math.log((1 - prior) / prior))

    def forward(self, pyramid):
        scores, boxes = [], []
        for feature in pyramid:
            n = feature.shape[0]
            scores.append(self.cls_subnet(feature).permute(0, 2, 3, 1).reshape(n, -1, self.num_classes))
            boxes.append(self.box_subnet(feature).permute(0, 2, 3, 1).reshape(n, -1, 4))
        return torch.cat(scores, dim=1), torch.cat(boxes, dim=1)

image_size = 512
pyramid = [torch.randn(1, 256, image_size // s, image_size // s) for s in (8, 16, 32, 64, 128)]
head = RetinaNetHead()
with torch.no_grad():
    scores, boxes = head(pyramid)

print("Anchors per image:", scores.shape[1])
print("Class scores:", tuple(scores.shape))
print("Box offsets:", tuple(boxes.shape))
print(f"Mean starting probability: {torch.sigmoid(scores).mean():.3f}")
```

Output: Anchors per image: 49104. Class scores: (1 49104 80). Box offsets: (1 49104 4). Mean starting probability: 0.010. The 49104 anchors come from 64x64 + 32x32 + 16x16 + 8x8 + 4x4 = 5456 locations times 9 anchors.

### 7.2 Code explanation

- subnet builds four 3x3 convolutions with ReLU and a final convolution. The two subnets share this shape but not their weights.
- The classification output has num_anchors times num_classes channels and is reshaped so each anchor gets one row of 80 sigmoid scores.
- The last classification bias is set to -log((1 - 0.01) / 0.01) which is about -4.6 so training starts with every anchor predicting background with high confidence.
- The same head weights are shared across all five pyramid levels which is how RetinaNet keeps its parameter count small.

### 7.3 Best coding practices

- In real projects use torchvision.ops.sigmoid_focal_loss or a library detector instead of your own loss code since the reduction and normalisation are easy to get wrong.
- Start with gamma = 2 and alpha = 0.25 from the paper and only tune them if validation recall on rare classes is poor.
- Never skip the prior bias initialisation when you build a dense sigmoid classifier.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Torchvision with retinanet_resnet50_fpn and the improved retinanet_resnet50_fpn_v2 pretrained on COCO plus torchvision.ops.sigmoid_focal_loss.
- Detectron2 from Meta with RetinaNet configs from the original research team.
- MMDetection from OpenMMLab with RetinaNet and many detectors that reuse focal loss.

### 8.2 Frameworks

Most major detection frameworks provide RetinaNet or focal loss as a standard available option.

### 8.3 Tools

Loss visualization tools can compare focal loss against standard cross entropy across easy and hard examples illustrating the reweighting effect.

### 8.4 When to use each

Use RetinaNet or focal loss whenever a single-stage detector suffers from significant class imbalance between background and object examples.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Matched or beat two-stage detector accuracy while keeping a simple single-stage design.
- Focal loss is a drop-in loss that later detectors such as FCOS and EfficientDet reuse and that also helps imbalanced classification outside vision.

### 9.2 Drawbacks

- Adds two hyperparameters gamma and alpha that interact with each other.
- Still depends on hand-designed anchors and non-maximum suppression which DETR in the next lesson removes.
- Running four-layer subnets on the large P3 map is costly so RetinaNet is slower than the lightest YOLO and SSDLite models.

### 9.3 Trade-offs

RetinaNet trades a small amount of loss function complexity for meaningfully improved accuracy closing much of the gap with two-stage detectors while keeping single-stage speed.

### 9.4 Common mistakes

- Not tuning the gamma parameter missing out on focal loss's full potential benefit.
- Assuming focal loss is only relevant to detection when the class imbalance problem it addresses appears in other tasks too.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice considers focal loss whenever training a single-stage detector on data with significant background-to-object imbalance.

### 10.2 Optimization techniques

The paper tested gamma from 0 to 5 and found gamma = 2 with alpha = 0.25 worked best. Note that alpha down-weights positives when gamma is 2 because focal loss already silences the easy negatives. Tune them together on a validation set and not one at a time.

### 10.3 Performance recommendations

Combine RetinaNet's focal loss approach with a well-tuned feature pyramid for the best balance of speed and accuracy.

---

## 11. Real Company Usage

### 11.1 Meta

RetinaNet and focal loss came from Facebook AI Research now Meta AI and won the best student paper award at ICCV 2017. Meta's Detectron2 library ships RetinaNet configs and pretrained weights.

### 11.2 Google

Google's EfficientDet family of detectors uses a RetinaNet-style dense head with focal loss on top of its BiFPN feature pyramid.

### 11.3 PyTorch torchvision

Torchvision includes pretrained RetinaNet models and a sigmoid_focal_loss operator so teams can fine-tune or reuse the loss in their own models.

### 11.4 Production architecture

In production RetinaNet is usually fine-tuned from a COCO checkpoint and exported to ONNX or TensorRT. The anchor generator and NMS settings are kept in the same config as the model so training and serving use identical post-processing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a single-stage detector with standard cross entropy loss and with focal loss comparing their accuracy on an imbalanced dataset.

### 12.2 Step-by-step implementation

1. Build or use a dataset with significant class imbalance between background and object examples.
2. Train a detector using standard cross entropy loss covered in an earlier module.
3. Train an identical detector using focal loss instead.
4. Compare accuracy especially on rare hard examples between the two versions.

### 12.3 Production-ready approach

A production-ready approach uses focal loss or RetinaNet whenever a single-stage detector faces significant class imbalance tuning gamma based on validation results.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting the prior bias initialisation which makes the loss explode in the first iterations. Another is dividing the focal loss by the total number of anchors instead of the number of positives which shrinks the loss so much that the model barely learns.

### 13.2 Debugging techniques

If a single-stage detector still struggles despite using focal loss experiment with different gamma values to find a better balance for the specific dataset.

### 13.3 Monitoring

Monitor accuracy specifically on rare hard classes or object types to confirm focal loss is providing the intended benefit.

### 13.4 Logging

Log the gamma value used alongside training results for easier comparison across experiments.

### 13.5 Security

There are no special security concerns unique to RetinaNet or focal loss.

### 13.6 Cost optimization

Focal loss adds negligible computational cost while potentially improving accuracy enough to avoid needing a more expensive two-stage detector.

---

## 14. Summary

### 14.1 Key takeaways

- RetinaNet introduces focal loss to fix a class imbalance problem in single-stage detectors.
- Focal loss reduces the influence of easy confidently correct examples during training.
- This closes much of the accuracy gap with two-stage detectors while keeping single-stage speed.

### 14.2 Important points to remember

- Focal loss requires tuning the gamma parameter for best results.
- It addresses a training issue not an architecture limitation making it broadly applicable.
- The next lesson covers DETR that rethinks detection entirely around a transformer architecture.

### 14.3 Quick revision

RetinaNet introduces focal loss that reduces the influence of easy confident examples during training fixing a class imbalance problem common to single-stage detectors. The next lesson covers DETR that rethinks object detection entirely around a transformer architecture rather than the region-based or grid-based approaches covered so far.

