# R-CNN

*AI Engineer › Deep Learning Fundamentals › Object Detection Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/r-cnn

The previous module covered object detection as a task. This module covers the specific model designs that solve it. It starts with R-CNN which was one of the first deep learning detectors and the start of a family that leads to Fast R-CNN and Faster R-CNN and Mask R-CNN.

![Region proposals generated separately each cropped and classified alone accurate but very slow as in R-CNN](../images/r-cnn/1785843556698-225721364.png)

*This is exactly what R-CNN did: it classified each region proposal separately that was accurate but very slow.*

---

## 1. Introduction

### 1.1 What is it?

R-CNN stands for Regions with CNN features. It was published by Ross Girshick and colleagues at UC Berkeley in 2014. It first proposes about 2000 candidate regions in an image. It then crops each region and runs it through a convolutional network to decide what object is inside and to tighten the box.

### 1.2 Why does it exist?

In 2012 AlexNet showed that CNNs were far better than older methods at classifying whole images. Detection was still done with hand designed features such as HOG. R-CNN was the bridge. It reused a classification CNN for detection by asking the CNN to classify many small regions of the image one at a time.

### 1.3 Why should you learn it?

R-CNN introduced ideas that every later detector in this module still uses. These include region proposals and box regression and non maximum suppression and fine tuning a network pretrained on ImageNet. Understanding why R-CNN was slow explains every improvement in the next two lessons.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A detective reviewing a crime scene might first flag many possible areas of interest then carefully examine each one individually to decide what it actually is. R-CNN follows this same two-step process first flagging candidate regions then classifying each one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Before 2014 the best detectors on the PASCAL VOC benchmark had stalled at around 35 to 40 percent mean average precision. Researchers knew CNNs were strong classifiers but did not know how to make them output boxes for many objects. R-CNN showed a practical way and reached about 53 percent mAP on PASCAL VOC 2010 and 2012.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> R-CNN proved that features learned by a CNN on ImageNet transfer well to detection. That idea of pretraining on a big classification dataset and then fine tuning for detection is still the default way detectors are trained today.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| R-CNN | Regions with CNN features. A detector that classifies each proposed region with a CNN |
| Region proposal | A candidate box that might contain an object |
| Selective search | A classic non learned algorithm that groups similar pixels into regions and returns about 2000 boxes per image |
| Warping | Resizing a cropped region to the fixed input size of the CNN. R-CNN used 227 by 227 for AlexNet |
| IoU | Intersection over union. Overlap area of two boxes divided by the area they cover together |
| Bounding box regression | A small model that predicts offsets to move and resize a proposal so it fits the object better |
| NMS | Non maximum suppression. Removes boxes that overlap a higher scoring box of the same class |

### 3.2 Fundamental principles

R-CNN proposes many candidate regions in the image and runs each one separately through a CNN. A classifier then keeps only the regions it confirms contain an object. Each kept box is tightened by a box regressor. Duplicate boxes on the same object are removed with NMS.

![Proposing many candidate regions in the image running each region separately through a classifier and keeping regions the classifier confirms contain an object](../images/r-cnn/1785767651619-860307116.png)

*This two-stage process propose then classify is the fundamental idea behind R-CNN and its later faster successors covered in this module.*

### 3.3 Important components

- Selective search which generates about 2000 region proposals per image.
- A CNN such as AlexNet pretrained on ImageNet and fine tuned on warped regions. It turns each region into a 4096 number feature vector.
- One linear SVM per class that scores each feature vector.
- One bounding box regressor per class that refines the box coordinates.
- Non maximum suppression per class that removes duplicate detections.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run selective search to get about 2000 candidate regions.
> - Crop each region with a little padding and warp it to 227 by 227 pixels.
> - Pass each warped region separately through the CNN to get a feature vector.
> - Score the feature vector with one SVM per class.
> - Refine each scored box with the box regressor for its class.
> - Apply non maximum suppression per class and keep the final boxes.

### 4.2 Internal processing

R-CNN runs the full CNN once for every region. With 2000 regions that means 2000 forward passes per image even though many regions overlap and share the same pixels. The original paper reported about 13 seconds per image on a GPU and the Fast R-CNN paper measured 47 seconds per image when the deeper VGG16 network was used.

Training was also slow and complicated because it happened in three separate stages. First the CNN was fine tuned to classify warped regions. Regions with IoU of at least 0.5 with a true box counted as positives for that class. Next the features of every region were computed and written to disk which took hundreds of gigabytes. Then the SVMs and the box regressors were trained on those saved features. None of these stages could learn from the others.

The box regressor predicts four numbers for each proposal. Two shift the centre by a fraction of the box width and height. Two scale the width and height on a log scale. Predicting relative offsets instead of raw pixel values lets the same regressor work for small and large boxes.

### 4.3 Data flow

An image goes through selective search and produces about 2000 boxes. Each box is cropped and warped and sent through the CNN which outputs a feature vector. The SVMs turn each vector into class scores and the regressor turns it into a refined box. NMS then merges the results into the final list of labelled boxes.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Thousands of candidate regions per image each processed separately one at a time makes R-CNN extremely slow in practice.

![Thousands of candidate regions per image each processed separately one at a time and this making R-CNN extremely slow in practice](../images/r-cnn/1785767652935-581981096.png)

*This exact slowness is the main limitation that the later architectures covered in this module were specifically designed to fix.*

### 5.2 Component interaction

- R-CNN reuses a classification CNN from the CNN Architectures module and applies it to thousands of regions.
- Its region proposal step relies on selective search which is a traditional non learned algorithm running on the CPU.
- Fast R-CNN in the next lesson keeps the proposals but runs the CNN only once per image.
- Faster R-CNN two lessons later replaces selective search with a learned proposal network.

### 5.3 Scalability considerations

R-CNN scales very poorly. Inference cost grows with the number of proposals and every proposal pays for a full CNN pass. Training needs the multi stage pipeline and a large feature cache on disk.

### 5.4 Where it fits in production

R-CNN is not used in production today. Faster successors replaced it within about a year. Its ideas still run inside every two stage detector.

---

## 6. Examples

### 6.1 Beginner example

Build a mini R-CNN in PyTorch. The code takes four hand written proposals on a random image. It crops and warps each region to 224 by 224 and runs a tiny CNN on it. A classifier and a box regressor sit on top of the features. The loop makes the core weakness visible because the CNN runs once for every proposal.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)

image = torch.rand(3, 300, 400)
proposals = torch.tensor([
    [50., 60., 150., 200.],
    [55., 70., 160., 210.],
    [200., 40., 330., 160.],
    [10., 10., 60., 50.],
])

cnn = nn.Sequential(
    nn.Conv2d(3, 16, 3, stride=2, padding=1), nn.ReLU(),
    nn.Conv2d(16, 32, 3, stride=2, padding=1), nn.ReLU(),
    nn.AdaptiveAvgPool2d(1), nn.Flatten(),
)
num_classes = 3
classifier = nn.Linear(32, num_classes + 1)
box_regressor = nn.Linear(32, 4)

def warp(image, box, size=224):
    x1, y1, x2, y2 = box.int().tolist()
    crop = image[:, y1:y2, x1:x2].unsqueeze(0)
    return F.interpolate(crop, size=(size, size), mode="bilinear", align_corners=False)

cnn_passes = 0
with torch.no_grad():
    for box in proposals:
        region = warp(image, box)
        features = cnn(region)
        cnn_passes += 1
        scores = classifier(features).softmax(dim=1)
        offsets = box_regressor(features)

print("Warped region shape:", tuple(region.shape))  # (1, 3, 224, 224)
print("Feature vector length:", features.shape[1])  # 32
print("Class scores per region:", scores.shape[1])  # 4
print("Box offsets per region:", offsets.shape[1])  # 4
print("CNN passes for this image:", cnn_passes)  # 4

```

The tiny CNN stands in for AlexNet and the weights are random so the scores themselves mean nothing. What matters is the shape of the pipeline. With four proposals the CNN ran four times. Real R-CNN does this about 2000 times per image which is why it was so slow. The classifier has one extra output for background because most proposals contain no object.

### 6.2 Intermediate example

Implement the three pieces of R-CNN that every later detector still uses. These are IoU and box regression offsets and greedy NMS. The code shifts a proposal with a predicted offset and shows the IoU rise. NMS then removes a duplicate box on the same object.

```python
import math

def iou(a, b):
    ix1, iy1 = max(a[0], b[0]), max(a[1], b[1])
    ix2, iy2 = min(a[2], b[2]), min(a[3], b[3])
    inter = max(0, ix2 - ix1) * max(0, iy2 - iy1)
    area_a = (a[2] - a[0]) * (a[3] - a[1])
    area_b = (b[2] - b[0]) * (b[3] - b[1])
    return inter / (area_a + area_b - inter)

def apply_offsets(box, d):
    w, h = box[2] - box[0], box[3] - box[1]
    cx, cy = box[0] + w / 2, box[1] + h / 2
    cx, cy = cx + d[0] * w, cy + d[1] * h
    w, h = w * math.exp(d[2]), h * math.exp(d[3])
    return [round(cx - w / 2), round(cy - h / 2), round(cx + w / 2), round(cy + h / 2)]

def nms(boxes, scores, threshold=0.5):
    order = sorted(range(len(boxes)), key=lambda i: scores[i], reverse=True)
    keep = []
    while order:
        best = order.pop(0)
        keep.append(best)
        order = [i for i in order if iou(boxes[best], boxes[i]) < threshold]
    return keep

ground_truth = [60, 60, 160, 200]
proposal = [50, 60, 150, 200]
print("IoU before refinement:", round(iou(proposal, ground_truth), 3))  # 0.818

refined = apply_offsets(proposal, [0.1, 0.0, 0.0, 0.0])
print("Refined box:", refined)  # [60, 60, 160, 200]
print("IoU after refinement:", round(iou(refined, ground_truth), 3))  # 1.0

boxes = [[50, 60, 150, 200], [55, 70, 160, 210], [200, 40, 330, 160]]
scores = [0.91, 0.85, 0.78]
print("Kept after NMS:", nms(boxes, scores))  # [0, 2]

```

The proposal starts at IoU 0.818 with the true box. An offset of 0.1 moves its centre right by 10 percent of its width which gives a perfect fit. The first two boxes in the NMS example cover the same object with IoU about 0.76 so the lower scoring one is removed and boxes 0 and 2 survive.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> R-CNN's results on PASCAL VOC and on the ImageNet detection challenge convinced the field to move to deep learning for detection. Within two years nearly every leading detector was CNN based.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete detection pieces are shown in the two runnable examples above. The block below puts them together into a small but complete R-CNN style detect function. It uses a fixed list of proposals because selective search lives in a separate package.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)

image = torch.rand(3, 300, 400)
proposals = torch.tensor([
    [50., 60., 150., 200.],
    [55., 70., 160., 210.],
    [200., 40., 330., 160.],
    [10., 10., 60., 50.],
])

cnn = nn.Sequential(
    nn.Conv2d(3, 16, 3, stride=2, padding=1), nn.ReLU(),
    nn.Conv2d(16, 32, 3, stride=2, padding=1), nn.ReLU(),
    nn.AdaptiveAvgPool2d(1), nn.Flatten(),
)
num_classes = 3
classifier = nn.Linear(32, num_classes + 1)
box_regressor = nn.Linear(32, 4)

def warp(image, box, size=224):
    x1, y1, x2, y2 = box.int().tolist()
    crop = image[:, y1:y2, x1:x2].unsqueeze(0)
    return F.interpolate(crop, size=(size, size), mode="bilinear", align_corners=False)

def detect(image, proposals, score_threshold=0.5):
    regions = torch.cat([warp(image, box) for box in proposals])
    with torch.no_grad():
        features = cnn(regions)
        scores = classifier(features).softmax(dim=1)
    best_scores, labels = scores[:, 1:].max(dim=1)
    keep = best_scores >= score_threshold
    return proposals[keep], labels[keep] + 1, best_scores[keep]

boxes, labels, confidence = detect(image, proposals, score_threshold=0.0)
print("Detections:", len(boxes))  # 4
print("Label range:", int(labels.min()) >= 1)  # True

```

### 7.2 Code explanation

- warp crops one proposal and resizes it to the fixed CNN input size exactly as R-CNN did.
- detect stacks all warped regions into one batch. This uses the GPU better but the CNN still processes every region separately.
- Column 0 of the scores is background so the best class is taken from columns 1 onwards.
- A score threshold drops weak detections. The demo uses 0.0 because the weights are random.
- A real system would add per class box regression and NMS from the earlier example.

### 7.3 Best coding practices

- Study R-CNN to understand the ideas but use Faster R-CNN or a modern detector from later lessons for real work.
- Always reserve a background class because most proposals contain no object.
- Predict box offsets relative to the proposal size rather than raw pixel coordinates.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The original R-CNN code was released in Caffe and MATLAB and is useful only for historical study.
- torchvision implements the successors Faster R-CNN and Mask R-CNN and Keypoint R-CNN but not R-CNN itself.
- torchvision.ops provides box_iou and nms and roi_align which are the building blocks used across this family.
- OpenCV contrib includes a selective search implementation if you want to generate R-CNN style proposals.

### 8.2 Frameworks

Detectron2 and MMDetection and torchvision all implement the later two stage detectors. None of them ship plain R-CNN because Faster R-CNN does the same job far faster.

### 8.3 Tools

A simple timer around the per region loop shows the bottleneck clearly. Doubling the number of proposals roughly doubles the inference time.

### 8.4 When to use each

Study R-CNN to understand the propose then classify idea and box regression and NMS. Use its faster successors from upcoming lessons for any real detection task.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Proved that CNN features learned on ImageNet transfer well to object detection.
- Raised PASCAL VOC accuracy by more than 30 percent relative to the best earlier methods.
- Introduced the propose then classify and then refine pattern that later detectors kept.

### 9.2 Drawbacks

- Extremely slow because the CNN runs separately on about 2000 regions per image.
- Relies on selective search which is slow and cannot learn from data.
- Multi stage training with a large disk cache of features. The CNN and SVMs and regressors are not trained together.
- Warping regions to a fixed square distorts their shape.

### 9.3 Trade-offs

R-CNN traded speed for accuracy. It got a large accuracy gain by running a strong CNN on every proposal but paid for it with thousands of redundant forward passes. Fast R-CNN keeps the accuracy and removes most of that cost.

### 9.4 Common mistakes

- Using R-CNN for any modern task given its extreme slowness.
- Confusing R-CNN with Faster R-CNN. They share a name but Faster R-CNN has a learned proposal network and runs the CNN once.
- Forgetting NMS which leaves several boxes on the same object.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice treats R-CNN as a reference point for understanding detection. Real projects start from a pretrained modern detector.

### 10.2 Optimization techniques

The weaknesses of R-CNN map directly to the fixes that came next. Shared computation fixed the repeated CNN passes in Fast R-CNN. A learned proposal network replaced selective search in Faster R-CNN.

### 10.3 Performance recommendations

Do not use R-CNN in production. Choose a modern detector covered later in this module instead.

---

## 11. Real Company Usage

### 11.1 UC Berkeley

R-CNN was developed at UC Berkeley by Ross Girshick and Jeff Donahue and Trevor Darrell and Jitendra Malik and presented at CVPR 2014.

### 11.2 Microsoft Research

Ross Girshick continued the line at Microsoft Research with Fast R-CNN in 2015. Faster R-CNN followed the same year from Shaoqing Ren and Kaiming He and Ross Girshick and Jian Sun.

### 11.3 Meta

Facebook AI Research released Mask R-CNN in 2017 and the Detectron libraries that implement the R-CNN family.

### 11.4 PASCAL VOC

The PASCAL VOC benchmark with 20 object classes was where R-CNN first showed its large jump in mean average precision.

### 11.5 Google

The TensorFlow Object Detection API from Google includes Faster R-CNN models which descend directly from R-CNN.

### 11.6 Stanford CS231n

Stanford's CS231n course on computer vision teaches R-CNN and its successors as the standard introduction to two stage detection.

### 11.7 Production architecture

R-CNN itself never ran in production at scale. Its ideas of region proposals and box regression and NMS run inside the two stage detectors that do.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a mini R-CNN that classifies proposals one by one and measure how its runtime grows with the number of proposals.

### 12.2 Step-by-step implementation

1. Write a list of candidate boxes for a sample image or generate them with selective search from OpenCV contrib.
2. Warp each region and classify it with a pretrained classifier.
3. Time the loop for 10 and 100 and 1000 proposals and plot the results.
4. Add NMS and check how many boxes survive on the same object.

### 12.3 Production-ready approach

For a real product use Faster R-CNN or a one stage detector from upcoming lessons. Keep the mini R-CNN only as a learning exercise.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug when building R-CNN style code is mixing box formats. Some code uses x1 y1 x2 y2 and some uses x y width height. Another is cropping with y and x swapped because image tensors are indexed by row first.

### 13.2 Debugging techniques

Draw the proposals on the image to check they cover the objects. Print the IoU of each proposal with the nearest true box. If no proposal reaches IoU 0.5 the classifier can never find that object.

### 13.3 Monitoring

Because R-CNN is not deployed there is nothing to monitor in production. When studying it track proposals per image and time per image to see where cost comes from.

### 13.4 Logging

When experimenting log the number of proposals and the number kept after NMS for each image. These two numbers explain most speed and accuracy changes.

### 13.5 Security

R-CNN has no special security concerns of its own. The usual rules for any vision service still apply such as limiting image size.

### 13.6 Cost optimization

R-CNN's cost comes from thousands of repeated CNN passes. That cost is exactly what made it impractical and what Fast R-CNN removes.

---

## 14. Summary

### 14.1 Key takeaways

- R-CNN proposes about 2000 regions with selective search and classifies each one with a CNN.
- It adds per class box regression and NMS to produce final detections.
- It proved ImageNet pretrained CNN features work for detection.
- It is very slow because the CNN runs separately on every region.

### 14.2 Important points to remember

- R-CNN is not used in modern production.
- IoU and box regression and NMS from R-CNN appear in every later detector.
- The next lesson covers Fast R-CNN which runs the CNN once per image to fix the slowness.

### 14.3 Quick revision

R-CNN proved region-based object detection could work by proposing candidate regions and classifying each one separately though at an extremely slow computational cost. The next lesson covers Fast R-CNN that directly fixes this slowness problem.

