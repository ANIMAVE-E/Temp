# SSD

*AI Engineer › Deep Learning Fundamentals › Object Detection Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/ssd

The previous lesson covered YOLO predicting boxes and classes in one unified pass. SSD shares this same single-pass philosophy but uses a different detection structure predicting from multiple feature map scales simultaneously.

![A whole image with predictions made at multiple feature map scales in one pass detecting objects at different sizes as in SSD](../images/ssd/1785843563274-146118091.png)

*This is exactly what SSD does: it detects objects of different sizes by predicting at multiple feature map scales in a single pass.*

---

## 1. Introduction

### 1.1 What is it?

SSD short for Single Shot MultiBox Detector predicts object boxes and classes directly from several feature maps of different resolutions in one forward pass of the network. It was introduced by Wei Liu and colleagues at ECCV 2016. There is no separate region proposal stage as in Faster R-CNN. Every prediction comes from small convolution filters that slide over the feature maps.

### 1.2 Why does it exist?

SSD exists to combine the speed of single-pass detection seen in YOLO in the previous lesson with better handling of objects of very different sizes in the same image. The original YOLO predicted from one coarse 7x7 grid so small objects that shared a cell were easily missed. SSD fixes this by spreading predictions over six feature maps from fine to coarse.

### 1.3 Why should you learn it?

SSD demonstrates an important technique using multiple feature map scales that appears throughout modern detection and segmentation architectures for handling objects of varying sizes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Using both a wide-angle lens and a zoom lens together lets a photographer capture both the big picture and fine details in the same shoot. SSD applies this same idea using feature maps at different resolutions to catch both large and small objects.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their single-pass detector struggles with small objects in a scene that also contains large ones. SSD directly addresses this by predicting from multiple feature map scales each better suited to a different object size.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a multi-scale approach like SSD's single-pass detectors could struggle to detect objects that vary dramatically in size within the same image.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| SSD | Single Shot MultiBox Detector that predicts boxes and classes from multiple feature map scales in one pass |
| Default boxes | Fixed reference boxes of several sizes and aspect ratios placed at every feature map cell much like anchor boxes in Faster R-CNN |
| Multi-scale feature maps | Feature maps of different resolutions where fine maps catch small objects and coarse maps catch large ones |
| Matching | Assigning each ground truth box to default boxes whose IoU with it is at least 0.5 so those boxes become positives |
| Hard negative mining | Keeping only the background boxes with the highest loss so negatives outnumber positives by at most 3 to 1 |
| SSDLite | A lighter SSD variant that uses depthwise separable convolutions in the prediction heads for mobile devices |

### 3.2 Fundamental principles

Early high-resolution feature maps are good for detecting small objects while later low-resolution feature maps are good for large objects. SSD predicts from several different feature map sizes to handle both well.

![Early high-resolution feature maps being good for small objects later low-resolution feature maps being good for large objects and SSD predicting from several different feature map sizes](../images/ssd/1785767998654-538306624.png)

*This multi-scale prediction is exactly what lets SSD detect objects of very different sizes within the same single pass.*

### 3.3 Important components

- A backbone network such as VGG16 in the original paper or MobileNet in mobile versions that produces the early feature maps.
- Extra convolution layers added after the backbone that keep shrinking the feature map from 19x19 down to 1x1.
- Default boxes at every cell of every chosen feature map with a scale that grows as the map gets coarser.
- Small 3x3 convolution heads on each feature map that output class scores and four box offsets for every default box.
- Non-maximum suppression from an earlier lesson that removes duplicate boxes after predictions from all scales are merged.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the image through a convolutional backbone covered in an earlier module extracting feature maps at several different depths.
> - At each feature map scale place default boxes at every location.
> - Predict class scores and box adjustments for each default box at every scale.
> - Combine predictions across all scales applying non-maximum suppression covered in an earlier lesson to produce the final detections.

### 4.2 Internal processing

Internally SSD attaches a small 3x3 convolution head to each of the six feature maps. If a map has k default boxes per cell and the dataset has c classes including background then the head outputs k times (c + 4) numbers per cell. The c numbers are class scores and the 4 numbers are offsets that shift and stretch the default box to fit the object. Fine maps such as the 38x38 one get small default boxes and coarse maps such as the 3x3 one get large default boxes.

### 4.3 Data flow

An image flows through the backbone once with feature maps tapped off at multiple points each flowing into its own prediction head before all results are combined.

### 4.4 How SSD is trained

Training SSD needs a rule for deciding which of the thousands of default boxes should predict each real object. The paper uses three ideas that you will meet again in RetinaNet in the next lesson.

1. Matching: every ground truth box is matched to the default box with the highest IoU and also to any other default box with IoU of at least 0.5. Matched boxes are positives and the rest are background.
2. Loss: the total loss is a softmax confidence loss over classes plus a Smooth L1 localisation loss on the box offsets of positive boxes. It is divided by the number of matched boxes.
3. Hard negative mining: most default boxes are background. SSD sorts the background boxes by their confidence loss and keeps only the hardest ones so that negatives outnumber positives by at most 3 to 1.
4. Data augmentation: random crops that zoom in and zoom out on the image were essential in the paper and gave a large boost on small objects.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each feature map location gets several default box shapes and the network predicts adjustments to fit actual objects combined across all scales for the final detections.

![Each feature map location getting several default box shapes the network predicting adjustments to fit actual objects and this being combined across all scales for the final detections](../images/ssd/1785768000013-196094694.png)

*This combination of default boxes across multiple scales is the core mechanism that gives SSD its multi-scale detection capability.*

### 5.2 Component interaction

- SSD shares YOLO's single-pass philosophy covered in the previous lesson but structures detection around multiple feature map scales.
- Its default boxes work similarly to the anchor boxes used in Faster R-CNN covered in an earlier lesson.
- RetinaNet covered in the next lesson builds on this single-pass multi-scale approach while fixing a subtle accuracy issue.

### 5.3 Scalability considerations

SSD300 places 8732 default boxes on a 300x300 image. That number is fixed so inference cost does not depend on how many objects are in the picture. The price is that most of those boxes are background which is why training needs hard negative mining.

### 5.4 Where it fits in production

SSD is used in production applications needing real-time detection across a range of object sizes such as mobile and embedded vision systems.

---

## 6. Examples

### 6.1 Beginner example

Count the default boxes that SSD300 creates and see the scale used at each feature map. The paper spreads scales evenly between 0.2 and 0.9 of the image size using s_k = s_min + (s_max - s_min)(k - 1)/(m - 1) for m maps.

```python
feature_maps = [38, 19, 10, 5, 3, 1]
boxes_per_cell = [4, 6, 6, 6, 4, 4]

s_min, s_max, m = 0.2, 0.9, len(feature_maps)
total = 0
for k, (size, boxes) in enumerate(zip(feature_maps, boxes_per_cell), start=1):
    scale = s_min + (s_max - s_min) * (k - 1) / (m - 1)
    count = size * size * boxes
    total += count
    print(f"map {size:>2}x{size:<2} scale {scale:.2f} boxes {count}")

print("Total default boxes:", total)
```

Output: map 38x38 scale 0.20 has 5776 boxes. Then 19x19 at scale 0.34 gives 2166 and 10x10 at 0.48 gives 600. The 5x5 map at 0.62 gives 150 and 3x3 at 0.76 gives 36. The 1x1 map at 0.90 gives 4. The total is 8732 which is the exact number quoted in the SSD paper. Most boxes live on the finest map because small objects need the densest coverage.

### 6.2 Intermediate example

Match default boxes to one ground truth object with the 0.5 IoU rule and then pick hard negatives at a 3 to 1 ratio. This is the core of how SSD builds its training targets.

```python
import torch

def box_iou(a, b):
    top_left = torch.max(a[:, None, :2], b[None, :, :2])
    bottom_right = torch.min(a[:, None, 2:], b[None, :, 2:])
    inter = (bottom_right - top_left).clamp(min=0).prod(dim=2)
    area_a = (a[:, 2:] - a[:, :2]).prod(dim=1)
    area_b = (b[:, 2:] - b[:, :2]).prod(dim=1)
    return inter / (area_a[:, None] + area_b[None, :] - inter)

default_boxes = torch.tensor([
    [0.00, 0.00, 0.20, 0.20],
    [0.10, 0.10, 0.30, 0.30],
    [0.50, 0.50, 0.90, 0.90],
    [0.60, 0.00, 0.80, 0.20],
    [0.00, 0.60, 0.30, 0.90],
    [0.20, 0.40, 0.40, 0.60],
    [0.70, 0.30, 0.90, 0.50],
    [0.30, 0.00, 0.50, 0.20],
])
ground_truth = torch.tensor([[0.45, 0.45, 0.95, 0.95]])

iou = box_iou(default_boxes, ground_truth).squeeze(1)
positive = iou >= 0.5
print("IoU with the object:", [round(v, 2) for v in iou.tolist()])
print("Positive default boxes:", positive.nonzero().flatten().tolist())

background_loss = torch.tensor([0.10, 0.05, 0.00, 1.20, 0.30, 0.90, 0.70, 0.02])
background_loss[positive] = -1.0
num_negatives = 3 * int(positive.sum())
hardest = background_loss.argsort(descending=True)[:num_negatives]
print("Hard negatives kept for the loss:", hardest.tolist())
```

Output: the IoU list is [0.0 0.0 0.64 0.0 0.0 0.0 0.04 0.0] so only box 2 becomes a positive. With one positive SSD keeps three negatives and picks boxes 3 then 5 then 6 because they have the highest background loss. The easy negatives with almost zero loss are ignored.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> SSD with a MobileNet backbone became one of the most common on-device detectors. Google's TensorFlow Object Detection API shipped SSD MobileNet models built for TensorFlow Lite and the Coral Edge TPU examples use SSD MobileNet for live camera detection on small boards.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that runs the pretrained SSD300 model from torchvision on a photo. It needs torchvision installed and downloads the COCO weights the first time. Replace street.jpg with any photo on your machine.

```python
import torch
from PIL import Image
from torchvision.models.detection import ssd300_vgg16, SSD300_VGG16_Weights

weights = SSD300_VGG16_Weights.COCO_V1
model = ssd300_vgg16(weights=weights)
model.eval()

preprocess = weights.transforms()
categories = weights.meta["categories"]

image = Image.open("street.jpg").convert("RGB")
batch = [preprocess(image)]

with torch.no_grad():
    prediction = model(batch)[0]

for box, label, score in zip(prediction["boxes"], prediction["labels"], prediction["scores"]):
    if score >= 0.5:
        print(categories[label], round(score.item(), 2), [round(v) for v in box.tolist()])
```

### 7.2 Code explanation

- SSD300_VGG16_Weights.COCO_V1 loads weights trained on the 80 COCO classes and weights.meta["categories"] maps label ids to names.
- weights.transforms() converts the PIL image to a float tensor. The model then resizes it to 300x300 internally and returns boxes in the original image coordinates.
- The model already applies non-maximum suppression and returns at most 200 detections per image so the loop only filters by score.
- For phones swap in ssdlite320_mobilenet_v3_large from the same module which is much smaller and faster.

### 7.3 Best coding practices

- Use a pretrained SSD model and fine-tune it for new tasks rather than training from scratch.
- Choose default box configurations that match the range of object sizes expected in the target dataset.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Torchvision with ssd300_vgg16 and ssdlite320_mobilenet_v3_large pretrained on COCO.
- TensorFlow Object Detection API with SSD MobileNet and SSD ResNet50 FPN models in its model zoo.
- Intel OpenVINO Open Model Zoo with SSD models already converted for CPU and edge inference.

### 8.2 Frameworks

Most major detection frameworks provide SSD implementations often optimized for mobile and embedded deployment.

### 8.3 Tools

Draw the default boxes of each feature map on a sample image and colour matched boxes differently. This quickly shows whether your smallest objects are covered by any default box at all.

### 8.4 When to use each

Use SSD when real-time speed is needed alongside good detection across a range of object sizes especially for mobile or embedded deployment.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles objects of different sizes well through its multi-scale feature map design.
- Fast single-pass detection suitable for real-time and embedded applications.

### 9.2 Drawbacks

- Small objects are still the weak spot. The finest map comes from conv4_3 of VGG16 which has seen little context so its features are weak.
- Default box sizes and aspect ratios are hand-picked and must be tuned for unusual datasets such as tiny text or very long objects.
- Feature pyramid detectors such as RetinaNet in the next lesson later beat SSD on accuracy at similar speed.

### 9.3 Trade-offs

In the SSD paper SSD300 reached 74.3 mAP on PASCAL VOC 2007 at 59 FPS. Faster R-CNN reached 73.2 mAP at 7 FPS and the original YOLO reached 63.4 mAP at 45 FPS. So SSD gave two-stage accuracy at real-time speed on that benchmark. On COCO with many small objects the gap to stronger detectors is larger.

### 9.4 Common mistakes

- Not tuning default box scales appropriately for the specific range of object sizes in a dataset.
- Expecting SSD to match two-stage detector accuracy on very challenging small-object-heavy tasks.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses SSD for real-time applications needing good performance across a range of object sizes especially on mobile or embedded hardware.

### 10.2 Optimization techniques

Tune default box scales and aspect ratios at each feature map level to match the expected object size distribution.

### 10.3 Performance recommendations

Use a lightweight backbone covered in an earlier module when deploying SSD on resource-constrained mobile or embedded devices.

---

## 11. Real Company Usage

### 11.1 Google

Google's TensorFlow Object Detection API made SSD MobileNet a standard mobile detector and Google's MobileNetV2 paper introduced SSDLite as its detection head. Google's BlazeFace face detector in MediaPipe also uses an anchor scheme adapted from SSD.

### 11.2 PyTorch torchvision

The torchvision library ships SSD300 with a VGG16 backbone and SSDLite320 with MobileNetV3 both trained on COCO and ready for fine-tuning.

### 11.3 Intel and NVIDIA

Intel's OpenVINO model zoo and NVIDIA's TensorRT samples have both shipped SSD models as reference detectors for optimised inference on CPUs and GPUs.

### 11.4 Production architecture

A typical production setup uses SSDLite or SSD MobileNet exported to an on-device runtime such as TensorFlow Lite or ONNX Runtime. The camera frame is resized to 300x300 or 320x320 and the model runs in tens of milliseconds on a phone. A score threshold and NMS produce the final boxes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a pretrained SSD model on a dataset with objects of varying sizes and evaluate its detection quality across different scales.

### 12.2 Step-by-step implementation

1. Load a pretrained SSD model.
2. Prepare a dataset containing both small and large objects.
3. Fine-tune the model on this dataset.
4. Evaluate detection accuracy separately for small versus large objects.

### 12.3 Production-ready approach

A production-ready approach fine-tunes SSD with default box configurations matched to the target dataset optimized for the deployment device's constraints.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using default box scales poorly matched to the actual object sizes in a dataset hurting detection accuracy at specific scales.

### 13.2 Debugging techniques

If SSD misses objects of a specific size range review whether default box configurations at the relevant feature map scale cover that size well.

### 13.3 Monitoring

Monitor detection accuracy separately across different object size ranges in production to catch scale-specific issues.

### 13.4 Logging

Log detected boxes classes and the contributing feature map scale for every SSD prediction during development.

### 13.5 Security

Detectors on edge devices can be fooled by adversarial patches printed on clothes or signs. Validate inputs and do not let one detector alone drive safety-critical decisions.

### 13.6 Cost optimization

SSD's single-pass multi-scale design keeps inference cost low while covering a range of object sizes valuable for cost-sensitive real-time deployment.

---

## 14. Summary

### 14.1 Key takeaways

- SSD predicts objects from multiple feature map scales within a single pass.
- This helps it handle objects of different sizes better than a single-scale approach.
- It shares YOLO's speed-focused single-pass philosophy.

### 14.2 Important points to remember

- Default box configurations should match the expected range of object sizes.
- SSD is well suited for mobile and embedded real-time detection.
- The next lesson covers RetinaNet that fixes a subtle accuracy issue single-stage detectors share.

### 14.3 Quick revision

SSD predicts objects from multiple feature map scales in a single pass helping it handle both small and large objects while remaining fast. The next lesson covers RetinaNet that addresses a subtle accuracy issue that single-stage detectors like SSD and YOLO share.

