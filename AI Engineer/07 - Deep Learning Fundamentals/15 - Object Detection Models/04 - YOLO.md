# YOLO

*AI Engineer › Deep Learning Fundamentals › Object Detection Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/yolo

The previous lesson covered Faster R-CNN which proposes regions first and then classifies them. YOLO takes a completely different approach. It skips the proposal stage and predicts every box and class in one pass to reach real time speed.

![A whole image processed in one single pass predicting boxes and classes at real time speed as in YOLO](../images/yolo/1785843561792-86750596.png)

*This is exactly what YOLO does: it predicts every box and class in a single pass fast enough for real time use.*

---

## 1. Introduction

### 1.1 What is it?

YOLO stands for You Only Look Once. It was introduced by Joseph Redmon and colleagues in 2016. A single convolutional network looks at the whole image once and directly outputs bounding boxes and class scores for every object. There is no separate region proposal step and no per region second stage. Since then YOLO has grown into a family of versions from many authors and Ultralytics maintains the most widely used open source line.

### 1.2 Why does it exist?

Faster R-CNN from the previous lesson ran at about 5 frames per second. Video from a normal camera arrives at 25 to 30 frames per second. Self driving research and robotics and live video analytics needed a detector that could keep up. The original YOLO ran at 45 frames per second on a GPU and a smaller Fast YOLO version ran at 155 frames per second.

### 1.3 Why should you learn it?

YOLO is one of the most used detectors in industry because it is fast and easy to train and export to phones and edge devices. Its ideas of grid based prediction and single stage training also appear in SSD and RetinaNet in the next lessons.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Glancing at an entire room once and immediately noting where every person and object is rather than examining one area at a time in sequence is much faster when speed matters. YOLO applies this same single-glance approach to detecting objects in an image.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a real-time video analysis system finds Faster R-CNN covered in the previous lesson too slow to process video frames as they arrive. YOLO directly solves this by predicting everything in one fast pass.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without single pass detectors live video analytics and robotics would need far more expensive hardware or would have to skip most frames. YOLO made real time detection possible on a single GPU and its small variants later brought it to phones and embedded boards.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| YOLO | You Only Look Once. A single pass object detection architecture |
| Grid cell | One cell of an S by S grid. The cell that contains an object centre is responsible for detecting that object |
| Single stage detector | A detector that predicts boxes and classes directly without a separate proposal step |
| Confidence score | The predicted chance that a box contains an object multiplied by how well it fits |
| Anchor free | A head that predicts box distances directly from each location instead of adjusting anchor boxes. Used by YOLOX and YOLOv8 and later Ultralytics models |
| mAP50-95 | COCO mean average precision averaged over IoU thresholds from 0.5 to 0.95. The main score reported for YOLO models |

### 3.2 Fundamental principles

The original YOLO divides the image into a 7 by 7 grid. Each cell predicts 2 boxes with a confidence score each plus one set of 20 class probabilities for PASCAL VOC. That is 2 times 5 plus 20 which gives 30 numbers per cell. The full output is a 7 by 7 by 30 tensor produced in one forward pass. The final score of a box is its confidence multiplied by the class probability.

![Dividing the image into a grid of cells each cell predicting boxes and classes directly all at once and this happening in one single pass through the network](../images/yolo/1785767910270-590085172.png)

*This single-pass grid-based prediction is exactly what makes YOLO so much faster than the two-stage detectors covered in previous lessons.*

### 3.3 Important components

- A grid where the cell containing an object's centre is responsible for that object.
- Box predictions given as centre offsets inside the cell plus width and height relative to the whole image.
- A confidence score per box and class probabilities per cell in the original version.
- Non maximum suppression from the R-CNN lesson to remove duplicate boxes on the same object.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Resize the image to a fixed input size such as 448 by 448 in YOLOv1 or 640 by 640 in modern versions.
> - Run the whole image through the network once.
> - Read box coordinates and confidence and class scores from every grid cell.
> - Convert cell relative coordinates into image pixel coordinates.
> - Drop boxes below a score threshold and apply non maximum suppression.

### 4.2 Internal processing

The first YOLO used a 24 layer convolutional network and trained everything with one sum of squared errors loss covering box position and size and confidence and class. Later versions changed a lot. YOLOv2 added anchor boxes and batch normalisation. YOLOv3 predicted at three scales so small objects are detected on a finer grid. YOLOv4 and the Ultralytics YOLOv5 added stronger training tricks such as mosaic augmentation. YOLOX and YOLOv8 moved to anchor free heads with separate branches for classification and box regression. YOLOv10 was trained to avoid duplicate boxes so it can skip NMS.

Grid based prediction has one known weakness. In YOLOv1 each cell could predict only one class and two boxes so a flock of small birds in one cell could not all be found. Multi scale heads and denser predictions in later versions largely fixed this.

### 4.3 Data flow

An image flows through the network exactly once. A backbone extracts features. A neck such as a feature pyramid mixes features from different scales. One or more detection heads output a tensor of predictions for every grid location. Decoding and NMS then turn that tensor into a short list of boxes. There is no second stage that runs once per proposal as in Faster R-CNN.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Faster R-CNN proposes regions then classifies them separately while YOLO predicts everything at once in a single unified pass two very different speed versus accuracy trade-offs.

![Faster R-CNN proposing regions then classifying them separately YOLO predicting everything at once in a single unified pass and these being two very different speed versus accuracy trade-offs](../images/yolo/1785767911735-646388937.png)

*This trade-off is the central consideration when choosing between YOLO and Faster R-CNN covered in the previous lesson for a specific task.*

### 5.2 Component interaction

- YOLO differs from Faster R-CNN by removing the proposal stage and the per region head.
- It uses convolutional backbones like every other detector in this module.
- NMS and IoU from the R-CNN lesson are still used to clean up its output.
- SSD in the next lesson is another single pass detector that predicts from several feature map scales with default boxes.

### 5.3 Scalability considerations

YOLO's network cost is fixed per image because every grid location is predicted in one pass regardless of how many objects are present. Only NMS grows a little with the number of boxes. Model sizes from nano to extra large let one codebase serve a phone and a server GPU.

### 5.4 Where it fits in production

YOLO is widely used for real time tasks such as traffic and CCTV analytics and retail shelf checks and drones and robots and factory inspection.

---

## 6. Examples

### 6.1 Beginner example

Decode a YOLOv1 style output tensor by hand. The code builds a 7 by 7 by 30 tensor with two predictions for a dog in one cell and one prediction for a person in another. It converts cell relative values into pixel boxes and multiplies confidence by class probability. NMS then removes the duplicate dog box.

```python
import torch

S, B, C = 7, 2, 20
img_size = 448
classes = {11: "dog", 14: "person"}

output = torch.zeros(S, S, B * 5 + C)

def put(row, col, box_idx, x, y, w, h, conf, cls):
    output[row, col, box_idx * 5: box_idx * 5 + 5] = torch.tensor([x, y, w, h, conf])
    output[row, col, B * 5 + cls] = 1.0

put(3, 2, 0, 0.5, 0.4, 0.30, 0.45, 0.90, 11)
put(3, 2, 1, 0.6, 0.5, 0.28, 0.40, 0.70, 11)
put(2, 5, 0, 0.3, 0.7, 0.15, 0.60, 0.80, 14)
print("Output tensor:", tuple(output.shape))  # (7, 7, 30)

def decode(output, threshold=0.25):
    detections = []
    for row in range(S):
        for col in range(S):
            class_probs = output[row, col, B * 5:]
            cls = int(class_probs.argmax())
            for b in range(B):
                x, y, w, h, conf = output[row, col, b * 5: b * 5 + 5].tolist()
                score = conf * class_probs[cls].item()
                if score < threshold:
                    continue
                cx, cy = (col + x) / S * img_size, (row + y) / S * img_size
                bw, bh = w * img_size, h * img_size
                detections.append([cx - bw / 2, cy - bh / 2, cx + bw / 2, cy + bh / 2, score, cls])
    return detections

def iou(a, b):
    w = max(0, min(a[2], b[2]) - max(a[0], b[0]))
    h = max(0, min(a[3], b[3]) - max(a[1], b[1]))
    inter = w * h
    return inter / ((a[2] - a[0]) * (a[3] - a[1]) + (b[2] - b[0]) * (b[3] - b[1]) - inter)

def nms(dets, iou_threshold=0.5):
    dets = sorted(dets, key=lambda d: d[4], reverse=True)
    keep = []
    for d in dets:
        if all(d[5] != k[5] or iou(d, k) < iou_threshold for k in keep):
            keep.append(d)
    return keep

raw = decode(output)
print("Boxes above threshold:", len(raw))  # 3
for x1, y1, x2, y2, score, cls in nms(raw):
    print(f"{classes[cls]}: score {score:.2f} box ({x1:.0f}, {y1:.0f}, {x2:.0f}, {y2:.0f})")
# dog: score 0.90 box (93, 117, 227, 318)
# person: score 0.80 box (306, 38, 373, 307)

```

Three boxes pass the score threshold but two of them are on the same dog. NMS keeps the dog box with score 0.90 and drops the 0.70 one because they overlap heavily. NMS is applied per class so the person box is never compared with the dog. The original paper predicts square roots of width and height so errors on small boxes count more. This demo stores plain values to keep the decoding easy to follow.

### 6.2 Intermediate example

Fine tune a pretrained Ultralytics model on your own classes such as helmets and no helmets on a construction site. You describe the dataset in a small YAML file that points to image folders and lists class names. Labels are text files with one line per object holding the class id and the box centre and size as fractions of the image.

```python
from ultralytics import YOLO

model = YOLO("yolo11n.pt")
model.train(data="helmets.yaml", epochs=50, imgsz=640, batch=16)

metrics = model.val()
print("mAP50-95:", metrics.box.map)
print("mAP50:", metrics.box.map50)

model.export(format="onnx")

```

train fine tunes from the pretrained COCO weights. val reports mAP50-95 and mAP50 on the validation split. export writes an ONNX file that can run without PyTorch. This needs the ultralytics package and your own dataset.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Traffic cameras and CCTV analytics systems commonly run YOLO models to count vehicles and people in real time. The small variants run on edge boards such as NVIDIA Jetson next to the camera.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that runs a pretrained YOLO11 nano model from Ultralytics on an image. It needs the ultralytics package and downloads the small weights file on the first run.

```python
from ultralytics import YOLO

model = YOLO("yolo11n.pt")
results = model("street.jpg", conf=0.25, iou=0.7, imgsz=640)

result = results[0]
print("Objects found:", len(result.boxes))
for box, cls, conf in zip(result.boxes.xyxy.tolist(), result.boxes.cls.tolist(), result.boxes.conf.tolist()):
    x1, y1, x2, y2 = box
    print(f"{model.names[int(cls)]}: {conf:.2f} at ({x1:.0f}, {y1:.0f}, {x2:.0f}, {y2:.0f})")

result.save(filename="street_detected.jpg")

```

### 7.2 Code explanation

- YOLO('yolo11n.pt') loads the nano model pretrained on the 80 COCO classes. Older tutorials use yolov8n.pt which still works the same way.
- conf=0.25 drops weak boxes and iou=0.7 sets the NMS overlap threshold.
- imgsz=640 is the input size. Larger values help small objects but run slower.
- result.boxes holds xyxy pixel coordinates plus cls class ids plus conf scores for every detected object.
- model.names maps class ids to names such as person and car.
- result.save draws the boxes on the image and writes it to disk.

### 7.3 Best coding practices

- Pick the smallest model size that meets your accuracy target.
- Fine tune a pretrained model on your own data rather than training from scratch.
- Tune conf and iou on validation data instead of keeping the defaults blindly.
- Export to ONNX or TensorRT or TensorFlow Lite for deployment.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ultralytics is the most popular library for training and deploying YOLO models. Its code and weights use the AGPL-3.0 licence and commercial closed source use needs an enterprise licence.
- Darknet is the original C framework YOLO was first implemented in.
- Other YOLO lines such as YOLOX and YOLOv7 and YOLOv9 and YOLOv10 come from different research groups with their own repositories.

### 8.2 Frameworks

Ultralytics covers training and validation and tracking and export in one package. Exported models run in ONNX Runtime and TensorRT and OpenVINO and Core ML and TensorFlow Lite so the same model can serve a GPU server or a phone.

### 8.3 Tools

Labelling tools such as CVAT and Label Studio and Roboflow can export labels in YOLO text format. Live preview tools draw detections on video streams for demos and debugging.

### 8.4 When to use each

Use a small YOLO model for real time video and edge devices. Use a larger YOLO or a two stage or transformer detector when you have time per image and need the best accuracy on hard cases such as tiny crowded objects. Always compare on your own data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Very fast and well suited for real time video.
- Simple single pass design that is easy to export to phones and edge hardware.
- Modern versions reach accuracy on COCO that matches or beats Faster R-CNN at a fraction of the cost.
- Mature tooling for training and tracking and segmentation and pose in one library.

### 9.2 Drawbacks

- Can still struggle with very small or densely packed objects especially at low input resolution.
- The original YOLO localised boxes less precisely than Faster R-CNN. Later versions narrowed this gap.
- Many versions from different authors with different licences can make choosing confusing.

### 9.3 Trade-offs

YOLO trades a little accuracy on the hardest cases for a large gain in speed. Within the family the trade is tuned by model size and input resolution.

### 9.4 Common mistakes

- Using a large model when a nano or small model already meets the accuracy target.
- Running at a small input size and then complaining about missed small objects.
- Ignoring the Ultralytics licence when shipping a commercial product.
- Treating version numbers as a ranking without testing on your own data.

---

## 10. Best Practices

### 10.1 Industry standards

YOLO is the common default for real time object detection. Teams usually fine tune a pretrained model and report mAP50-95 on their own validation set.

### 10.2 Optimization techniques

Choose the smallest model that meets accuracy needs. Export to TensorRT with half precision on NVIDIA GPUs for a large speed gain. Raise imgsz only if small objects are being missed.

### 10.3 Performance recommendations

Fine tune from pretrained weights since this usually beats training from scratch with limited data. Collect more images of the cases the model misses rather than training longer.

---

## 11. Real Company Usage

### 11.1 University of Washington

YOLO was created by Joseph Redmon and colleagues at the University of Washington with the Allen Institute for AI and Facebook AI Research. It was presented at CVPR 2016.

### 11.2 Ultralytics

Ultralytics released YOLOv5 and YOLOv8 and YOLO11 and maintains the most widely used open source YOLO library.

### 11.3 Megvii

Megvii researchers released YOLOX in 2021 which popularised an anchor free YOLO head.

### 11.4 Tsinghua University

Researchers at Tsinghua University released YOLOv10 in 2024 which removes the need for NMS at inference.

### 11.5 NVIDIA

NVIDIA documents running YOLO models with TensorRT on its Jetson edge devices for real time detection.

### 11.6 Roboflow

Roboflow provides dataset tools and hosted training that export data in YOLO format and are widely used to build custom YOLO detectors.

### 11.7 Production architecture

A typical production setup reads frames from a camera and runs an exported YOLO model on an edge device or GPU. It tracks objects across frames and sends counts or alerts to a backend.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run a pretrained YOLO model on a video and measure its speed against Faster R-CNN on the same frames.

### 12.2 Step-by-step implementation

1. Load a pretrained YOLO nano model with Ultralytics.
2. Run it on a short video or a folder of frames and record the time per frame.
3. Run torchvision Faster R-CNN on the same frames and record its time per frame.
4. Compare frames per second and check a few frames by eye for missed or wrong boxes.

### 12.3 Production-ready approach

A production ready approach fine tunes a YOLO model sized for the target hardware. It validates mAP on real camera footage and exports to the fastest runtime available. It checks the licence before release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is label files with the wrong format such as pixel values instead of fractions or class ids that do not match the YAML. Training then runs but the model learns nothing useful. Another is choosing too large a model for a real time application.

### 13.2 Debugging techniques

If YOLO misses small objects increase imgsz or use a larger variant. If it gives many duplicate boxes lower the iou threshold for NMS. If it confuses two classes collect more examples of both and check the labels.

### 13.3 Monitoring

Monitor frames per second and the number of detections per frame and the confidence distribution. A drop in average confidence often means lighting or camera position has changed.

### 13.4 Logging

Log boxes and classes and confidence scores with inference time and model version for each frame or a sample of frames.

### 13.5 Security

Validate image and video inputs before running detection. Camera feeds can show people so store only what you need and follow privacy rules.

### 13.6 Cost optimization

YOLO's speed lowers compute cost per image compared with two stage detectors. Smaller models and half precision and running only on frames where motion is detected cut cost further.

---

## 14. Summary

### 14.1 Key takeaways

- YOLO predicts all boxes and classes in a single pass through the network.
- YOLOv1 used a 7 by 7 grid with 2 boxes per cell and 30 numbers per cell for 20 classes.
- Later versions added anchors and multi scale heads and then anchor free heads.
- It is fast enough for real time video and edge devices.

### 14.2 Important points to remember

- Pick the smallest model and input size that meets your accuracy target.
- Modern YOLO models are both fast and accurate but small dense objects still need care.
- The next lesson covers SSD another single pass detector with a different structure.

### 14.3 Quick revision

YOLO predicts all bounding boxes and classes in a single fast pass through the network trading some accuracy for real-time speed. The next lesson covers SSD another single-pass detector that shares this speed-focused philosophy but with a different internal structure.

