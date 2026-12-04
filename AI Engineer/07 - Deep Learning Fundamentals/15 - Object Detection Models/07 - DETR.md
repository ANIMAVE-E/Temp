# DETR

*AI Engineer › Deep Learning Fundamentals › Object Detection Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/detr

The previous lesson covered RetinaNet fixing class imbalance with a smarter loss function. DETR closes out this module by rethinking object detection entirely replacing hand-designed components with a transformer covered in a later module.

![A whole image with a transformer directly predicting a set of objects needing no hand crafted anchors or post processing as in DETR](../images/detr/1785843566479-104237170.png)

*This is exactly what DETR does: it uses a transformer to predict objects directly removing the need for hand-crafted anchors entirely.*

---

## 1. Introduction

### 1.1 What is it?

DETR short for DEtection TRansformer treats object detection as a direct set prediction problem. It was introduced by Nicolas Carion and colleagues at Facebook AI in 2020. A CNN backbone extracts features and a transformer turns them into a fixed set of 100 predictions. Each prediction is either an object with a class and a box or a special no object label. There are no anchors or region proposals and no non-maximum suppression step.

### 1.2 Why does it exist?

DETR exists because every earlier detector in this module relies on hand-designed parts such as region proposals and anchor or default boxes and non-maximum suppression. These parts need careful tuning for each dataset. The DETR authors wanted a detector that learns everything end to end with a single loss.

### 1.3 Why should you learn it?

DETR represents an important shift in detection architecture design showing how transformers covered in a later module can replace many hand-engineered components across computer vision.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Replacing a complicated manually tuned set of rules for sorting mail with a single well-trained employee who learns to sort correctly on their own can eliminate a lot of fragile hand-designed logic. DETR replaces the hand-designed components of earlier detectors with a single learned transformer in this same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team maintaining a detector finds tuning anchor boxes default box scales and non-maximum suppression thresholds tedious and fragile across different datasets. DETR removes the need for most of this manual tuning entirely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without DETR's rethinking detection architectures would remain dependent on many hand-designed manually tuned components that add fragility and complexity.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| DETR | Detection Transformer that predicts a set of objects directly |
| Set prediction | Predicting an unordered collection of objects in one go so each real object is predicted exactly once |
| Object queries | 100 learned vectors fed to the decoder where each one becomes one prediction slot |
| No object class | An extra class that a slot predicts when it has no object to report |
| Hungarian matching | An algorithm that pairs each ground truth object with exactly one prediction slot at the lowest total cost |
| Attention | A layer that lets every position weigh information from every other position and is covered in detail in a later module |

### 3.2 Fundamental principles

Earlier detectors produce many overlapping guesses and then clean them up with NMS. DETR instead asks a transformer to output a small set where duplicates are punished during training. Inside the transformer attention lets every image patch and every object query look at all other positions at once. This global view lets queries agree among themselves on which slot reports which object.

![Earlier detectors needing anchors default boxes and non-maximum suppression these being hand-designed components tuned manually and DETR asking whether a transformer can learn all of this instead](../images/detr/1785768168852-673789589.png)

*This willingness to remove hand-designed components entirely is what makes DETR such a significant departure from every earlier architecture covered in this module.*

### 3.3 Important components

- A ResNet backbone that turns the image into a feature map at 1/32 of the input size which a 1x1 convolution reduces to 256 channels.
- Positional encodings added to the flattened feature map so the transformer knows where each feature came from.
- A transformer encoder of six layers that relates every image position to every other position.
- A transformer decoder of six layers that takes 100 learned object queries and outputs 100 embeddings.
- Small prediction heads that turn each embedding into class scores including no object and a normalised box (center x and center y and width and height).
- A Hungarian matching loss that pairs predictions with ground truth objects during training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the image through a CNN backbone from an earlier module to get a feature map.
> - Flatten the feature map into a sequence of positions and add positional encodings.
> - Run the transformer encoder over this sequence and then the decoder with 100 learned object queries.
> - Predict one class and one box from each query output.
> - During training match predictions to ground truth objects one to one with Hungarian matching and compute the loss only on those pairs. Unmatched queries are trained to say no object.

### 4.2 Internal processing

Internally the transformer's attention mechanism covered in a later module lets every object query consider the entire image at once directly learning where and what each object is without a separate proposal stage.

### 4.3 Data flow

An image flows through the backbone into the transformer that directly outputs a fixed set of object predictions skipping the multi-stage flow used by earlier detectors covered in this module.

### 4.4 The set prediction loss

The loss is what removes the need for NMS. For each training image DETR builds a cost for every pair of prediction slot and ground truth object. Then it finds the one to one assignment with the lowest total cost.

- The matching cost combines how much probability the slot gives to the true class and the L1 distance between boxes and the generalised IoU between boxes.
- After matching the loss is cross entropy on classes plus L1 and generalised IoU losses on matched boxes. The no object class gets a weight of 0.1 because it is far more common.
- Two slots that predict the same object cannot both be matched so one of them is pushed toward no object. This is how duplicates disappear without NMS.
- The same loss is also applied after every decoder layer as an auxiliary loss which helps the model train.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A transformer covered in a later module processes the whole image and directly outputs a fixed set of object predictions with no anchors or suppression step needed afterward.

![A transformer processing the whole image directly outputting a fixed set of object predictions and no anchors or suppression step being needed afterward](../images/detr/1785768170333-366501331.png)

*This elimination of anchors and suppression entirely is the most distinctive feature separating DETR from every other architecture covered in this module.*

### 5.2 Component interaction

- DETR replaces anchors and non-maximum suppression used throughout earlier lessons in this module with a learned transformer-based approach.
- It relies on the transformer architecture covered in detail in a later module as its core computational engine.
- This closes out the object detection models covered in this module before moving to sequence models next.

### 5.3 Scalability considerations

The original DETR was trained for 500 epochs on COCO while a common Faster R-CNN schedule is about 36 epochs. Attention over every pair of feature map positions also grows with the square of the number of positions so DETR uses only the coarse 1/32 feature map. That choice is one reason it misses small objects.

### 5.4 Where it fits in production

Plain DETR is mostly a research baseline today. Its successors are what reach production. Deformable DETR trains about ten times faster and handles small objects better. RT-DETR from Baidu runs in real time on a GPU and competes with YOLO models.

---

## 6. Examples

### 6.1 Beginner example

Hungarian matching on a tiny example. Four prediction slots and two real objects are matched one to one using scipy which is the same function the official DETR code uses.

```python
import torch
from scipy.optimize import linear_sum_assignment

pred_boxes = torch.tensor([
    [0.50, 0.50, 0.20, 0.20],
    [0.20, 0.30, 0.10, 0.20],
    [0.80, 0.70, 0.30, 0.30],
    [0.10, 0.90, 0.05, 0.05],
])
pred_prob_of_true_class = torch.tensor([
    [0.70, 0.10],
    [0.20, 0.60],
    [0.10, 0.30],
    [0.05, 0.05],
])
true_boxes = torch.tensor([
    [0.22, 0.31, 0.10, 0.18],
    [0.52, 0.49, 0.22, 0.20],
])

l1_cost = torch.cdist(pred_boxes, true_boxes, p=1)
class_cost = -pred_prob_of_true_class
cost = 5 * l1_cost + 1 * class_cost

query_idx, object_idx = linear_sum_assignment(cost.numpy())
for q, o in zip(query_idx, object_idx):
    print(f"query {q} -> object {o}  cost {cost[q, o].item():.2f}")
unmatched = sorted(set(range(len(pred_boxes))) - set(query_idx.tolist()))
print("queries trained to predict no object:", unmatched)
```

Output: query 0 is matched to object 1 with cost 0.15 and query 1 to object 0 with cost 0.05. Queries 2 and 3 are left unmatched and are trained to predict no object.

### 6.2 Intermediate example

Post-process DETR's fixed set of 100 outputs. Each slot gets a softmax over 91 COCO class ids plus no object. Slots whose best real class scores above 0.9 are kept and their boxes are converted from normalised center format to pixel corners.

```python
import torch

def cxcywh_to_xyxy(boxes):
    cx, cy, w, h = boxes.unbind(-1)
    return torch.stack([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2], dim=-1)

torch.manual_seed(0)
num_queries, num_classes = 100, 91
logits = torch.randn(num_queries, num_classes + 1)
logits[:, -1] += 6.0
logits[7, 17] += 12.0
logits[42, 1] += 12.0
boxes = torch.rand(num_queries, 4) * 0.2 + 0.4
boxes[7] = torch.tensor([0.30, 0.50, 0.40, 0.60])
boxes[42] = torch.tensor([0.75, 0.40, 0.30, 0.50])

probs = logits.softmax(-1)[:, :-1]
scores, labels = probs.max(-1)
keep = scores > 0.9

image_w, image_h = 640, 480
xyxy = cxcywh_to_xyxy(boxes[keep]) * torch.tensor([image_w, image_h, image_w, image_h])
print("query slots:", num_queries, "kept:", int(keep.sum()))
for q, label, score, box in zip(keep.nonzero().flatten().tolist(), labels[keep], scores[keep], xyxy):
    print(f"query {q} class {label.item()} score {score:.2f} box {[round(v) for v in box.tolist()]}")
```

Output: only 2 of the 100 slots are kept. Query 7 predicts class 17 which is cat in DETR's COCO labels with box [64 96 320 384]. Query 42 predicts class 1 which is person with box [384 72 576 312]. The other 98 slots chose no object.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DETR started a family of transformer detectors. Deformable DETR from SenseTime replaced full attention with attention over a few sampled points. DINO pushed COCO accuracy higher and RT-DETR from Baidu made the approach fast enough for real-time video.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that runs the pretrained facebook/detr-resnet-50 model from Hugging Face on a COCO photo of two cats on a couch. It needs internet access the first time to download the weights and the image.

```python
import requests
import torch
from PIL import Image
from transformers import DetrImageProcessor, DetrForObjectDetection

url = "http://images.cocodataset.org/val2017/000000039769.jpg"
image = Image.open(requests.get(url, stream=True).raw).convert("RGB")

processor = DetrImageProcessor.from_pretrained("facebook/detr-resnet-50")
model = DetrForObjectDetection.from_pretrained("facebook/detr-resnet-50")
model.eval()

inputs = processor(images=image, return_tensors="pt")
with torch.no_grad():
    outputs = model(**inputs)

print("logits:", tuple(outputs.logits.shape))
print("pred_boxes:", tuple(outputs.pred_boxes.shape))

target_sizes = [image.size[::-1]]
results = processor.post_process_object_detection(outputs, threshold=0.9, target_sizes=target_sizes)[0]
for score, label, box in zip(results["scores"], results["labels"], results["boxes"]):
    name = model.config.id2label[label.item()]
    print(f"{name:<8} {score.item():.3f} {[round(v, 1) for v in box.tolist()]}")
```

Output: logits has shape (1 100 92) for 100 slots and 91 class ids plus no object. pred_boxes has shape (1 100 4). After filtering at 0.9 you should see the two cats and the couch and the two TV remotes with boxes in pixel coordinates.

### 7.2 Code explanation

- DetrImageProcessor resizes and normalises the image and post_process_object_detection drops no object slots and low scores and converts boxes to pixels.
- target_sizes takes (height and width) which is why image.size is reversed since PIL gives (width and height).
- outputs.logits and outputs.pred_boxes always have 100 rows whatever the number of objects in the photo.

### 7.3 Best coding practices

- Use a pretrained DETR model and fine-tune it rather than training from scratch given its longer training requirements.
- Filter final predictions by confidence since DETR always outputs a fixed number of predictions some representing no real object.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with DETR and Conditional DETR and Deformable DETR and RT-DETR models and processors.
- The official facebookresearch/detr repository with training code and a Detectron2 wrapper.
- MMDetection from OpenMMLab with DETR and many of its successors.

### 8.2 Frameworks

Most major deep learning frameworks now provide DETR implementations reflecting its growing importance in modern detection research.

### 8.3 Tools

Attention visualization tools covered further in a later module can show which parts of the image a DETR object query is focusing on.

### 8.4 When to use each

Consider DETR when a simpler anchor-free detection pipeline is preferred and when the longer training time it requires is acceptable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Eliminates the need for hand-designed anchors and non-maximum suppression.
- Provides a simpler more unified detection pipeline built around a single transformer.

### 9.2 Drawbacks

- Slow to converge. The original model needed 500 epochs on COCO.
- Weak on small objects. In the paper DETR scored 20.5 AP on small objects vs 26.6 for a tuned Faster R-CNN with FPN though it was much better on large objects at 61.1 vs 53.4.

### 9.3 Trade-offs

Overall DETR with a ResNet-50 backbone matched a strong Faster R-CNN baseline at 42.0 AP on COCO with a far simpler pipeline. The price was long training and weaker small object detection. Successors such as Deformable DETR fixed most of both problems.

### 9.4 Common mistakes

- Expecting DETR to train as quickly as traditional anchor-based detectors without adjusting expectations.
- Not filtering DETR's fixed-size output by confidence since it always predicts a set number of objects regardless of how many are actually present.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice increasingly considers DETR-style transformer-based detectors alongside traditional architectures when designing new detection systems.

### 10.2 Optimization techniques

Use a pretrained DETR model and fine-tune it since training from scratch requires substantial compute and time.

### 10.3 Performance recommendations

Compare DETR against traditional detectors covered in earlier lessons on the specific task before committing since relative performance can vary by dataset.

---

## 11. Real Company Usage

### 11.1 Meta

DETR was published by Facebook AI now Meta AI at ECCV 2020 with open source code and pretrained models in the facebookresearch/detr repository.

### 11.2 SenseTime

Researchers at SenseTime introduced Deformable DETR which cut training time by about ten times and improved small object accuracy.

### 11.3 Baidu

Baidu released RT-DETR in its PaddleDetection toolkit as a real-time transformer detector and it is also available in Hugging Face Transformers.

### 11.4 Production architecture

A production setup today usually picks a DETR successor such as RT-DETR or Deformable DETR. It is fine-tuned from a COCO checkpoint and exported to ONNX or TensorRT. A score threshold is the only post-processing needed since there is no NMS.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a pretrained DETR model on a custom object detection dataset and compare its behavior against a traditional anchor-based detector.

### 12.2 Step-by-step implementation

1. Load a pretrained DETR model.
2. Fine-tune it on a custom object detection dataset.
3. Fine-tune a traditional detector like Faster R-CNN covered in an earlier lesson on the same dataset.
4. Compare training time final accuracy and prediction format between the two.

### 12.3 Production-ready approach

A production-ready approach considers DETR for its simpler pipeline while budgeting for its longer training time comparing against traditional detectors before finalizing a choice.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not filtering DETR's fixed-size predictions by confidence treating every output slot as a real detected object even when many represent no actual object.

### 13.2 Debugging techniques

If DETR training seems slow to converge first check that you start from a pretrained checkpoint. The original recipe uses AdamW with a learning rate of 1e-4 for the transformer and 1e-5 for the backbone and gradient clipping. Much larger learning rates often make training unstable.

### 13.3 Monitoring

Monitor training loss convergence carefully with DETR since its training dynamics differ from traditional anchor-based detectors.

### 13.4 Logging

Log confidence scores for every predicted object slot to properly filter DETR's fixed-size output.

### 13.5 Security

Validate input images carefully before running detection to guard against malformed inputs.

### 13.6 Cost optimization

Fine-tuning a pretrained DETR checkpoint rather than training from scratch significantly reduces the compute cost of adopting this architecture.

---

## 14. Summary

### 14.1 Key takeaways

- DETR reformulates object detection as direct set prediction using a transformer.
- It eliminates the need for anchors default boxes and non-maximum suppression.
- It can require more training time but offers a simpler more unified pipeline.

### 14.2 Important points to remember

- DETR always predicts a fixed number of objects requiring confidence filtering.
- It represents a significant architectural shift compared to every earlier detector covered in this module.
- This closes out the object detection models covered in this module.

### 14.3 Quick revision

DETR reformulates object detection as direct set prediction using a transformer eliminating anchors and non-maximum suppression entirely. This closes out the object detection models covered in this module from R-CNN's original breakthrough through DETR's complete architectural rethink. The next module covers sequence models shifting focus to data that unfolds over time or order.

