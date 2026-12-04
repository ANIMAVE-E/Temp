# Fast R-CNN

*AI Engineer › Deep Learning Fundamentals › Object Detection Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/fast-r-cnn

The previous lesson covered R-CNN which proved that region based detection with CNNs works but ran the CNN thousands of times per image. Fast R-CNN fixes this by running the CNN once per image and sharing the result across all regions.

![A whole image processed once by a CNN with regions pooled from shared features instead of recomputed as in Fast R-CNN](../images/fast-r-cnn/1785843558626-971167752.png)

*This is exactly what Fast R-CNN improved: sharing computation across regions instead of processing each one from scratch.*

---

## 1. Introduction

### 1.1 What is it?

Fast R-CNN was published by Ross Girshick at Microsoft Research in 2015. It runs the convolutional backbone once on the whole image to get a feature map. For every region proposal it cuts out the matching part of that feature map and resizes it to a fixed grid with RoI pooling. A small head then classifies the region and refines its box. The whole network is trained in one stage.

### 1.2 Why does it exist?

R-CNN wasted almost all of its time. Its 2000 proposals overlap heavily so the same pixels went through the CNN again and again. Its training was also split into three stages with a huge feature cache on disk. Fast R-CNN exists to remove both problems.

### 1.3 Why should you learn it?

Fast R-CNN introduced RoI pooling and the multi task loss that trains classification and box regression together. Both ideas live on inside Faster R-CNN and Mask R-CNN. The underlying principle of computing an expensive thing once and reusing it also shows up across many efficient system designs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Cooking a large batch of ingredients once and then portioning them out for many individual dishes is far more efficient than cooking each dish's ingredients completely separately from scratch. Fast R-CNN applies this same batch-then-reuse efficiency to computing image features.

### 2.2 Business problem

> 💡 **Business problem**
> 
> With VGG16 R-CNN took about 47 seconds per image at test time and 84 hours to train on PASCAL VOC 2007. That is far too slow to experiment with or deploy. Fast R-CNN trains VGG16 about 9 times faster and runs about 213 times faster at test time while also reaching a higher mAP.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without shared features every new idea in detection would need days of training to test. Fast R-CNN made iteration practical and it set up the design that Faster R-CNN completed one step later.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fast R-CNN | A detector that computes one feature map per image and reuses it for every region |
| RoI | Region of interest. One proposal box mapped onto the feature map |
| RoI pooling | Splitting each RoI into a fixed grid such as 7 by 7 and max pooling inside each cell |
| Spatial scale | The ratio between feature map size and image size. 1/16 for VGG16 which has a total stride of 16 |
| Multi task loss | Classification loss plus box regression loss trained together in one network |
| Smooth L1 loss | A box regression loss that acts like squared error for small errors and absolute error for large ones |

### 3.2 Fundamental principles

R-CNN repeats the full network for each of the thousands of regions. Fast R-CNN runs the network once on the whole image. Every region then reuses those already computed features. Only the small head runs per region.

![R-CNN repeating the full network for every one of the thousands of regions Fast R-CNN running the network once on the whole image and regions then reusing these already-computed features](../images/fast-r-cnn/1785767738943-323891651.png)

*This single shared computation step is exactly what eliminates R-CNN's main bottleneck covered in the previous lesson.*

### 3.3 Important components

- A shared convolutional backbone such as VGG16 that computes one feature map for the whole image.
- External region proposals from selective search just like R-CNN.
- An RoI pooling layer that turns each region of the feature map into a fixed 7 by 7 grid.
- Two fully connected layers followed by two sibling outputs. One is a softmax over K classes plus background. The other is four box offsets per class.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the entire image through the backbone once to get a feature map.
> - Get about 2000 region proposals from selective search.
> - Scale each proposal by the spatial scale to map it onto the feature map.
> - Use RoI pooling to cut out a fixed size 7 by 7 feature grid for each region.
> - Run the fully connected head to get class scores and per class box offsets.
> - Apply the offsets and run NMS per class to get the final detections.

### 4.2 Internal processing

RoI pooling divides each region into a fixed grid of cells such as 7 by 7. Each cell takes the maximum value of the feature map positions it covers. A large region gets big cells and a small region gets small cells but both produce the same output size. That fixed size is what lets the fully connected head accept regions of any shape. The box coordinates are rounded to whole feature map cells which causes small misalignments. Mask R-CNN later fixed this with RoIAlign.

Training happens in one stage with a multi task loss. The classification part is cross entropy over the K object classes plus background. The box part is smooth L1 loss on the four offsets of the true class and it is applied only to foreground regions. Each mini batch takes 2 images and 64 RoIs from each. About 25 percent are foreground with IoU of at least 0.5 with a true box. The rest are background with IoU between 0.1 and 0.5. Because RoIs from the same image share one feature map this sampling makes training much faster. The SVMs and the disk feature cache of R-CNN are gone.

### 4.3 Data flow

An image goes through the backbone once and becomes a feature map. Each proposal is projected onto the feature map and RoI pooled to 512 by 7 by 7 for VGG16. The fully connected head turns each pooled grid into class scores and box offsets. NMS then produces the final list of boxes.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A region of interest at any size or shape gets resized by ROI pooling to a fixed consistent size ready for the final classification layers.

![A region of interest at any size or shape ROI pooling resizing it to a fixed consistent size and this being ready for the final classification layers](../images/fast-r-cnn/1785767741194-752510250.png)

*This ROI pooling mechanism is the specific innovation that lets Fast R-CNN reuse shared features for regions of any original size.*

### 5.2 Component interaction

- Fast R-CNN fixes R-CNN's main bottleneck by sharing one feature map across all regions.
- RoI pooling adapts the max pooling idea from the CNN module to regions of any size.
- It still depends on selective search which takes about 2 seconds per image on a CPU and now dominates the runtime.
- Faster R-CNN in the next lesson replaces selective search with a learned region proposal network.

### 5.3 Scalability considerations

The expensive convolution work now happens once per image no matter how many regions there are. The per region head is cheap. The paper also used truncated SVD to shrink the large fully connected layers which cut detection time by about 30 percent more.

### 5.4 Where it fits in production

Fast R-CNN itself has been replaced by Faster R-CNN. Its RoI head design is still inside torchvision and Detectron2 as the second stage of Faster R-CNN.

---

## 6. Examples

### 6.1 Beginner example

Implement RoI pooling by hand on a tiny 8 by 8 feature map whose values are 0 to 63. A small box and a large box both come out as 2 by 2 grids. The large box is given in image pixels and is mapped to the feature map with a spatial scale of 1/16.

```python
import math
import torch

feature_map = torch.arange(64, dtype=torch.float32).reshape(1, 1, 8, 8)

def roi_pool(features, box, output_size=2, spatial_scale=1.0):
    x1, y1, x2, y2 = [round(v * spatial_scale) for v in box]
    region = features[0, :, y1:y2 + 1, x1:x2 + 1]
    h, w = region.shape[1:]
    out = torch.zeros(features.shape[1], output_size, output_size)
    for i in range(output_size):
        for j in range(output_size):
            ys, ye = math.floor(i * h / output_size), math.ceil((i + 1) * h / output_size)
            xs, xe = math.floor(j * w / output_size), math.ceil((j + 1) * w / output_size)
            out[:, i, j] = region[:, ys:ye, xs:xe].amax(dim=(1, 2))
    return out

small_box = [0, 0, 3, 3]
large_box = [32, 16, 112, 112]

print(roi_pool(feature_map, small_box)[0])
# tensor([[ 9., 11.],
#         [25., 27.]])
print(roi_pool(feature_map, large_box, spatial_scale=1 / 16)[0])
# tensor([[36., 39.],
#         [60., 63.]])

```

Each output value is the maximum of one cell. For the large box the scale of 1/16 maps pixel 112 to feature cell 7 and the rounding step snaps the box to whole cells. Different input sizes give the same output shape which is exactly what the fully connected head needs.

### 6.2 Intermediate example

In real projects use the built in operators from torchvision. roi_pool reproduces Fast R-CNN and roi_align is the more precise version used by modern detectors. Boxes are passed in image pixels with the batch index first and spatial_scale converts them to feature map positions.

```python
import torch
from torchvision.ops import roi_pool, roi_align

feature_map = torch.rand(1, 256, 50, 50)
boxes = torch.tensor([
    [0, 160.0, 160.0, 480.0, 480.0],
    [0, 80.0, 80.0, 720.0, 720.0],
])

pooled = roi_pool(feature_map, boxes, output_size=(7, 7), spatial_scale=1 / 16)
aligned = roi_align(feature_map, boxes, output_size=(7, 7), spatial_scale=1 / 16,
                    sampling_ratio=2, aligned=True)

print("RoI pool:", pooled.shape)  # torch.Size([2, 256, 7, 7])
print("RoI align:", aligned.shape)  # torch.Size([2, 256, 7, 7])

```

Both regions come out as 256 by 7 by 7 even though one box is twice the size of the other. This needs torchvision installed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fast R-CNN reached 66.9 percent mAP on PASCAL VOC 2007 with VGG16 compared with 66.0 percent for R-CNN while testing in about 0.3 seconds per image excluding proposals. Its single stage training and RoI head became the template for later two stage detectors.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete Fast R-CNN head in plain PyTorch. It takes a batch of 128 pooled RoIs and outputs class scores and per class box offsets. It then computes the multi task loss and runs backpropagation through the head.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)

num_classes = 3
channels, pool = 256, 7

class FastRCNNHead(nn.Module):
    def __init__(self):
        super().__init__()
        self.fc = nn.Sequential(
            nn.Flatten(),
            nn.Linear(channels * pool * pool, 1024), nn.ReLU(),
            nn.Linear(1024, 1024), nn.ReLU(),
        )
        self.cls_score = nn.Linear(1024, num_classes + 1)
        self.bbox_pred = nn.Linear(1024, num_classes * 4)

    def forward(self, pooled):
        x = self.fc(pooled)
        return self.cls_score(x), self.bbox_pred(x).view(-1, num_classes, 4)

def fast_rcnn_loss(class_logits, box_deltas, labels, target_deltas):
    cls_loss = F.cross_entropy(class_logits, labels)
    fg = labels > 0
    if fg.any():
        chosen = box_deltas[fg, labels[fg] - 1]
        box_loss = F.smooth_l1_loss(chosen, target_deltas[fg], beta=1.0, reduction="sum") / labels.numel()
    else:
        box_loss = box_deltas.sum() * 0
    return cls_loss, box_loss

pooled = torch.rand(128, channels, pool, pool)
labels = torch.zeros(128, dtype=torch.long)
labels[:32] = torch.randint(1, num_classes + 1, (32,))
target_deltas = torch.randn(128, 4) * 0.1

head = FastRCNNHead()
class_logits, box_deltas = head(pooled)
cls_loss, box_loss = fast_rcnn_loss(class_logits, box_deltas, labels, target_deltas)

print("Class logits:", tuple(class_logits.shape))  # (128, 4)
print("Box deltas:", tuple(box_deltas.shape))  # (128, 3, 4)
print("Foreground RoIs:", int((labels > 0).sum()))  # 32
print("Losses are finite:", bool(torch.isfinite(cls_loss + box_loss)))  # True
(cls_loss + box_loss).backward()
print("Gradient reached first layer:", head.fc[1].weight.grad is not None)  # True

```

### 7.2 Code explanation

- The pooled input has shape 128 by 256 by 7 by 7 which matches 2 images with 64 RoIs each.
- cls_score has num_classes plus one outputs because index 0 is background.
- bbox_pred outputs four offsets for every class and the loss uses only the offsets of the true class.
- Box loss is applied only to foreground RoIs because background boxes have no target box.
- The losses are added and one backward pass trains both outputs together. This is the single stage training that replaced R-CNN's SVM stage.

### 7.3 Best coding practices

- Use torchvision.ops.roi_align or roi_pool rather than writing your own for real models.
- Set spatial_scale to match the backbone stride or the regions will land in the wrong place.
- Keep the foreground to background ratio in each mini batch so background does not swamp the loss.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchvision.ops provides roi_pool and roi_align and nms as building blocks.
- Detectron2 and MMDetection implement two stage detectors whose second stage is the Fast R-CNN head.
- The original Fast R-CNN code was released in Python on top of Caffe.

### 8.2 Frameworks

PyTorch is the usual framework today. torchvision's Faster R-CNN contains a RoIHeads module that is a direct descendant of the Fast R-CNN head with the same two sibling outputs.

### 8.3 Tools

A profiler shows where time goes. With Fast R-CNN most of the time per image is spent in selective search on the CPU rather than in the network on the GPU.

### 8.4 When to use each

Study Fast R-CNN for RoI pooling and the multi task loss. Use Faster R-CNN or a modern detector from upcoming lessons for real detection tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- About 9 times faster training and about 213 times faster testing than R-CNN with VGG16.
- Single stage training with a multi task loss and no disk feature cache.
- Slightly higher accuracy than R-CNN.
- Introduced RoI pooling which later became RoIAlign.

### 9.2 Drawbacks

- Still relies on selective search which is slow and not learned.
- RoI pooling rounds coordinates which hurts precise localisation.
- Replaced by Faster R-CNN in the next lesson which removes the proposal bottleneck.

### 9.3 Trade-offs

Fast R-CNN solves R-CNN's main speed problem but leaves the region proposal step unoptimized a limitation Faster R-CNN covered next directly addresses.

### 9.4 Common mistakes

- Forgetting that region proposal generation becomes the main bottleneck after Fast R-CNN's speed up.
- Passing boxes in image pixels to RoI pooling without the right spatial scale.
- Applying box regression loss to background RoIs.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice treats Fast R-CNN as the second stage of a two stage detector rather than as a model on its own.

### 10.2 Optimization techniques

The shared computation principle applies far beyond detection. Compute the expensive features once and run only light per item work. Truncated SVD on large dense layers is another trick from the paper that still applies to big fully connected layers.

### 10.3 Performance recommendations

Use Faster R-CNN or a more modern architecture from upcoming lessons for real detection work.

---

## 11. Real Company Usage

### 11.1 Microsoft Research

Fast R-CNN was developed by Ross Girshick at Microsoft Research and presented at ICCV 2015.

### 11.2 Faster R-CNN team

Shaoqing Ren and Kaiming He and Ross Girshick and Jian Sun at Microsoft Research kept the Fast R-CNN head and added a learned proposal network to create Faster R-CNN in 2015.

### 11.3 Meta

Facebook AI Research built Mask R-CNN on the same RoI head design and replaced RoI pooling with RoIAlign.

### 11.4 PyTorch torchvision

torchvision ships roi_pool and roi_align as standard operators and uses the Fast R-CNN style head inside its Faster R-CNN models.

### 11.5 Google

The TensorFlow Object Detection API includes Faster R-CNN models whose second stage is a Fast R-CNN style box classifier.

### 11.6 Detectron2

Meta's Detectron2 library implements the Fast R-CNN head as the standard box head used by its two stage detectors.

### 11.7 Production architecture

Fast R-CNN is rarely deployed alone today. Its head runs as the second stage inside Faster R-CNN and Mask R-CNN deployments.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement RoI pooling and a Fast R-CNN head and check that regions of different sizes produce the same pooled shape and that the multi task loss trains.

### 12.2 Step-by-step implementation

1. Run a pretrained CNN backbone on an image to get a shared feature map.
2. Define several boxes of different sizes in image pixels and RoI pool them with the right spatial scale.
3. Confirm all pooled outputs have the same shape.
4. Feed them to a Fast R-CNN head and train it on a few labelled boxes to see the loss fall.

### 12.3 Production-ready approach

For a real product use Faster R-CNN from torchvision or Detectron2 which already contains a tested Fast R-CNN head.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is wrong RoI coordinates. Boxes may be in x y width height instead of x1 y1 x2 y2 or the batch index column may be missing. Either mistake pools features from the wrong place.

### 13.2 Debugging techniques

If pooled features look wrong draw the boxes scaled by the spatial scale on top of the feature map. Check that the scale matches the backbone stride.

### 13.3 Monitoring

Fast R-CNN is not deployed alone so there is little to monitor directly. When it runs inside a larger detector track the number of proposals per image and the time spent on proposals versus the network.

### 13.4 Logging

Log RoI coordinates and pooled shapes and the foreground ratio of each mini batch while debugging training.

### 13.5 Security

Fast R-CNN has no special security concerns. Limit input image size in any service built on it.

### 13.6 Cost optimization

Shared features cut compute cost sharply compared with R-CNN. Selective search is now the largest remaining cost and Faster R-CNN removes it next.

---

## 14. Summary

### 14.1 Key takeaways

- Fast R-CNN runs the backbone once per image and shares features across all regions.
- RoI pooling turns each region into a fixed 7 by 7 grid.
- A multi task loss trains classification and box regression together in one stage.
- It is far faster than R-CNN but still depends on selective search.

### 14.2 Important points to remember

- Set spatial scale to match the backbone stride.
- Region proposal generation becomes the bottleneck after this improvement.
- The next lesson covers Faster R-CNN which makes region proposal learnable.

### 14.3 Quick revision

Fast R-CNN shares convolutional computation across all regions using ROI pooling dramatically speeding up detection compared to R-CNN. The next lesson covers Faster R-CNN that makes the remaining region proposal step itself learnable for further speed improvements.

