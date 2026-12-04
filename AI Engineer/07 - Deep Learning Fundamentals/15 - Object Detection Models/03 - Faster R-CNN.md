# Faster R-CNN

*AI Engineer › Deep Learning Fundamentals › Object Detection Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/faster-r-cnn

The previous lesson covered Fast R-CNN which shares one feature map across all regions in an image. Faster R-CNN takes the final step in this progression. It makes the region proposal step itself learnable instead of relying on selective search.

![Shared CNN features with a region proposal network learning the proposals too fully end to end as in Faster R-CNN](../images/faster-r-cnn/1785843560135-314603873.png)

*This is exactly what Faster R-CNN added: a learned region proposal network making the whole pipeline end to end.*

---

## 1. Introduction

### 1.1 What is it?

Faster R-CNN was published in 2015 by Shaoqing Ren and Kaiming He and Ross Girshick and Jian Sun at Microsoft Research. It adds a small Region Proposal Network or RPN that runs on the same feature map as the detector. The RPN suggests about 300 promising boxes per image in a few milliseconds. These boxes then go through the Fast R-CNN head from the previous lesson for final classification and box refinement.

### 1.2 Why does it exist?

After Fast R-CNN the network took about 0.3 seconds per image but selective search still took about 2 seconds on a CPU. Proposals had become the bottleneck. Selective search also could not learn from data so its boxes were no better for cars than for cats. Faster R-CNN exists to make proposals both fast and learned.

### 1.3 Why should you learn it?

Faster R-CNN is the classic two stage detector and is still a standard baseline in research papers and libraries. It also introduced anchor boxes which many later detectors including several YOLO versions and SSD and RetinaNet use in some form. Understanding the RPN makes the next lessons much easier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Replacing a manual rule-based sorting process with a trained employee who learns to spot promising items more accurately over time produces better more adaptable results. Faster R-CNN replaces its manual rule-based region proposal step with a trained learnable network in this same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team using Fast R-CNN covered in the previous lesson finds the separate selective search step still limits both speed and accuracy since it cannot adapt to the specific task. Faster R-CNN directly solves this by making proposals learnable.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a learned proposal stage detection could not run anywhere near real time and proposals could not improve with more training data. The RPN shares almost all of its computation with the detector so good proposals become nearly free.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Faster R-CNN | A two stage detector made of a Region Proposal Network plus a Fast R-CNN head on a shared backbone |
| Region Proposal Network | A small convolutional network that scores anchors for objectness and adjusts their boxes |
| Anchor boxes | Fixed reference boxes of several sizes and shapes placed at every feature map position |
| Objectness | The RPN score for whether an anchor contains any object at all regardless of class |
| Two stage detector | A detector that first proposes regions and then classifies and refines each one |
| FPN | Feature Pyramid Network. A backbone add on from 2017 that gives feature maps at several scales so small and large objects are both handled well |

### 3.2 Fundamental principles

Fast R-CNN still relied on selective search for proposals. That algorithm was slow and not learned and became the new bottleneck. Faster R-CNN replaces it with a learned network that reads the same feature map the detector already computed.

![Fast R-CNN still relying on selective search for proposals this traditional algorithm being slow and not learned and it becoming the new bottleneck to fix](../images/faster-r-cnn/1785767827378-840595713.png)

*This exact remaining bottleneck from Fast R-CNN covered in the previous lesson is precisely what Faster R-CNN was designed to eliminate.*

### 3.3 Important components

- A shared backbone such as VGG16 or ResNet with FPN that computes the feature map once.
- Anchor boxes at every feature map position. The original paper used 3 sizes of 128 and 256 and 512 pixels times 3 aspect ratios of 1:2 and 1:1 and 2:1 which gives 9 anchors per position.
- The RPN head which is a 3 by 3 convolution followed by two 1 by 1 convolutions for objectness scores and box offsets.
- Proposal selection which keeps the top scoring boxes after NMS with an IoU threshold of 0.7.
- The Fast R-CNN head with RoI pooling or RoIAlign that classifies each proposal and refines its box.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the image through the shared backbone once to get the feature map.
> - Place anchors of several sizes and shapes at every feature map position.
> - Run the RPN to score each anchor for objectness and predict offsets that adjust it.
> - Keep the best adjusted anchors after NMS as proposals. About 2000 during training and 300 at test time in the original paper.
> - Apply RoI pooling to get fixed size features for each proposal.
> - Classify each proposal and refine its box exactly as in Fast R-CNN and run NMS per class.

### 4.2 Internal processing

The RPN slides a small 3 by 3 convolution over the shared feature map. At each position it predicts one objectness score and four box offsets for each of the k anchors placed there. During training an anchor is labelled positive if its IoU with a true box is at least 0.7 or if it is the best anchor for that box. It is labelled negative if its IoU is below 0.3 with every true box. Anchors in between are ignored. Each image samples 256 anchors with up to half positive. The RPN loss is binary classification for objectness plus smooth L1 for the offsets of positive anchors.

The whole model has four losses. Two belong to the RPN for objectness and proposal boxes. Two belong to the detection head for class and final box. The original paper trained the RPN and the head in four alternating steps. Modern implementations such as torchvision simply add the four losses and train everything together which works just as well.

### 4.3 Data flow

An image flows through the backbone once. Its feature map goes to the RPN which outputs scored proposals. The same feature map is then RoI pooled at those proposals and the head outputs class scores and refined boxes. With VGG16 the whole pipeline ran at about 5 frames per second on a GPU in 2015 and reached 73.2 percent mAP on PASCAL VOC 2007.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A region proposal network scans the same shared feature map and learns to suggest promising regions directly with no separate non-learned algorithm needed anymore.

![A region proposal network scanning the same shared feature map learning to suggest promising regions directly and no separate non-learned algorithm being needed anymore](../images/faster-r-cnn/1785767828967-969653781.png)

*This fully learned proposal mechanism is exactly what completes Faster R-CNN's transformation into an end-to-end trainable detection system.*

### 5.2 Component interaction

- Faster R-CNN replaces Fast R-CNN's selective search step with the learned RPN.
- It reuses RoI pooling and the shared backbone from Fast R-CNN.
- Mask R-CNN adds a mask branch on top and Keypoint R-CNN adds a keypoint branch. Both appeared in the Computer Vision Tasks module.
- YOLO in the next lesson drops the proposal stage completely and predicts boxes in a single pass for real time speed.

### 5.3 Scalability considerations

Faster R-CNN is accurate but its second stage still runs once per proposal. That makes it slower than one stage detectors such as YOLO and SSD. With an FPN backbone it handles objects of very different sizes well because each anchor size is matched to a suitable feature level.

### 5.4 Where it fits in production

Faster R-CNN is still used when accuracy on small or crowded objects matters more than frame rate and when a well understood baseline is needed. For real time video newer one stage detectors and transformer detectors are now more common.

---

## 6. Examples

### 6.1 Beginner example

Generate anchors and label them the way the RPN does during training. The code places 9 anchors at each position of a 16 by 16 feature map with stride 16 which covers a 256 by 256 image. It then labels each anchor against one true box using the 0.7 and 0.3 IoU thresholds.

```python
import torch

def make_anchors(feat_h, feat_w, stride, scales=(64, 128, 256), ratios=(0.5, 1.0, 2.0)):
    base = []
    for r in ratios:
        for s in scales:
            w, h = s / r ** 0.5, s * r ** 0.5
            base.append([-w / 2, -h / 2, w / 2, h / 2])
    base = torch.tensor(base)
    ys, xs = torch.meshgrid(torch.arange(feat_h), torch.arange(feat_w), indexing="ij")
    centers = torch.stack([xs, ys, xs, ys], dim=-1).reshape(-1, 1, 4) * stride + stride / 2
    return (centers + base).reshape(-1, 4)

def box_iou(a, b):
    area_a = (a[:, 2] - a[:, 0]) * (a[:, 3] - a[:, 1])
    area_b = (b[:, 2] - b[:, 0]) * (b[:, 3] - b[:, 1])
    lt = torch.max(a[:, None, :2], b[None, :, :2])
    rb = torch.min(a[:, None, 2:], b[None, :, 2:])
    inter = (rb - lt).clamp(min=0).prod(dim=2)
    return inter / (area_a[:, None] + area_b[None, :] - inter)

anchors = make_anchors(feat_h=16, feat_w=16, stride=16)
print("Anchors:", tuple(anchors.shape))  # (2304, 4)

gt_boxes = torch.tensor([[40.0, 60.0, 170.0, 190.0]])
iou = box_iou(anchors, gt_boxes).squeeze(1)

labels = torch.full((len(anchors),), -1)
labels[iou < 0.3] = 0
labels[iou >= 0.7] = 1
labels[iou.argmax()] = 1

print("Best anchor IoU:", round(iou.max().item(), 3))  # 0.912
print("Positive anchors:", int((labels == 1).sum()))  # 5
print("Ignored anchors:", int((labels == -1).sum()))  # 138
print("Negative anchors:", int((labels == 0).sum()))  # 2161

```

Out of 2304 anchors only 5 are positive and 2161 are negative. This imbalance is normal for detection and it is why the RPN samples 256 anchors with up to half positive instead of using all of them. The 138 anchors with IoU between 0.3 and 0.7 are ignored because they are too ambiguous to teach either way.

### 6.2 Intermediate example

Build the RPN head itself. It is just three convolution layers. For a 16 by 16 feature map with 9 anchors it outputs 9 objectness maps and 36 offset maps. The top scoring anchors become proposals.

```python
import torch
import torch.nn as nn

class RPNHead(nn.Module):
    def __init__(self, in_channels=256, num_anchors=9):
        super().__init__()
        self.conv = nn.Conv2d(in_channels, in_channels, kernel_size=3, padding=1)
        self.objectness = nn.Conv2d(in_channels, num_anchors, kernel_size=1)
        self.box_deltas = nn.Conv2d(in_channels, num_anchors * 4, kernel_size=1)

    def forward(self, features):
        x = torch.relu(self.conv(features))
        return self.objectness(x), self.box_deltas(x)

torch.manual_seed(0)
features = torch.rand(1, 256, 16, 16)
rpn = RPNHead()
scores, deltas = rpn(features)

print("Objectness:", tuple(scores.shape))  # (1, 9, 16, 16)
print("Box deltas:", tuple(deltas.shape))  # (1, 36, 16, 16)

flat_scores = scores.permute(0, 2, 3, 1).reshape(-1)
top = flat_scores.topk(300).indices
print("Anchors scored:", flat_scores.numel())  # 2304
print("Kept before NMS:", len(top))  # 300
print("RPN parameters:", sum(p.numel() for p in rpn.parameters()))  # 601645

```

The whole RPN head has about 0.6 million parameters which is tiny compared with the backbone. That is why proposals cost almost nothing once the feature map exists. In a real model the 300 top anchors would be adjusted by their offsets and filtered with NMS before going to the second stage.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Faster R-CNN with ResNet and FPN backbones has been a default baseline on the COCO benchmark for years. It is widely used where accuracy matters more than speed such as analysing medical scans or satellite images.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete fine tuning and inference script with torchvision. It loads Faster R-CNN v2 pretrained on COCO and replaces the box predictor for 3 classes which means background plus two of your own. It runs one training step and then predicts. It needs torchvision installed and downloads the weights on the first run.

```python
import torch
from torchvision.models.detection import fasterrcnn_resnet50_fpn_v2, FasterRCNN_ResNet50_FPN_V2_Weights
from torchvision.models.detection.faster_rcnn import FastRCNNPredictor

num_classes = 3

model = fasterrcnn_resnet50_fpn_v2(weights=FasterRCNN_ResNet50_FPN_V2_Weights.DEFAULT)
in_features = model.roi_heads.box_predictor.cls_score.in_features
model.roi_heads.box_predictor = FastRCNNPredictor(in_features, num_classes)

images = [torch.rand(3, 480, 640)]
targets = [{
    "boxes": torch.tensor([[100.0, 120.0, 260.0, 300.0]]),
    "labels": torch.tensor([1]),
}]

optimizer = torch.optim.SGD(model.parameters(), lr=0.005, momentum=0.9, weight_decay=1e-4)

model.train()
loss_dict = model(images, targets)
loss = sum(loss_dict.values())
optimizer.zero_grad()
loss.backward()
optimizer.step()
print({name: round(value.item(), 3) for name, value in loss_dict.items()})

model.eval()
with torch.no_grad():
    result = model(images)[0]
keep = result["scores"] > 0.5
print("Boxes:", result["boxes"][keep])
print("Labels:", result["labels"][keep])

```

### 7.2 Code explanation

- fasterrcnn_resnet50_fpn_v2 is the improved torchvision version with a ResNet50 FPN backbone and better training recipe than the original fasterrcnn_resnet50_fpn.
- Replacing box_predictor with FastRCNNPredictor changes only the final classifier and box layers to match your number of classes.
- In train mode the model needs targets and returns a dictionary of four losses named loss_classifier and loss_box_reg and loss_objectness and loss_rpn_box_reg.
- In eval mode it returns boxes and labels and scores for each image.
- Boxes are in x1 y1 x2 y2 pixel format and label 0 is reserved for background.

### 7.3 Best coding practices

- Start from pretrained weights and replace only the predictor for a new task.
- Check the anchor sizes cover your object sizes. Very small objects may need smaller anchors or higher input resolution.
- Keep label 0 for background and number your own classes from 1.
- Filter predictions by score before using them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchvision provides pretrained Faster R-CNN models with ResNet50 FPN and MobileNetV3 backbones.
- Detectron2 from Meta offers a highly configurable Faster R-CNN with many backbones.
- MMDetection from OpenMMLab includes Faster R-CNN and most later detectors with matching configs.

### 8.2 Frameworks

PyTorch based libraries dominate. The TensorFlow Object Detection API also provides Faster R-CNN models. All of them expose the anchor generator and RPN settings so you can tune them.

### 8.3 Tools

pycocotools computes COCO mAP for evaluation. Drawing boxes on validation images and checking RPN proposals before the second stage is the fastest way to spot problems.

### 8.4 When to use each

Use Faster R-CNN when accuracy on small or crowded objects matters and a few frames per second is acceptable. Use a one stage detector such as YOLO for real time video on modest hardware.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Proposals are learned and almost free because the RPN shares the backbone.
- Strong accuracy and well understood behaviour which makes it a reliable baseline.
- Easy to extend with extra heads such as masks in Mask R-CNN or keypoints in Keypoint R-CNN.

### 9.2 Drawbacks

- Slower than one stage detectors because the second stage runs per proposal.
- Many settings to tune including anchor sizes and ratios and proposal counts and NMS thresholds.
- Still relies on hand designed anchors and NMS which later detectors such as DETR remove.

### 9.3 Trade-offs

Faster R-CNN trades some speed for accuracy. That trade suits work such as medical or satellite image analysis where a missed object costs more than a slower result.

### 9.4 Common mistakes

- Using Faster R-CNN for real time apps on weak hardware where a one stage detector fits better.
- Keeping default anchor sizes when objects in the dataset are much smaller or larger.
- Forgetting that label 0 means background when building targets.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice fine tunes a COCO pretrained Faster R-CNN and reports COCO style mAP. For speed sensitive products teams compare it with a one stage detector before choosing.

### 10.2 Optimization techniques

Tune anchor scales and aspect ratios to match your object sizes. Lower the number of proposals at test time to trade a little recall for speed. Use an FPN backbone for scenes with both tiny and large objects.

### 10.3 Performance recommendations

Start from pretrained weights to save training time. Use the MobileNetV3 backbone version in torchvision when you need Faster R-CNN on limited hardware.

---

## 11. Real Company Usage

### 11.1 Microsoft Research

Faster R-CNN was developed at Microsoft Research and presented at NeurIPS 2015. A ResNet based Faster R-CNN won the ImageNet and COCO detection challenges in 2015.

### 11.2 Meta

Facebook AI Research built Mask R-CNN on top of Faster R-CNN and ships Faster R-CNN as a core model in Detectron2.

### 11.3 Google

The TensorFlow Object Detection API from Google includes Faster R-CNN models with several backbones.

### 11.4 PyTorch torchvision

torchvision ships pretrained Faster R-CNN models and uses the same RPN and RoI head design for its Mask R-CNN and Keypoint R-CNN models.

### 11.5 OpenMMLab

MMDetection from OpenMMLab includes Faster R-CNN as a standard baseline that many research papers compare against.

### 11.6 Research benchmarks

Papers on COCO and PASCAL VOC and many domain datasets such as medical and aerial imagery commonly report Faster R-CNN as a two stage baseline.

### 11.7 Production architecture

A typical production setup fine tunes a pretrained Faster R-CNN and serves it on a GPU with batching. It filters detections by score and passes them to business logic. It is common in offline or near real time pipelines rather than on phones.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine tune a pretrained Faster R-CNN on a small custom dataset such as helmets on construction sites and evaluate its accuracy.

### 12.2 Step-by-step implementation

1. Load fasterrcnn_resnet50_fpn_v2 with pretrained weights and replace the box predictor for your classes.
2. Prepare a dataset that returns an image tensor and a target dictionary with boxes and labels.
3. Fine tune for a few epochs and watch all four losses fall.
4. Evaluate COCO style mAP on a held out set with pycocotools.

### 12.3 Production-ready approach

A production ready approach fine tunes a pretrained model and tunes anchors and score thresholds on validation data. It measures mAP and latency on the target hardware and compares with a one stage detector before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing boxes in x y width height format instead of x1 y1 x2 y2. Another is giving boxes with zero width or height which makes the box regression loss fail. A third is using default anchors that do not match the object sizes in the dataset.

### 13.2 Debugging techniques

If recall is poor inspect the RPN proposals directly. If no proposal overlaps a missed object the anchors or input resolution are the problem. If proposals are good but final boxes are wrong look at the second stage classifier and the class balance of your data.

### 13.3 Monitoring

Monitor the number of detections per image and the score distribution and the per class counts over time. Spot check precision and recall on freshly labelled samples.

### 13.4 Logging

Log boxes and labels and scores with the model version for each prediction so errors can be traced later.

### 13.5 Security

Limit input image size and file type before running detection. Very large images can exhaust GPU memory and slow every other request.

### 13.6 Cost optimization

Reduce cost with a lighter backbone such as MobileNetV3 or fewer test time proposals or lower input resolution. Measure the accuracy drop each change causes before shipping it.

---

## 14. Summary

### 14.1 Key takeaways

- Faster R-CNN replaces selective search with a learned Region Proposal Network.
- The RPN scores anchors for objectness and adjusts them using the shared feature map.
- Four losses train the RPN and the detection head together.
- It is a strong and well understood two stage baseline.

### 14.2 Important points to remember

- Faster R-CNN is slower than one stage detectors but strong on small and crowded objects.
- Anchor sizes and ratios should match the object sizes in your data.
- The next lesson covers YOLO which skips the two stage structure for real time speed.

### 14.3 Quick revision

Faster R-CNN completes the R-CNN family's evolution by making region proposal itself learnable producing a fully trainable accurate detection pipeline. The next lesson covers YOLO that takes a completely different approach skipping the two-stage structure entirely for real-time detection speed.

