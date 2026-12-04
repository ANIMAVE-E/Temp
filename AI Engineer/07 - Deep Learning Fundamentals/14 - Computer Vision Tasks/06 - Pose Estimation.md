# Pose Estimation

*AI Engineer › Deep Learning Fundamentals › Computer Vision Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/pose-estimation

The previous lesson covered image captioning which describes an image in natural language. Pose estimation returns to a purely visual task. It locates specific points on a person's body instead of writing a description.

![An image of a person with key body points detected locating joints like elbows and knees](../images/pose-estimation/1785843512578-632202952.png)

*This is exactly what pose estimation does: it locates key body joints to understand a person's posture.*

---

## 1. Introduction

### 1.1 What is it?

Pose estimation finds the pixel coordinates of specific body points called keypoints. Typical keypoints are the shoulders and elbows and wrists and hips and knees and ankles. The popular COCO format uses 17 keypoints per person. Google's BlazePose model in MediaPipe uses 33 landmarks including points on the hands and feet. Joining the keypoints with lines gives a stick figure called a skeleton.

### 1.2 Why does it exist?

Classification and detection and segmentation tell you that a person is present and where. They do not tell you whether the arm is bent or the knee is straight. Many tasks depend on exactly that. A fitness app must check squat depth. A sports analyst must measure a bowler's arm angle. Pose estimation turns a photo of a body into numbers that code can reason about.

### 1.3 Why should you learn it?

Pose estimation powers fitness tracking and sports analysis and gesture control and animation. It also teaches an important idea that appears in many vision models. A network can predict locations by outputting heatmaps instead of class scores.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A coach analyzing an athlete's form tracks the exact position of their joints elbows knees and shoulders throughout a movement rather than just noting that a person is present. Pose estimation automates exactly this kind of joint-by-joint tracking.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a fitness app needs to check whether a user is performing an exercise with correct form that requires knowing exact joint positions not just that a person is in the frame. Pose estimation directly provides this joint-level detail.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without pose estimation you would need motion capture suits with markers or special depth cameras to measure body angles. Pose estimation gets similar information from an ordinary phone camera which is why fitness and physiotherapy apps can run on any phone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pose estimation | Locating specific key points on a person's body |
| Keypoint | A specific body location such as an elbow or knee given as x and y pixel coordinates |
| Skeleton | Lines that connect related keypoints such as shoulder to elbow to wrist |
| Heatmap | A small image per keypoint whose brightest pixel marks the most likely location |
| Top down | Detect each person first and then find keypoints inside each person box |
| Bottom up | Find all keypoints in the image first and then group them into people |
| OKS | Object Keypoint Similarity. The COCO score for how close predicted keypoints are to the true ones |

### 3.2 Fundamental principles

Pose estimation predicts the exact location of each body joint then connects related joints together producing a skeleton-like representation of the pose.

![Predicting the exact location of each body joint connecting related joints together and this producing a skeleton-like representation of the pose](../images/pose-estimation/1785767451816-718130534.png)

*This skeleton structure is the standard intuitive output format for pose estimation tasks.*

Most accurate models predict heatmaps rather than coordinates directly. For each keypoint the network outputs a small grid where every cell holds a score. During training the target grid has a Gaussian bump centred on the true joint. At inference the location of the peak gives the keypoint and the peak value acts as a confidence score. A common setup takes a 256 by 192 person crop and outputs 64 by 48 heatmaps which is a stride of 4.

### 3.3 Important components

- A convolutional backbone such as ResNet or HRNet that extracts features from the image.
- A keypoint head that outputs one heatmap per keypoint.
- A decoding step that turns each heatmap peak into image coordinates and a confidence score.
- A skeleton definition that says which keypoints connect to which.
- For several people either a person detector for top down models or a grouping step for bottom up models.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the image through a convolutional backbone covered in an earlier module to extract features.
> - Predict a heatmap for each keypoint indicating its likely location.
> - Extract the most likely coordinate for each keypoint from its heatmap.
> - Connect related keypoints together based on known body structure forming the final skeleton.

### 4.2 Internal processing

In a top down model such as Keypoint R-CNN or HRNet the detector first finds person boxes. Each box is cropped and resized and the keypoint head predicts heatmaps for that one person. In a bottom up model such as OpenPose from Carnegie Mellon University the network predicts heatmaps for every joint in the whole image at once. It also predicts part affinity fields which point from one joint to the next joint of the same person. These fields let the model group joints into individual skeletons.

Heatmap models handle uncertainty well because a blurred heatmap simply means the model is unsure. Regression models such as BlazePose instead output coordinates directly from a light network. They are faster on phones but usually a little less precise.

### 4.3 Data flow

An image enters the backbone and becomes feature maps. The keypoint head turns them into a tensor of shape K by h by w where K is the number of keypoints. Decoding finds the peak of each heatmap and multiplies it by the stride to get pixel coordinates in the original image. torchvision Keypoint R-CNN returns keypoints of shape N by 17 by 3 where N is the number of people and the last dimension holds x and y and a visibility flag.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Segmentation covered in earlier lessons outlines the entire shape of a person while pose estimation locates only specific key joints like elbows and knees different ways to understand a person in an image.

![Segmentation outlining the entire shape of a person pose estimation locating only specific key joints like elbows and knees and these being different ways to understand a person in an image](../images/pose-estimation/1785767453432-810564257.png)

*This distinction highlights how pose estimation serves a different complementary purpose to the segmentation tasks covered earlier in this module.*

### 5.2 Component interaction

- Top down pose estimation uses an object detector from an earlier lesson to locate people before finding their keypoints.
- It uses the same convolutional backbones as the other tasks in this module.
- Keypoint R-CNN extends the R-CNN family of detectors that the next module covers in detail.
- OCR in the next lesson shifts focus to reading text within images.

### 5.3 Scalability considerations

In top down models the cost grows with the number of people because the keypoint head runs once per person box. Bottom up models keep a nearly constant cost per image which suits crowded scenes such as a stadium. For a single user in front of a phone a light top down or regression model is usually fastest.

### 5.4 Where it fits in production

Pose estimation powers fitness apps and sports analytics and physiotherapy tools and gesture control and motion capture for animation and games.

---

## 6. Examples

### 6.1 Beginner example

Decode keypoints from heatmaps and use them. The code builds three synthetic heatmaps for a shoulder and an elbow and a wrist on a 64 by 48 grid. It finds each peak and scales it by the stride of 4 back to image pixels. It then computes the elbow angle which is exactly what a fitness app checks. The wrist heatmap is made weak on purpose to show how a low confidence keypoint gets filtered.

```python
import numpy as np

H, W, stride = 64, 48, 4
names = ["shoulder", "elbow", "wrist"]
true_points = [(10, 20), (30, 22), (30, 40)]

ys, xs = np.mgrid[0:H, 0:W]
heatmaps = np.stack([
    np.exp(-((xs - x) ** 2 + (ys - y) ** 2) / (2 * 2.0 ** 2))
    for x, y in true_points
])
heatmaps[2] *= 0.25
print("Heatmaps shape:", heatmaps.shape)

keypoints = []
for name, hm in zip(names, heatmaps):
    y, x = np.unravel_index(np.argmax(hm), hm.shape)
    conf = hm[y, x]
    keypoints.append((x * stride, y * stride, conf))
    print(f"{name}: x={x * stride} y={y * stride} confidence={conf:.2f}")

def joint_angle(a, b, c):
    ba = np.array(a[:2]) - np.array(b[:2])
    bc = np.array(c[:2]) - np.array(b[:2])
    cos = ba.dot(bc) / (np.linalg.norm(ba) * np.linalg.norm(bc))
    return np.degrees(np.arccos(np.clip(cos, -1, 1)))

print(f"Elbow angle: {joint_angle(*keypoints):.1f} degrees")

visible = [name for name, kp in zip(names, keypoints) if kp[2] >= 0.5]
print("Keypoints above 0.5:", visible)

```

The output shows the heatmap tensor shape (3, 64, 48) and each keypoint with its confidence. The elbow angle comes out as 95.7 degrees. Only the shoulder and elbow pass the 0.5 threshold. In a real app you would skip the angle check when the wrist confidence is this low instead of giving the user wrong feedback.

### 6.2 Intermediate example

Run pose estimation on every frame of a workout video and compute the knee angle per frame. Count one squat each time the angle drops below a depth threshold and rises again. Smooth the keypoints over a few frames first so small jitters do not create false counts.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fitness and physiotherapy apps compute joint angles from pose keypoints in real time and give feedback such as go lower or keep your back straight.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that runs the pretrained Keypoint R-CNN from torchvision on your own photo. It needs torchvision installed and downloads the COCO keypoint weights on the first run.

```python
import torch
from torchvision.io import read_image, ImageReadMode
from torchvision.models.detection import keypointrcnn_resnet50_fpn, KeypointRCNN_ResNet50_FPN_Weights

weights = KeypointRCNN_ResNet50_FPN_Weights.DEFAULT
model = keypointrcnn_resnet50_fpn(weights=weights)
model.eval()
preprocess = weights.transforms()
keypoint_names = weights.meta["keypoint_names"]

image = read_image("squat.jpg", mode=ImageReadMode.RGB)
with torch.no_grad():
    result = model([preprocess(image)])[0]

people = result["scores"] > 0.8
keypoints = result["keypoints"][people]
print("People found:", len(keypoints))

if len(keypoints) > 0:
    for name, (x, y, _) in zip(keypoint_names, keypoints[0].tolist()):
        print(f"{name}: x={x:.0f} y={y:.0f}")

```

### 7.2 Code explanation

- KeypointRCNN_ResNet50_FPN_Weights.DEFAULT loads weights trained on COCO people with 17 keypoints.
- weights.meta['keypoint_names'] gives the names in order such as nose and left_shoulder and right_knee.
- The model first detects people and then predicts keypoints inside each box. This is the top down approach.
- Filtering by result['scores'] keeps only confident person detections.
- result['keypoints'] has shape N by 17 by 3 holding x and y in image pixels plus a visibility flag.

### 7.3 Best coding practices

- Filter people by detection score and keypoints by their own confidence before using them.
- Draw the skeleton on the image to sanity check results before computing angles.
- Compute angles from three keypoints rather than raw coordinates so the logic works for any body size and distance from the camera.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchvision provides Keypoint R-CNN with pretrained COCO weights.
- MediaPipe from Google provides the Pose Landmarker with 33 landmarks that runs in real time on phones and in the browser.
- Ultralytics provides YOLO pose models that detect people and keypoints in one pass.
- MMPose from OpenMMLab includes HRNet and ViTPose and many other research models.
- OpenPose from Carnegie Mellon University is the classic bottom up library.

### 8.2 Frameworks

PyTorch is the main framework for pose research. Mobile apps often use MediaPipe or export models to TensorFlow Lite or Core ML or ONNX so they run on device.

### 8.3 Tools

Annotation tools such as CVAT support keypoint labelling. Evaluation uses OKS based AP on the COCO keypoint benchmark. Plotting tools draw keypoints and skeleton lines on each frame to check results visually.

### 8.4 When to use each

Use MediaPipe or a small YOLO pose model for real time apps on a phone. Use a top down model such as HRNet or ViTPose when accuracy matters most. Use a bottom up model for crowded scenes with many people.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides precise joint-level understanding of body position.
- Well suited for movement and posture analysis applications.

### 9.2 Drawbacks

- Can struggle with occluded body parts such as a hand hidden behind the body.
- Overlapping people can make joints get assigned to the wrong person.
- A normal camera gives 2D coordinates only. Depth needs a 3D pose model or more cameras.

### 9.3 Trade-offs

Pose estimation trades some robustness to occlusion for precise structured information about body position that other tasks in this module do not directly provide.

### 9.4 Common mistakes

- Not handling occluded or low confidence keypoints which produces wrong skeleton lines and wrong angles.
- Using pose estimation when the task only needs to know that a person is present.
- Mixing up left and right. In COCO the left keypoints are the person's left which appear on the right side of the image for a person facing the camera.
- Flipping images for augmentation without also swapping left and right keypoint labels.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice for several people is a person detector followed by a top down keypoint model. Accuracy is reported as AP based on OKS on the COCO keypoints benchmark.

### 10.2 Optimization techniques

Use temporal smoothing across video frames to reduce jitter. A simple moving average works and a One Euro filter is a popular choice because it smooths slow movement while still following fast movement.

### 10.3 Performance recommendations

Choose a lightweight model such as one built on MobileNet from an earlier module for real time phone apps. Run pose estimation on a smaller crop around the person instead of the full frame.

---

## 11. Real Company Usage

### 11.1 Google

Google developed MediaPipe including the BlazePose model with 33 landmarks and the MoveNet model for fast pose estimation on phones and in browsers.

### 11.2 Microsoft

Microsoft Kinect for Xbox 360 tracked body joints in real time from a depth camera starting in 2010. The research paper behind it became a classic in pose estimation.

### 11.3 Meta

Facebook AI Research released DensePose which maps every pixel of a person to a 3D body surface. Meta Quest headsets use hand tracking which is pose estimation for fingers.

### 11.4 Carnegie Mellon University

Researchers at Carnegie Mellon University released OpenPose which made multi person bottom up pose estimation widely available.

### 11.5 Apple

Apple's Vision framework includes body pose detection so iOS apps can get body joints without training their own model.

### 11.6 FIFA

At the 2022 FIFA World Cup semi automated offside technology tracked 29 body points of every player using stadium cameras.

### 11.7 Production architecture

A typical production pipeline captures frames and runs a person detector and a keypoint model on the device or a GPU server. It smooths keypoints over time and then applies rules such as angle thresholds or a small classifier for actions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use a pretrained pose estimation model to detect and visualize the skeleton of a person in several photos.

### 12.2 Step-by-step implementation

1. Load a pretrained pose estimation model.
2. Run it on photos containing one or more people.
3. Extract the keypoint coordinates for each detected person.
4. Draw the skeleton connections between keypoints overlaid on each original photo.

### 12.3 Production-ready approach

A production ready approach measures accuracy on footage from the real setting with its camera angles and lighting. It filters low confidence keypoints and smooths over time. It tests on different body types and clothing so feedback is fair for every user.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is not handling low confidence or occluded keypoints which draws wrong skeleton lines. Another is forgetting to scale heatmap coordinates back to the original image size after resizing.

### 13.2 Debugging techniques

If keypoints are jittery apply temporal smoothing. If whole skeletons are wrong check the person detector first because a bad box gives a bad crop. If left and right are swapped check your flip augmentation and your keypoint order.

### 13.3 Monitoring

Monitor the average keypoint confidence and the share of frames where key joints fall below the threshold. A drop often means poor lighting or a new camera angle.

### 13.4 Logging

Log keypoint confidence and model version for each request. Store raw images only when users have agreed to it.

### 13.5 Security

Body movement data can identify a person and reveal health conditions. Process frames on the device when possible and store keypoints rather than video when you only need angles.

### 13.6 Cost optimization

Choosing a lightweight mobile-optimized pose estimation model reduces inference cost for real-time applications.

---

## 14. Summary

### 14.1 Key takeaways

- Pose estimation locates body keypoints such as elbows and knees.
- Most accurate models predict one heatmap per keypoint and take the peak.
- Top down models detect people first. Bottom up models find all joints and then group them.
- Joint angles from three keypoints power fitness and sports feedback.

### 14.2 Important points to remember

- Occluded body parts need low confidence handling.
- Temporal smoothing stabilises keypoints in video.
- The next lesson covers OCR which reads text within an image.

### 14.3 Quick revision

Pose estimation locates specific body key points and connects them into a skeleton structure powering applications that need to understand body position and movement. The next lesson covers OCR that shifts focus to reading and extracting text found within an image.

