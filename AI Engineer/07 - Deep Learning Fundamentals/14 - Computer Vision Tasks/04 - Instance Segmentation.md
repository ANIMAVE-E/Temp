# Instance Segmentation

*AI Engineer › Deep Learning Fundamentals › Computer Vision Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/instance-segmentation

The previous lesson covered semantic segmentation which labels every pixel by class but does not separate individual objects. Instance segmentation goes one step further. It also separates individual objects of the same class from each other.

![Every pixel labeled by class with separate object instances also distinguished](../images/instance-segmentation/1785843509529-681749157.png)

*This is exactly what instance segmentation does: it labels every pixel by class and also separates individual object instances.*

---

## 1. Introduction

### 1.1 What is it?

Instance segmentation finds every individual object in an image and outlines it at the pixel level. It separates objects even when they belong to the same class. The output is a list of objects. Each object gets a class label plus a confidence score plus its own binary mask that marks exactly which pixels belong to it.

Compare the three tasks on one photo of two people standing side by side. Object detection returns two rectangles. Semantic segmentation returns one person region that covers both of them. Instance segmentation returns two separate person masks that follow each body outline.

### 1.2 Why does it exist?

Semantic segmentation from the previous lesson cannot tell apart two objects of the same class when they touch. It paints them with the same label. Many real tasks need each object on its own. Counting people in a crowd or picking one parcel out of a pile are two common examples. Instance segmentation exists to fill this gap.

### 1.3 Why should you learn it?

Instance segmentation combines the strengths of object detection and semantic segmentation. It is the right tool whenever you need both an exact shape and a separate identity for each object. Robots that grasp items and apps that measure each cell under a microscope depend on it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Coloring every apple in a fruit bowl the same shade of red tells you where the apples are but not how many separate apples there are or exactly where one ends and another begins. Instance segmentation solves this by outlining each individual apple separately.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building an inventory counting system needs to know exactly how many individual items are on a shelf with each one's precise outline not just which pixels belong to the general item category. Instance segmentation directly solves this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without instance segmentation you would have to choose between two incomplete answers. Object detection gives one box per item but a box also covers background and parts of neighbouring items. Semantic segmentation gives exact pixels but merges touching items into one blob. A task like measuring the area of each tablet on a conveyor belt needs both at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Instance segmentation | Outlining every individual object at the pixel level even within the same class |
| Instance mask | A binary mask for one object where 1 means the pixel belongs to that object |
| Overlapping instances | Objects of the same class that touch or cover each other |
| Things and stuff | Countable objects like people and cars are things. Shapeless regions like sky and road are stuff |
| Panoptic segmentation | A combined output that gives instance masks for things and semantic labels for stuff |
| Mask IoU | Overlap between a predicted mask and the true mask divided by their union |
| Mask AP | The standard COCO accuracy score for instance segmentation computed from mask IoU |

### 3.2 Fundamental principles

Semantic segmentation labels all people pixels the same way so it cannot tell two overlapping people apart. Some tasks need to count and separate individuals that is exactly what instance segmentation provides.

![Semantic segmentation labeling all people pixels the same way it being unable to tell two overlapping people apart and some tasks needing to count and separate individuals](../images/instance-segmentation/1785767290687-878933968.png)

*This exact limitation of semantic segmentation is what instance segmentation was specifically designed to overcome.*

Instance segmentation is normally applied only to things. Stuff classes such as sky or grass have no natural count so they stay with semantic segmentation. When a product needs both views in one output the task is called panoptic segmentation.

### 3.3 Important components

- A detection stage that proposes one candidate box or one query for each object.
- A mask stage that predicts a binary mask inside each candidate using the pixel labelling idea from semantic segmentation.
- A class label and confidence score for each instance so low quality predictions can be filtered out.
- A final merge step that resolves pixels claimed by two masks and returns one clean list of instances.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Detect individual objects in the image similar to object detection covered in an earlier lesson.
> - For each detected object generate a precise pixel-level mask specific to that individual instance.
> - Assign each mask a class label along with its individual instance identity.
> - Combine all instance masks together to produce the final output with each object separately outlined.

### 4.2 Internal processing

The most widely used design is Mask R-CNN published by Facebook AI Research in 2017. It adds a small mask branch to the Faster R-CNN detector that the next module covers in detail. For every candidate box it crops the matching part of the feature map into a fixed 14 by 14 grid using an operation called RoIAlign. A small convolutional head turns that crop into a 28 by 28 mask for every class. Only the mask of the predicted class is kept. That mask is resized back to the size of the box and thresholded at 0.5 to get the final pixel mask.

RoIAlign matters because it samples the feature map at exact fractional positions instead of rounding box corners to whole cells. Rounding shifts a mask by a few pixels and that error is very visible at object borders.

Newer models follow two other styles. Single stage models such as YOLACT and the segmentation versions of YOLO predict masks for the whole image in one pass which makes them fast enough for live video. Query based transformer models such as Mask2Former learn a fixed set of object queries and produce one mask per query. Mask2Former can handle semantic and instance and panoptic segmentation with the same architecture.

### 4.3 Data flow

An image tensor of shape 3 by H by W enters the backbone and comes out as feature maps at several scales. The detection stage turns these into scored boxes. Each box then goes through RoIAlign and the mask head. In torchvision the final output for one image is a dictionary with boxes of shape N by 4 plus labels and scores of length N plus masks of shape N by 1 by H by W. N is the number of instances and the mask values are probabilities between 0 and 1.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Object detection finds and boxes each individual object while semantic segmentation labels every pixel with precise shape. Instance segmentation combines both ideas together.

![Object detection finding and boxing each individual object semantic segmentation labeling every pixel with precise shape and instance segmentation combining both ideas together](../images/instance-segmentation/1785767292182-472930425.png)

*This combination of two earlier techniques is exactly why instance segmentation can both count and precisely outline individual objects.*

### 5.2 Component interaction

- Instance segmentation directly combines object detection and semantic segmentation which were covered in earlier lessons.
- It uses the same convolutional backbones such as ResNet that every model in this module builds on.
- Image captioning in the next lesson shifts focus to describing a whole image in words rather than in pixels.

### 5.3 Scalability considerations

Instance segmentation costs more than object detection or semantic segmentation alone because it performs both tasks. In two stage models the mask head runs once for every detected box. torchvision keeps up to 100 detections per image by default so crowded scenes take noticeably longer. Single stage models keep the cost nearly constant per image and are the usual choice for real time video.

### 5.4 Where it fits in production

Instance segmentation powers systems that need both a count and an exact shape. Examples include warehouse robots that pick one item from a bin and microscopy tools that measure each cell and photo editors that let you select one person with a single tap.

---

## 6. Examples

### 6.1 Beginner example

Start without any neural network. Take a semantic mask with value 1 for object pixels and split it into separate objects using connected component labelling from SciPy. Each group of touching pixels becomes one instance. This shows what an instance mask is and also shows exactly where the simple approach breaks.

```python
import numpy as np
from scipy import ndimage

semantic = np.array([
    [0, 1, 1, 0, 0, 0, 0],
    [0, 1, 1, 0, 0, 1, 1],
    [0, 0, 0, 0, 0, 1, 1],
    [1, 1, 0, 0, 0, 1, 1],
    [1, 1, 0, 0, 0, 0, 0],
])

instances, count = ndimage.label(semantic)
print("Objects counted:", count)
print(instances)

for obj_id in range(1, count + 1):
    mask = instances == obj_id
    print(f"Instance {obj_id}: area {mask.sum()} pixels")

touching = np.array([
    [1, 1, 0, 0],
    [1, 1, 1, 1],
    [0, 0, 1, 1],
])
_, touching_count = ndimage.label(touching)
print("Two touching objects counted as:", touching_count)

def mask_iou(a, b):
    inter = np.logical_and(a, b).sum()
    union = np.logical_or(a, b).sum()
    return inter / union

true_mask = instances == 2
pred_mask = np.zeros_like(true_mask)
pred_mask[1:4, 4:6] = True
print("Mask IoU:", round(mask_iou(true_mask, pred_mask), 3))

```

The first mask has three separate blobs so labelling counts three instances correctly. The second mask has two objects that touch and labelling merges them into one. Real scenes are full of touching objects which is why learned models such as Mask R-CNN are needed. The last line computes mask IoU which is the overlap score used to evaluate instance masks.

### 6.2 Intermediate example

Fine tune a pretrained Mask R-CNN on your own classes. The usual torchvision recipe keeps the pretrained backbone and replaces only the box classifier and the mask predictor so their output size matches your number of classes. The count includes one extra class for background.

```python
from torchvision.models.detection import maskrcnn_resnet50_fpn, MaskRCNN_ResNet50_FPN_Weights
from torchvision.models.detection.faster_rcnn import FastRCNNPredictor
from torchvision.models.detection.mask_rcnn import MaskRCNNPredictor

num_classes = 3

model = maskrcnn_resnet50_fpn(weights=MaskRCNN_ResNet50_FPN_Weights.DEFAULT)

box_in = model.roi_heads.box_predictor.cls_score.in_features
model.roi_heads.box_predictor = FastRCNNPredictor(box_in, num_classes)

mask_in = model.roi_heads.mask_predictor.conv5_mask.in_channels
model.roi_heads.mask_predictor = MaskRCNNPredictor(mask_in, 256, num_classes)

print("Box head classes:", model.roi_heads.box_predictor.cls_score.out_features)

```

Here num_classes is 3 for background plus two product types. The script prints Box head classes: 3. You then train with a dataset that returns images and target dictionaries holding boxes and labels and masks for every object.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Retail shelf monitoring is a common use. Products of the same brand stand pressed together and boxes overlap heavily. Per item masks give an accurate facing count and also show gaps on the shelf.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that runs a pretrained Mask R-CNN from torchvision on your own photo. It needs torchvision installed. The first run downloads the COCO weights which are about 170 MB.

```python
import torch
from torchvision.io import read_image, ImageReadMode
from torchvision.models.detection import maskrcnn_resnet50_fpn, MaskRCNN_ResNet50_FPN_Weights

weights = MaskRCNN_ResNet50_FPN_Weights.DEFAULT
model = maskrcnn_resnet50_fpn(weights=weights, box_score_thresh=0.5)
model.eval()
preprocess = weights.transforms()
categories = weights.meta["categories"]

image = read_image("shelf.jpg", mode=ImageReadMode.RGB)
batch = [preprocess(image)]

with torch.no_grad():
    result = model(batch)[0]

binary_masks = result["masks"][:, 0] > 0.5
print("Instances found:", len(result["labels"]))

for label, score, mask in zip(result["labels"], result["scores"], binary_masks):
    name = categories[int(label)]
    print(f"{name}: score {score:.2f} area {int(mask.sum())} pixels")

```

### 7.2 Code explanation

- MaskRCNN_ResNet50_FPN_Weights.DEFAULT loads weights trained on the COCO dataset with 91 category slots including background and a few unused ids.
- box_score_thresh=0.5 drops weak detections inside the model so only confident instances come back.
- weights.transforms() converts the uint8 image to floats between 0 and 1 exactly as the model expects.
- The model takes a list of image tensors so images of different sizes can go in one batch.
- result['masks'] holds soft masks with values between 0 and 1. Comparing with 0.5 turns each one into a binary mask.
- mask.sum() counts the pixels of each object which gives its area.

### 7.3 Best coding practices

- Filter instances by confidence score before using their masks.
- Threshold soft masks explicitly and keep the threshold in config so you can tune it per class.
- Read images in RGB mode because PNG files may carry an extra alpha channel.
- Visualise each instance mask with a distinct colour to check that touching objects really are separated.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchvision provides Mask R-CNN with pretrained COCO weights and a simple fine tuning API.
- Detectron2 from Meta AI Research includes Mask R-CNN and many research variants.
- Ultralytics provides YOLO segmentation models that run in real time.
- Segment Anything (SAM) from Meta produces a mask for any object you point to with a click or a box. It does not assign class names on its own.
- pycocotools computes the official mask AP score and reads COCO mask annotations.

### 8.2 Frameworks

PyTorch is the main framework for current instance segmentation research and most libraries above are built on it. For deployment models are often exported to ONNX or TensorRT so they run faster on a GPU or an edge device.

### 8.3 Tools

Labelling tools such as CVAT and Label Studio let annotators draw polygons around each object and export them in COCO format. COCO stores each mask either as a polygon or as run length encoding which is a compact way to store binary masks.

### 8.4 When to use each

Use object detection when a box is enough. Use semantic segmentation when you need exact regions but not a count. Use instance segmentation when you need both a count and an exact shape for touching objects of the same class. Use SAM when you need a mask for any object without training and a human or another model can point to it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Precisely outlines and counts individual objects even within the same class.
- Combines the strengths of both object detection and semantic segmentation.

### 9.2 Drawbacks

- More computationally expensive than either object detection or semantic segmentation alone.
- Can struggle with heavily overlapping or occluded objects.

### 9.3 Trade-offs

Instance segmentation trades additional computational cost for the ability to both precisely outline and individually count objects valuable whenever both matter.

### 9.4 Common mistakes

- Using instance segmentation when a box or a semantic mask would already answer the question.
- Not accounting for the extra compute cost compared to the tasks it combines.
- Forgetting to threshold the soft masks before counting pixels.
- Reporting box AP when the product depends on mask quality. Report mask AP as well.

---

## 10. Best Practices

### 10.1 Industry standards

The usual practice is to fine tune a model pretrained on COCO rather than train from scratch. Mask labels are expensive to draw and pretrained weights cut the number of labelled images you need by a large margin.

### 10.2 Optimization techniques

Tune the score threshold and the mask threshold on a validation set. Raise the input resolution when objects are small because the 28 by 28 mask of Mask R-CNN loses detail on tiny objects. Use a single stage model when speed matters more than border accuracy.

### 10.3 Performance recommendations

Measure latency on the real target hardware with realistic crowded images. Instance segmentation is among the most compute heavy tasks in this module and its cost grows with the number of objects in two stage models.

---

## 11. Real Company Usage

### 11.1 Meta

Facebook AI Research published Mask R-CNN in 2017 and later released the Detectron2 library. In 2023 Meta released Segment Anything which made promptable masks widely available.

### 11.2 Microsoft

The Microsoft COCO dataset released in 2014 includes per object masks for 80 categories. Its mask AP score is still the standard benchmark for instance segmentation.

### 11.3 Ultralytics

Ultralytics publishes open source YOLO models with segmentation versions that many companies use for real time instance masks on video.

### 11.4 Cellpose in biology

Cellpose is an open source tool from HHMI Janelia that segments every individual cell in microscope images. Labs use it to count and measure cells that touch each other.

### 11.5 Cityscapes for driving

The Cityscapes dataset of street scenes includes instance labels for cars and people and riders. Driving research uses it to test whether a model can separate every pedestrian in a crowd.

### 11.6 Retail and warehouses

Shelf monitoring and robotic picking systems in retail and logistics commonly use instance masks to count items and choose a grasp point on one item.

### 11.7 Production architecture

A typical production pipeline reads frames from a camera and runs a fine tuned model on a GPU. It filters instances by score and then passes the masks to business logic such as counting or measuring or grasp planning.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use a pretrained instance segmentation model to count and outline overlapping objects of the same type in a set of photos.

### 12.2 Step-by-step implementation

1. Load a pretrained instance segmentation model.
2. Run it on photos containing multiple overlapping objects of the same class.
3. Filter results by a confidence threshold.
4. Visualize each individual instance mask with a distinct color to confirm proper separation.

### 12.3 Production-ready approach

A production ready approach fine tunes a pretrained model on a few hundred labelled images of the real scene. It measures mask AP on a held out set and tunes thresholds per class. It then exports the model to ONNX or TensorRT to meet the latency target.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is not filtering low confidence predictions which leaves noisy masks in the output. Another is counting pixels of soft masks without thresholding them first. A third is feeding images with four channels or with the wrong value range.

### 13.2 Debugging techniques

If touching objects come out as one instance check whether the detector produced one box or two. If it produced one box the problem is detection so add more training examples of crowded scenes. If it produced two boxes but the masks overlap resolve shared pixels by giving each pixel to the instance with the higher score.

### 13.3 Monitoring

Track the average number of instances per image and the average mask area per class. A sudden change in either one often means the camera angle or lighting has changed.

### 13.4 Logging

Log the instance count and the score of every instance for each prediction. Save a sample of images with their masks drawn on top so failures can be reviewed later.

### 13.5 Security

Limit the image size and file type accepted by the service. A very large image can use up GPU memory and slow down every other request.

### 13.6 Cost optimization

Instance segmentation is costly so check whether boxes or a semantic mask would already answer the question. When it is needed run it at a lower frame rate or only on frames where a cheap detector has found something.

---

## 14. Summary

### 14.1 Key takeaways

- Instance segmentation outlines and separates individual objects even within the same class.
- It combines object detection and semantic segmentation which were covered in earlier lessons.
- Mask R-CNN predicts a 28 by 28 mask inside every detected box using RoIAlign.
- Quality is measured with mask IoU and mask AP.

### 14.2 Important points to remember

- Use instance segmentation when both a count and an exact shape matter for touching objects.
- Simple connected component labelling fails as soon as objects touch.
- It can still struggle with heavily occluded objects.
- The next lesson covers image captioning which describes an entire image in words instead.

### 14.3 Quick revision

Instance segmentation combines object detection and semantic segmentation precisely outlining and separating individual objects even within the same class. The next lesson covers image captioning that shifts focus entirely to describing an entire image in words rather than pixels.

