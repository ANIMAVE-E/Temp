# Image Classification

*AI Engineer › Deep Learning Fundamentals › Computer Vision Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/image-classification

The previous module covered complete CNN architectures from LeNet through ConvNeXt. This module covers the real tasks these architectures are actually used for starting with image classification the most fundamental computer vision task.

![A whole image assigned a single label like cat by the model](../images/image-classification/1785843504432-154182930.png)

*This is exactly what image classification does: it assigns one overall label to an entire image.*

---

## 1. Introduction

### 1.1 What is it?

Image classification assigns a label to a whole image. In the usual single label case the model picks exactly one class out of a fixed list such as cat dog or car. The model does not say where in the image the object is. It only says what the image as a whole shows.

There is also multi label classification where an image can have several labels at once. A street photo might be tagged car and person and traffic light. Single label models use softmax so the class probabilities add up to 1. Multi label models use a separate sigmoid for each class so each label gets its own independent yes or no probability.

### 1.2 Why does it exist?

Image classification exists as the most basic computer vision task answering the simple but essential question of what an image contains overall.

### 1.3 Why should you learn it?

Image classification is the foundational task that every architecture covered in the previous module was originally designed and benchmarked on making it essential background for the rest of this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sorting a pile of photos into folders labeled cat dog or landscape based on the single main subject of each photo is exactly the kind of task image classification automates. Each photo gets exactly one label describing what it is overall.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to automatically sort a large collection of product photos by category without manually reviewing each one. Image classification directly solves this by assigning each photo a single relevant category label.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without image classification as a foundational task it would be much harder to evaluate and compare the architectures covered throughout the previous module.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Image classification | Assigning a label (or a set of labels) to an entire image |
| Class | One of the fixed categories the classifier can output |
| Logits | The raw scores from the last linear layer one per class before softmax |
| Softmax | Turns logits into probabilities that add up to 1. Used for single label classification |
| Sigmoid | Turns each logit into its own probability between 0 and 1. Used for multi label classification |
| Top-1 accuracy | The fraction of images where the highest scoring class is the correct one |
| Top-5 accuracy | The fraction of images where the correct class is anywhere in the five highest scoring classes |
| ImageNet-1K | The standard benchmark with about 1.28 million training images in 1000 classes used for every model in the previous module |

### 3.2 Fundamental principles

An entire input image is processed by the network that assigns one label to the whole image without providing any information about where in the image the relevant content actually is.

![An entire input image being processed the network assigning one label to the whole image and this giving no information about where in the image just what](../images/image-classification/1785767043834-616315182.png)

*This whole-image single-label nature is exactly what distinguishes image classification from the more detailed tasks covered later in this module.*

### 3.3 Important components

- Preprocessing. Resize and crop to the size the model expects (for example 224 by 224) and normalise each colour channel with the mean and standard deviation used in training.
- A convolutional backbone from the previous module (ResNet EfficientNet ConvNeXt and so on) that turns the image into a feature vector.
- A classification head. Usually global average pooling and one linear layer with one output per class.
- Softmax with cross entropy loss for single label tasks or sigmoid with binary cross entropy loss for multi label tasks.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the image and apply the same resize crop and normalisation that the model was trained with.
> - Pass it through the convolutional backbone to get feature maps.
> - Use global average pooling to turn the feature maps into one vector per image.
> - Pass the vector through the linear head to get one logit per class.
> - Apply softmax (single label) or sigmoid (multi label) and pick the top class or every class above a threshold.

### 4.2 Internal processing

Internally the convolutional backbone builds up increasingly abstract features from edges to complete object parts before the final layers combine these into a single class decision.

### 4.3 Data flow

An image flows through the entire convolutional network covered in the previous module ending in a single vector of class probabilities describing the whole image.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Image classification asks what is in an image overall while object detection covered in the next lesson asks where each thing is located within it. These are genuinely different questions covered throughout this module.

![Image classification asking what is in an image overall object detection asking where each thing is in the image and these being different questions covered throughout this module](../images/image-classification/1785767045459-147006058.png)

*This distinction sets up exactly how the rest of this module's tasks build increasingly detailed answers about image content.*

### 5.2 Component interaction

- Image classification uses the same convolutional backbones covered in the previous module as every other task in this module.
- It provides the foundation that object detection covered in the next lesson builds upon by also localizing objects.
- Its accuracy metrics covered in an earlier module remain relevant for evaluating classification-based systems broadly.

### 5.3 Scalability considerations

Classification needs only one forward pass and one small output per image so it is the cheapest vision task to serve. Images can be batched easily because they are all resized to the same shape. Adding more classes only grows the final linear layer. A ResNet-50 head for 1000 classes has about 2 million of its 25.6 million parameters.

### 5.4 Where it fits in production

Image classification powers production features like photo organization content moderation and product categorization across many industries.

---

## 6. Examples

### 6.1 Beginner example

Start with what the model actually outputs. Here are made up logits for three images and five classes. Softmax gives single label probabilities. Top-1 and top-k accuracy (here k = 2 because there are only five classes) follow directly and sigmoid shows the multi label view of the same scores.

```python
import torch

classes = ["cat", "dog", "car", "tree", "person"]
logits = torch.tensor([
    [4.0, 1.0, 0.2, 0.1, 0.5],
    [0.3, 2.5, 0.1, 0.2, 2.2],
    [0.2, 0.1, 3.1, 0.4, 2.9],
])
targets = torch.tensor([0, 4, 2])

probs = torch.softmax(logits, dim=1)
print("softmax rows sum to:", probs.sum(dim=1).round(decimals=3).tolist())
print("predictions:", [classes[i] for i in probs.argmax(dim=1)])

top1 = (probs.argmax(dim=1) == targets).float().mean().item()
top2 = (probs.topk(2, dim=1).indices == targets[:, None]).any(dim=1).float().mean().item()
print(f"top-1 accuracy {top1:.2f}  top-2 accuracy {top2:.2f}")

multi = torch.sigmoid(logits[2])
print("multi label for image 3:", [c for c, p in zip(classes, multi) if p > 0.9])
```

```text
softmax rows sum to: [1.0, 1.0, 1.0]
predictions: ['cat', 'dog', 'car']
top-1 accuracy 0.67  top-2 accuracy 1.00
multi label for image 3: ['car', 'person']
```

The second image is really a person but dog scored slightly higher so top-1 is wrong while top-2 counts it as correct. With sigmoid the third image is tagged both car and person which is what a multi label model would want for a street scene.

### 6.2 Intermediate example

Now a real classifier trained end to end. scikit-learn ships a small dataset of 8 by 8 handwritten digit images so this runs offline in a few seconds. It uses a train and test split normalisation a small CNN and reports top-1 top-3 and the weakest class.

```python
import torch
import torch.nn as nn
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
digits = load_digits()
images = torch.tensor(digits.images, dtype=torch.float32).unsqueeze(1) / 16.0
labels = torch.tensor(digits.target)
x_train, x_test, y_train, y_test = train_test_split(images, labels, test_size=0.25, random_state=0, stratify=labels)

mean, std = x_train.mean(), x_train.std()
x_train, x_test = (x_train - mean) / std, (x_test - mean) / std

model = nn.Sequential(
    nn.Conv2d(1, 16, 3, padding=1), nn.BatchNorm2d(16), nn.ReLU(),
    nn.Conv2d(16, 32, 3, padding=1), nn.BatchNorm2d(32), nn.ReLU(),
    nn.MaxPool2d(2),
    nn.Conv2d(32, 64, 3, padding=1), nn.BatchNorm2d(64), nn.ReLU(),
    nn.AdaptiveAvgPool2d(1), nn.Flatten(),
    nn.Linear(64, 10),
)
optimizer = torch.optim.AdamW(model.parameters(), lr=0.01)
loss_fn = nn.CrossEntropyLoss()

for epoch in range(15):
    model.train()
    permutation = torch.randperm(len(x_train))
    for start in range(0, len(x_train), 64):
        batch = permutation[start:start + 64]
        optimizer.zero_grad()
        loss = loss_fn(model(x_train[batch]), y_train[batch])
        loss.backward()
        optimizer.step()

model.eval()
with torch.no_grad():
    logits = model(x_test)
top1 = (logits.argmax(dim=1) == y_test).float().mean().item()
top3 = (logits.topk(3, dim=1).indices == y_test[:, None]).any(dim=1).float().mean().item()
print(f"train images {len(x_train)}  test images {len(x_test)}")
print(f"test top-1 accuracy {top1:.3f}  top-3 accuracy {top3:.3f}")

per_class = [(logits.argmax(1)[y_test == c] == c).float().mean().item() for c in range(10)]
worst = min(range(10), key=lambda c: per_class[c])
print(f"weakest class: digit {worst} with accuracy {per_class[worst]:.3f}")
```

```text
train images 1347  test images 450
test top-1 accuracy 0.989  top-3 accuracy 0.998
weakest class: digit 8 with accuracy 0.907
```

Overall accuracy looks excellent but the per class check shows that the digit 8 is much weaker than the rest. Always look below the headline number with per class accuracy or a confusion matrix before shipping a classifier.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's deep learning model for diabetic retinopathy classifies retinal photographs by disease severity. It was validated in a 2016 JAMA study and has been used for screening at partner eye hospitals in India such as Aravind Eye Hospital where there are too few eye specialists for the number of patients.

---

## 7. Code Implementation

### 7.1 Complete implementation

This is the standard fine-tuning recipe. It loads an ImageNet pretrained ResNet-18 replaces its 1000 class head with one for your classes trains the new head first and uses the preprocessing that matches the weights. It expects a folder of images with one sub folder per class (data/train/cat data/train/dog and so on) and downloads about 45 MB of weights the first time.

```python
import torch
import torch.nn as nn
from torch.utils.data import DataLoader
from torchvision.datasets import ImageFolder
from torchvision.models import resnet18, ResNet18_Weights

weights = ResNet18_Weights.IMAGENET1K_V1
preprocess = weights.transforms()

train_data = ImageFolder("data/train", transform=preprocess)
loader = DataLoader(train_data, batch_size=32, shuffle=True)

model = resnet18(weights=weights)
for param in model.parameters():
    param.requires_grad = False
model.fc = nn.Linear(model.fc.in_features, len(train_data.classes))

optimizer = torch.optim.AdamW(model.fc.parameters(), lr=1e-3)
loss_fn = nn.CrossEntropyLoss()

for epoch in range(3):
    model.train()
    for images, labels in loader:
        optimizer.zero_grad()
        loss = loss_fn(model(images), labels)
        loss.backward()
        optimizer.step()
    print(f"epoch {epoch + 1} last batch loss {loss.item():.3f}")

model.eval()
image, label = train_data[0]
with torch.no_grad():
    probs = torch.softmax(model(image.unsqueeze(0)), dim=1)[0]
best = probs.argmax().item()
print("predicted", train_data.classes[best], "with probability", round(probs[best].item(), 3))
```

### 7.2 Code explanation

- weights.transforms() resizes crops and normalises images exactly as the pretrained weights expect. Using a different normalisation is one of the most common silent bugs.
- ImageFolder reads class names from the sub folder names so train_data.classes gives the label list.
- Setting requires_grad to False freezes the backbone. Only the new model.fc layer is trained at first which is fast and works well with a few hundred images per class.
- With more data unfreeze the later layers too and continue with a smaller learning rate. Fine-tuning strategies are covered in detail in the Transfer Learning module.
- softmax then argmax gives the predicted class and its probability.

### 7.3 Best coding practices

- Use a pretrained backbone from the previous module and fine-tune it rather than training a classifier entirely from scratch.
- Report both accuracy and confidence when evaluating a classification model not just the final predicted label.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision. Pretrained backbones weights enums with matching transforms and ImageFolder for folder based datasets.
- timm (PyTorch Image Models). Hundreds of pretrained classification models with a common interface.
- Hugging Face Transformers. AutoModelForImageClassification and the image-classification pipeline.
- Keras. keras.applications models and image_dataset_from_directory for folder based datasets.

### 8.2 Frameworks

Every major deep learning framework provides strong support for image classification building directly on the architectures covered in the previous module.

### 8.3 Tools

A confusion matrix (from the ML and AI Visualization module) shows which classes get mixed up. scikit-learn's classification_report gives per class precision and recall. For debugging tools such as Grad-CAM highlight which part of the image drove a prediction which helps catch a model that is looking at the background instead of the object.

### 8.4 When to use each

Use image classification when only the overall content of an image matters not where specific objects are located within it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple well-understood task with mature tooling and pretrained models available.
- Fast and efficient since it only requires a single label output per image.

### 9.2 Drawbacks

- Provides no information about where relevant content is located within the image.
- Struggles with images containing multiple distinct subjects that would need different labels.

### 9.3 Trade-offs

Image classification trades detailed spatial information for simplicity and speed a trade-off that works well when only overall content matters.

### 9.4 Common mistakes

- Using image classification for tasks that actually need object location like counting multiple objects in an image.
- Not considering object detection or segmentation covered in upcoming lessons when spatial information genuinely matters.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice fine-tunes a pretrained backbone from the previous module rather than training a classifier from scratch whenever possible.

### 10.2 Optimization techniques

Use data augmentation covered in an earlier module to improve classification robustness especially with limited training data.

### 10.3 Performance recommendations

Choose a backbone architecture from the previous module that matches the task's accuracy and compute requirements.

---

## 11. Real Company Usage

### 11.1 ImageNet benchmark

The ImageNet Large Scale Visual Recognition Challenge (2010 to 2017) was an image classification contest. AlexNet VGG GoogLeNet and ResNet from the previous module all became famous by winning or placing in it.

### 11.2 Diabetic retinopathy screening in India

Google Health trained a classifier on retinal photographs that grades diabetic retinopathy and has worked with Aravind Eye Hospital and Sankara Nethralaya in India to use it in screening programmes.

### 11.3 IDx-DR (now LumineticsCore)

In 2018 the US FDA authorised IDx-DR as the first autonomous AI system that classifies retinal images as more than mild diabetic retinopathy or not without a specialist reading the image.

### 11.4 Apple Photos

Apple's machine learning research blog describes the on-device neural network in Photos that classifies scenes and objects into a taxonomy of over a thousand categories so you can search your library for words like beach or dog.

### 11.5 Plantix

Plantix is a crop advisory app widely used by farmers in India. A farmer photographs a sick plant and the app classifies the likely disease or pest and suggests treatment.

### 11.6 Production architecture

A typical production classifier is a fine-tuned pretrained backbone behind an API or inside an app. It returns the top classes with probabilities. Low confidence results are sent to a human or a fallback and the predictions are logged to watch for drift.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a pretrained classification model for a custom set of categories and evaluate its accuracy.

### 12.2 Step-by-step implementation

1. Collect or find a small dataset with several distinct image categories.
2. Load a pretrained backbone from the previous module and replace its final classification layer.
3. Fine-tune the model on this new dataset.
4. Evaluate accuracy on a held-out test set.

### 12.3 Production-ready approach

A production-ready approach fine-tunes a pretrained backbone applies data augmentation and validates performance carefully before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is preprocessing images differently at serving time than in training such as a different resize or forgetting the mean and standard deviation normalisation. Accuracy drops with no error message. Another is using classification when the task needs object locations or counts in which case object detection from the next lesson fits better.

### 13.2 Debugging techniques

If classification accuracy is poor check for class imbalance or mislabeled training examples before assuming the architecture is at fault.

### 13.3 Monitoring

Monitor classification accuracy and confidence distributions in production to detect data drift over time.

### 13.4 Logging

Log predicted class and confidence score for every classification made in production for later auditing and analysis.

### 13.5 Security

Validate and size limit uploaded images before decoding them to guard against malformed or very large files. Classifiers can also be fooled by adversarial examples (tiny crafted pixel changes) and by adversarial patches stuck on real objects. For high stakes decisions such as moderation or medical triage combine the model with confidence thresholds and human review.

### 13.6 Cost optimization

Choosing an efficient backbone like MobileNet or EfficientNet covered in the previous module keeps classification inference cost low.

---

## 14. Summary

### 14.1 Key takeaways

- Image classification assigns a single label to an entire image.
- It is the foundational task that the architectures in the previous module were designed for.
- It provides no spatial information about where relevant content is located.

### 14.2 Important points to remember

- Use pretrained backbones and fine-tune them for new classification tasks.
- Consider object detection or segmentation when spatial location matters.
- The next lesson covers object detection that answers where things are located within an image.

### 14.3 Quick revision

Image classification assigns one label describing the overall content of an image the foundational task behind every architecture covered in the previous module. The next lesson covers object detection that goes further by also identifying where each object is located within the image.

