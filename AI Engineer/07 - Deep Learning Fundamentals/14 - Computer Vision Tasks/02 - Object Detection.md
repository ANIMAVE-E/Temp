# Object Detection

*AI Engineer › Deep Learning Fundamentals › Computer Vision Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/object-detection

The previous lesson covered image classification answering what is in an image as a whole. Object detection goes further answering where things are located within the image finding and localizing multiple objects at once.

![An image with several objects each surrounded by a bounding box labeled with its class](../images/object-detection/1785843506486-743022960.png)

*This is exactly what object detection does: it locates and labels multiple objects within a single image.*

---

## 1. Introduction

### 1.1 What is it?

Object detection finds every object of interest in an image. For each one it returns three things: a bounding box that marks where it is a class label that says what it is and a confidence score that says how sure the model is.

A bounding box is usually stored as four numbers. The (x1 y1 x2 y2) format gives the top left and bottom right corners in pixels and is what TorchVision uses. The YOLO format gives the box centre plus its width and height often divided by the image size so all values lie between 0 and 1. Mixing up these two formats is one of the most common bugs in detection code.

### 1.2 Why does it exist?

Object detection exists because many real tasks need to know not just what is in an image but where each relevant object is located and how many there are.

### 1.3 Why should you learn it?

Object detection is one of the most widely used computer vision tasks in production powering applications from autonomous vehicles to retail analytics.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A security guard watching a video feed does not just note that people are present they track where each person is and how many there are. Object detection automates exactly this kind of counting and locating task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a self-checkout system needs to know exactly how many items are on a scale and identify each one not just whether items are present overall. Object detection directly solves this by locating and labeling every individual object.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without object detection image classification alone could not handle tasks requiring counting multiple objects or knowing their locations within an image.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bounding box | A rectangle around an object stored as corners (x1 y1 x2 y2) or as centre width and height |
| Confidence score | The model's probability that a box really contains an object of the predicted class |
| IoU (intersection over union) | Overlap between two boxes. The area they share divided by the area they cover together. 1 means identical and 0 means no overlap |
| NMS (non maximum suppression) | A clean up step that keeps the highest scoring box and removes other boxes of the same class that overlap it above an IoU threshold |
| Anchor box | A preset box shape at a grid position that the model adjusts instead of predicting a box from nothing |
| Backbone neck and head | The CNN that extracts features (for example ResNet) the layers that mix features across scales (for example a feature pyramid network) and the layers that predict boxes and classes |
| mAP (mean average precision) | The standard accuracy metric. Average precision per class over recall levels then averaged over classes. COCO also averages over IoU thresholds from 0.5 to 0.95 |

### 3.2 Fundamental principles

Object detection finds every object of interest in the image draws a box around each one's location and labels each box with its class producing multiple results instead of just one.

![Finding every object of interest in the image drawing a box around each one's location and labeling each box with its class](../images/object-detection/1785767123247-64372051.png)

*This combination of location and label for potentially many objects is the defining output of object detection.*

Two ideas make detection work. First IoU measures how well a predicted box matches a true box. During training a prediction counts as a match if its IoU with a ground truth box is above a threshold such as 0.5. Second a detector deliberately predicts many overlapping candidate boxes and then removes duplicates with NMS. So the raw output of a detector is always many more boxes than there are objects.

### 3.3 Important components

- A backbone from the previous module such as ResNet-50 or MobileNetV3 that turns the image into feature maps.
- A neck such as a feature pyramid network (FPN) that combines coarse and fine feature maps so both large and small objects can be found.
- A detection head that predicts for each candidate location a class score and four box offsets.
- Post processing. A confidence threshold and NMS turn thousands of candidates into the final list.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the image through a convolutional backbone covered in an earlier module to extract features.
> - Generate candidate regions or locations that might contain an object.
> - For each candidate predict a bounding box a class label and a confidence score.
> - Filter out low-confidence or overlapping duplicate detections keeping only the best results.

### 4.2 Internal processing

There are three main families. Two stage detectors such as Faster R-CNN first propose around a thousand regions that might contain an object and then classify and refine each proposal. They are accurate but slower. One stage detectors such as YOLO SSD and RetinaNet predict classes and boxes directly at every position of a grid in a single pass which is fast enough for real time video. Transformer based detectors such as DETR predict a fixed set of boxes and match them one to one with the ground truth so they do not need NMS.

Training needs a combined loss. A classification loss teaches the head which class (or background) each candidate is and a box regression loss teaches it how to shift and resize the candidate to fit the object. The next module covers R-CNN Fast R-CNN Faster R-CNN YOLO SSD RetinaNet and DETR one by one.

### 4.3 Data flow

An image flows through the backbone to produce features that then flow into a detection head that outputs a list of boxes labels and confidence scores.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Image classification produces one label for the whole image while object detection produces many boxes and labels one per object found a fundamentally different kind of output.

![Image classification producing one label for the whole image object detection producing many boxes and labels one per object found and this being a fundamentally different kind of output](../images/object-detection/1785767124706-913622952.png)

*This shift from a single output to a variable-length list of outputs is exactly what makes object detection architecturally distinct from classification.*

### 5.2 Component interaction

- Object detection uses the same backbones as image classification from the previous lesson usually pretrained on ImageNet.
- The Object Detection Models module that follows this one covers specific detectors from R-CNN to DETR.
- Semantic segmentation in the next lesson labels every pixel instead of drawing boxes and instance segmentation after it combines both ideas.

### 5.3 Scalability considerations

Detectors trade speed against accuracy. The table shows TorchVision models measured on the COCO validation set (box mAP averaged over IoU 0.5 to 0.95).

| Model | Type | Parameters | GFLOPs | COCO box mAP |
|---|---|---|---|---|
| SSDlite320 MobileNetV3 | One stage | 3.4M | 0.6 | 21.3 |
| Faster R-CNN MobileNetV3 FPN | Two stage | 19.4M | 4.5 | 32.8 |
| Faster R-CNN ResNet-50 FPN | Two stage | 41.8M | 134 | 37.0 |
| RetinaNet ResNet-50 FPN v2 | One stage | 38.2M | 152 | 41.5 |
| Faster R-CNN ResNet-50 FPN v2 | Two stage | 43.7M | 280 | 46.7 |

Detection is far more expensive than classification because it runs at higher resolution (often 800 pixels on the short side) and evaluates thousands of candidate boxes. Faster R-CNN ResNet-50 needs over 30 times the compute of a ResNet-50 classifier.

### 5.4 Where it fits in production

Object detection powers production systems like autonomous vehicle perception retail shelf analysis and video surveillance.

---

## 6. Examples

### 6.1 Beginner example

Compute IoU by hand and check it against TorchVision's box_iou. Boxes are in (x1 y1 x2 y2) format.

```python
import torch
from torchvision.ops import box_iou


def iou(a, b):
    x1, y1 = max(a[0], b[0]), max(a[1], b[1])
    x2, y2 = min(a[2], b[2]), min(a[3], b[3])
    inter = max(0, x2 - x1) * max(0, y2 - y1)
    area_a = (a[2] - a[0]) * (a[3] - a[1])
    area_b = (b[2] - b[0]) * (b[3] - b[1])
    return inter / (area_a + area_b - inter)


truth = [50, 50, 150, 150]
pred_good = [60, 55, 160, 150]
pred_poor = [120, 120, 220, 220]

print("good prediction IoU:", round(iou(truth, pred_good), 3))
print("poor prediction IoU:", round(iou(truth, pred_poor), 3))
print("torchvision check:  ", box_iou(torch.tensor([truth], dtype=torch.float),
                                       torch.tensor([pred_good, pred_poor], dtype=torch.float)).round(decimals=3))
```

```text
good prediction IoU: 0.781
poor prediction IoU: 0.047
torchvision check:   tensor([[0.7810, 0.0470]])
```

The good prediction has IoU 0.78 so it counts as correct at the usual 0.5 threshold. The poor one overlaps only a corner (IoU 0.05) and counts as a miss plus a false positive.

### 6.2 Intermediate example

A detector returns many overlapping boxes. Here five raw boxes for two real objects go through a confidence threshold and then NMS. The hand written greedy NMS gives the same answer as torchvision.ops.nms.

```python
import torch
from torchvision.ops import box_iou, nms

boxes = torch.tensor([
    [48, 52, 152, 148],
    [55, 50, 160, 155],
    [45, 45, 145, 150],
    [300, 80, 400, 200],
    [310, 90, 395, 205],
], dtype=torch.float)
scores = torch.tensor([0.92, 0.85, 0.30, 0.88, 0.60])

keep = scores > 0.5
boxes, scores = boxes[keep], scores[keep]
print("after confidence threshold:", len(boxes), "boxes")


def greedy_nms(boxes, scores, threshold):
    order = scores.argsort(descending=True)
    kept = []
    while len(order) > 0:
        best = order[0]
        kept.append(best.item())
        overlaps = box_iou(boxes[best].unsqueeze(0), boxes[order[1:]])[0]
        order = order[1:][overlaps <= threshold]
    return kept


print("hand written NMS keeps:", greedy_nms(boxes, scores, 0.5))
print("torchvision NMS keeps: ", nms(boxes, scores, 0.5).tolist())
print("final boxes:", boxes[nms(boxes, scores, 0.5)].int().tolist())
```

```text
after confidence threshold: 4 boxes
hand written NMS keeps: [0, 2]
torchvision NMS keeps:  [0, 2]
final boxes: [[48, 52, 152, 148], [300, 80, 400, 200]]
```

Five raw boxes become two which is one per real object. In a multi class detector NMS is run separately per class (torchvision.ops.batched_nms does this) so a person box does not suppress an overlapping bicycle box.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Autonomous vehicles use object detection continuously to identify and locate pedestrians other vehicles and obstacles in real time.

---

## 7. Code Implementation

### 7.1 Complete implementation

TorchVision detectors take a list of image tensors with values between 0 and 1. In training mode you also pass targets (boxes and labels) and the model returns its losses. In evaluation mode it returns boxes labels and scores. The example below builds a small Faster R-CNN with random weights and two object classes (label 0 is reserved for background so num_classes is 3) so it runs without any download.

```python
import torch
from torchvision.models.detection import fasterrcnn_mobilenet_v3_large_fpn

torch.manual_seed(0)
model = fasterrcnn_mobilenet_v3_large_fpn(weights=None, weights_backbone=None, num_classes=3)

image = torch.rand(3, 320, 480)
target = {
    "boxes": torch.tensor([[40.0, 60.0, 200.0, 220.0], [250.0, 100.0, 420.0, 300.0]]),
    "labels": torch.tensor([1, 2]),
}

model.train()
losses = model([image], [target])
for name, value in losses.items():
    print(f"{name:18} {value.item():.3f}")
total = sum(losses.values())
total.backward()

model.eval()
with torch.no_grad():
    prediction = model([image])[0]
print("prediction keys:", list(prediction.keys()))
print("boxes tensor shape:", tuple(prediction["boxes"].shape))
```

```text
loss_classifier    1.110
loss_box_reg       0.128
loss_objectness    0.696
loss_rpn_box_reg   0.057
prediction keys: ['boxes', 'labels', 'scores']
boxes tensor shape: (100, 4)
```

The four losses are the region proposal network's objectness and box losses and the second stage's classification and box losses. The untrained model returns up to 100 boxes (the default limit per image) that mean nothing yet. To detect real objects load COCO pretrained weights and keep only confident boxes as below. This version downloads about 75 MB the first time.

```python
import torch
from torchvision.models.detection import fasterrcnn_mobilenet_v3_large_fpn, FasterRCNN_MobileNet_V3_Large_FPN_Weights

weights = FasterRCNN_MobileNet_V3_Large_FPN_Weights.COCO_V1
model = fasterrcnn_mobilenet_v3_large_fpn(weights=weights, box_score_thresh=0.5).eval()
preprocess = weights.transforms()
categories = weights.meta["categories"]

image = torch.randint(0, 256, (3, 480, 640), dtype=torch.uint8)
with torch.no_grad():
    prediction = model([preprocess(image)])[0]

for box, label, score in zip(prediction["boxes"], prediction["labels"], prediction["scores"]):
    print(categories[label], round(score.item(), 2), box.int().tolist())
```

### 7.2 Code explanation

- weights_backbone=None matters. Without it TorchVision downloads ImageNet weights for the backbone even when weights=None.
- Targets are a list of dictionaries with boxes in (x1 y1 x2 y2) pixel format and integer labels starting at 1.
- In train mode the model returns a dictionary of losses that you sum and backpropagate. In eval mode it returns one dictionary per image with boxes labels and scores already passed through NMS.
- box_score_thresh drops low confidence boxes inside the model. weights.meta['categories'] maps label numbers to COCO class names.

### 7.3 Best coding practices

- Filter detections by a confidence threshold to remove low-quality unreliable predictions.
- Use non-maximum suppression to remove duplicate overlapping detections of the same object.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision. Faster R-CNN RetinaNet FCOS SSD and SSDlite with COCO weights plus box_iou nms and batched_nms in torchvision.ops.
- Ultralytics YOLO. A popular package for training and running YOLO models. Its code is AGPL-3.0 licensed so commercial closed source use needs an enterprise licence.
- Detectron2 (Meta) and MMDetection (OpenMMLab). Research grade toolkits with many detectors and pretrained configs.
- Hugging Face Transformers. DETR RT-DETR and other detectors through AutoModelForObjectDetection.

### 8.2 Frameworks

Most major deep learning frameworks provide object detection support either built in or through popular open-source extensions.

### 8.3 Tools

Annotation tools such as CVAT and Label Studio are used to draw training boxes. pycocotools or torchmetrics' MeanAveragePrecision compute COCO style mAP. Visualising boxes on images (for example torchvision.utils.draw_bounding_boxes) is the fastest way to spot box format or scaling bugs.

### 8.4 When to use each

Use object detection when the task needs to know both what objects are present and where each one is located.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides both location and identity for every relevant object in an image.
- Handles images with multiple objects naturally unlike single-label classification.

### 9.2 Drawbacks

- More computationally expensive than image classification.
- Bounding boxes only approximate object shape missing precise pixel-level detail.

### 9.3 Trade-offs

Object detection trades speed and simplicity for the ability to locate and count multiple objects a trade-off well justified whenever spatial information matters.

### 9.4 Common mistakes

- Not filtering out low-confidence detections leading to noisy unreliable results.
- Forgetting to apply non-maximum suppression resulting in duplicate boxes for the same object.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice fine-tunes a pretrained object detection model rather than training one from scratch given the complexity of the task.

### 10.2 Optimization techniques

Tune confidence thresholds and non-maximum suppression settings carefully based on the specific application's tolerance for false positives and negatives.

### 10.3 Performance recommendations

Choose an object detection architecture covered in a later module that matches the task's accuracy and speed requirements.

---

## 11. Real Company Usage

### 11.1 Microsoft COCO

The COCO dataset (Common Objects in Context) was released in 2014 by Microsoft with academic partners. Its 80 object categories and its mAP metric are still the standard way detectors are compared.

### 11.2 Meta Detectron2

Meta AI open sourced Detectron2 in 2019. It is its platform for detection and segmentation research and is used by many companies and universities as a starting point.

### 11.3 Amazon Just Walk Out

Amazon describes its Just Walk Out checkout free store technology as combining computer vision sensor fusion and deep learning to see which products shoppers take from the shelves.

### 11.4 Waymo

Waymo's self driving vehicles detect pedestrians cyclists and vehicles from camera and lidar data. Its public Waymo Open Dataset includes labelled 2D and 3D boxes used to benchmark detection research.

### 11.5 Traffic enforcement in India

Indian cities including Bengaluru use AI enabled traffic cameras that detect vehicles riders and number plates to flag violations such as riding without a helmet or jumping a signal and generate e-challans.

### 11.6 Production architecture

A production detector is usually a pretrained model fine-tuned on the company's own labelled images. It runs on GPUs or edge devices with tuned score and NMS thresholds and often feeds a tracker that follows each object across video frames.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use a pretrained object detection model to find and label objects in a set of real photos and visualize the results.

### 12.2 Step-by-step implementation

1. Load a pretrained object detection model.
2. Run it on a set of photos containing multiple objects.
3. Filter detections by a confidence threshold.
4. Draw and visualize the resulting bounding boxes and labels on each photo.

### 12.3 Production-ready approach

A production-ready approach fine-tunes a pretrained detector applies confidence filtering and non-maximum suppression and validates on real-world data before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are mixing box formats (corners versus centre and size or pixels versus 0 to 1 values) forgetting to rescale boxes after resizing the image and starting class labels at 0 when the library reserves 0 for background. Not applying NMS leads to several boxes on the same object.

### 13.2 Debugging techniques

If detections seem inconsistent visualize the raw unfiltered predictions before any confidence thresholding or suppression to isolate the issue.

### 13.3 Monitoring

Monitor detection counts and confidence distributions in production to catch unexpected changes in input data over time.

### 13.4 Logging

Log detected boxes labels and confidence scores for every prediction made in production for later auditing.

### 13.5 Security

Detectors can be fooled by adversarial patches. Researchers have printed patterns that make a person invisible to a person detector or make a stop sign go undetected. Safety critical systems should not rely on a single camera model. Detection on people also raises privacy questions so blur faces and number plates in stored footage where the law or policy requires it.

### 13.6 Cost optimization

Choosing a faster more efficient detection architecture covered in a later module can significantly reduce inference cost for real-time applications.

---

## 14. Summary

### 14.1 Key takeaways

- Object detection finds and locates multiple objects within an image.
- It produces bounding boxes class labels and confidence scores for each detection.
- It is more computationally expensive than image classification but provides essential location information.

### 14.2 Important points to remember

- Filter low-confidence detections and apply non-maximum suppression for reliable results.
- Object detection is widely used in production across many industries.
- The next lesson covers semantic segmentation that labels every pixel instead of drawing boxes.

### 14.3 Quick revision

Object detection finds and locates multiple objects in an image producing bounding boxes and labels for each one found. The next lesson covers semantic segmentation that goes even further labeling every single pixel instead of drawing a box around each object.

