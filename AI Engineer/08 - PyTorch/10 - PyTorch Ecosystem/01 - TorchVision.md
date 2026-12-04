# TorchVision

*AI Engineer › PyTorch › PyTorch Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/torchvision

This is the first lesson of the PyTorch Ecosystem module which covers libraries built on top of PyTorch. It covers TorchVision the official computer vision library. You will use its datasets its transforms v2 API and its pretrained models and you will fine tune a ResNet on a new task in a few lines.

![An image task needing data handling models and transforms TorchVision providing all three ready-made and well-tested resulting in image project built dramatically faster than from scratch](../images/torchvision/1785937019451-498172520.png)

*This is exactly what TorchVision provides: the datasets models and transforms an image project needs all ready-made and well-tested.*

---

## 1. Introduction

### 1.1 What is it?

TorchVision is PyTorch's official library for computer vision. It has four main parts. torchvision.datasets has loaders for common datasets such as CIFAR10 and ImageNet. torchvision.transforms.v2 has image preprocessing and augmentation. torchvision.models has architectures such as ResNet EfficientNet ViT Faster R-CNN and DeepLabV3 with pretrained weights. torchvision.ops has vision specific operations such as non maximum suppression and RoIAlign.

### 1.2 Why does it exist?

Nearly every image project needs the same pieces. It needs a way to load images a consistent way to resize and normalise them augmentation for training and a strong starting model. Writing these from scratch is slow and easy to get subtly wrong. A small normalisation mistake can quietly ruin a pretrained model's accuracy. TorchVision gives tested versions that match how its pretrained weights were trained.

### 1.3 Why should you learn it?

This builds on CNN basics from the Model Building module and on Dataset and DataLoader from the Data Loading module. TorchVision is where those ideas turn into real projects. Fine tuning a pretrained TorchVision model is often the fastest route to a strong image classifier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well stocked hardware store saves a builder from forging every tool from raw metal. TorchVision is that store for image work. Datasets transforms and trained models are already on the shelf and they are made to fit together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a crop disease classifier spent a week writing image loading and augmentation code and still got poor accuracy because they normalised with the wrong mean and standard deviation. Switching to a TorchVision pretrained ResNet with weights.transforms() fixed the preprocessing and fine tuning only the last layer gave good accuracy on a few thousand labelled photos.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> CNN basics explain how convolution works. TorchVision supplies the practical parts around the model so you can spend your time on your data and your task instead of on plumbing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| transforms.v2 | The current TorchVision transforms API. It works on images videos bounding boxes and masks together |
| ToImage and ToDtype | v2 steps that turn a PIL image or array into a tensor image and convert it to float in the 0 to 1 range |
| Weights enum | Objects such as ResNet18_Weights.DEFAULT that hold pretrained weights plus their matching transforms and class names |
| Pretrained model | A model already trained on a large dataset such as ImageNet ready to use or fine tune |
| Fine tuning | Training a pretrained model further on your own data often after replacing its last layer |
| torchvision.ops | Vision operations such as nms box_iou and roi_align used by detection models |

### 3.2 Fundamental principles

Building image tools from scratch is slow and error prone. TorchVision gives you the same CNN ideas with the infrastructure already written and tested. The most important principle is consistency. The exact same resizing cropping and normalisation must be used in training validation and inference and must match what the pretrained weights expect.

![Building image tools from scratch covered in the CNN lesson being slow and error-prone compared with TorchVision providing ready-made datasets models and transforms directly](../images/torchvision/1785937021519-659763778.png)

*This comparison shows exactly why TorchVision matters: the same underlying CNN concepts but with the tedious infrastructure work already done.*

### 3.3 Important components

- torchvision.datasets for standard datasets plus ImageFolder for your own folders of images.
- torchvision.transforms.v2 for preprocessing and augmentation.
- torchvision.models with weights enums that bundle weights transforms and metadata.
- torchvision.ops and torchvision.io for detection operations and fast image and video decoding.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Organise your images and load them with ImageFolder or a dataset class.
> - Build a v2 transform pipeline or use weights.transforms().
> - Load a pretrained model such as resnet18(weights=ResNet18_Weights.DEFAULT).
> - Replace the final layer to match your number of classes.
> - Fine tune and evaluate with the same preprocessing at inference.

### 4.2 Internal processing

When you pass a weights enum the model builder creates the architecture then downloads the matching state dict once and loads it with load_state_dict just as in the Loading Models lesson. weights.transforms() returns the resize crop and normalisation used to evaluate those weights. A v2 transform pipeline is applied inside the dataset's __getitem__ so each image is transformed when the DataLoader asks for it.

![Starting an image-based project needing data and models using TorchVision's transforms to preprocess images consistently loading a pre-trained CNN architecture like ResNet fine-tuning or using that model directly skipping training from scratch](../images/torchvision/1785937023206-663174092.png)

*This flow is exactly the practical process behind using TorchVision to jump-start a real image project.*

### 4.3 Data flow

An image file is decoded into a uint8 tensor or PIL image. The v2 pipeline resizes crops and flips it converts it to float in the range 0 to 1 and normalises each channel with the ImageNet mean and standard deviation. The DataLoader stacks images into a batch of shape [batch, 3, height, width]. The model returns logits for each class.

![Why use TorchVision instead of building image tools manually including providing well-tested pre-trained CNN architectures directly standardizing common image preprocessing steps and including ready-made datasets for learning and benchmarking](../images/torchvision/1785937025285-456576164.png)

*Recognizing these benefits together is exactly what a developer needs to see why TorchVision is the standard starting point for nearly every PyTorch image project.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An image classification or detection project needing a fast start has TorchVision provide datasets transforms and pre-trained models. That pre-trained model gets fine-tuned on the project's specific data producing a working image model far faster than building everything manually.

![An image classification or detection project needing a fast start TorchVision providing datasets transforms and pre-trained models pre-trained model fine-tuned on the project's specific data working image model produced far faster than building everything manually](../images/torchvision/1785937026966-278493596.png)

*This end-to-end view is exactly how TorchVision fits into a real image project from raw start to a working fine-tuned model.*

### 5.2 Component interaction

- The next lesson covers TorchAudio the matching toolkit for audio tasks.
- This builds directly on CNN basics from the Model Building module.
- It also uses Dataset and DataLoader from the Data Loading module because TorchVision datasets plug straight into a DataLoader.

### 5.3 Scalability considerations

TorchVision models range from small mobile friendly ones such as MobileNetV3 and EfficientNet B0 to large ones such as ViT and ConvNeXt. Each weights enum lists accuracy parameter count and compute cost in weights.meta so you can choose a model that fits your hardware and latency budget.

### 5.4 Where it fits in production

Production vision systems commonly start from a pretrained backbone and fine tune it on their own labelled data. The trained model is then exported with ONNX or torch.export as covered in the Model Saving and Deployment module.

---

## 6. Examples

### 6.1 Beginner example

The first example builds a training transform pipeline with the v2 API and runs it through a DataLoader. FakeData generates random images so the example needs no download. With your own images you would use datasets.ImageFolder("data/train" transform=train_tf) instead.

```python
import torch
from torch.utils.data import DataLoader
from torchvision import datasets
from torchvision.transforms import v2

train_tf = v2.Compose([
    v2.ToImage(),
    v2.RandomResizedCrop(224, antialias=True),
    v2.RandomHorizontalFlip(),
    v2.ToDtype(torch.float32, scale=True),
    v2.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
])

dataset = datasets.FakeData(size=64, image_size=(3, 256, 256), num_classes=5, transform=train_tf)
loader = DataLoader(dataset, batch_size=16, shuffle=True)

images, labels = next(iter(loader))
print("Number of images:", len(dataset))
print("Batch shape:", tuple(images.shape))
print("dtype:", images.dtype)
print("Labels shape:", tuple(labels.shape))
```

```text
Number of images: 64
Batch shape: (16, 3, 224, 224)
dtype: torch.float32
Labels shape: (16,)
```

### 6.2 Intermediate example

The second example fine tunes a pretrained ResNet18 for a 5 class task. It freezes the backbone and replaces the final fully connected layer so only 2565 parameters are trained. It uses weights.transforms() so preprocessing matches the pretrained weights. The first run downloads the ResNet18 weights which are about 45 MB and caches them under ~/.cache/torch.

```python
import torch
import torch.nn as nn
from torch.utils.data import DataLoader
from torchvision import datasets, models

weights = models.ResNet18_Weights.DEFAULT
model = models.resnet18(weights=weights)
preprocess = weights.transforms()

for param in model.parameters():
    param.requires_grad = False
model.fc = nn.Linear(model.fc.in_features, 5)

dataset = datasets.FakeData(size=32, image_size=(3, 256, 256), num_classes=5, transform=preprocess)
loader = DataLoader(dataset, batch_size=8, shuffle=True)
optimizer = torch.optim.AdamW(model.fc.parameters(), lr=1e-3)
loss_fn = nn.CrossEntropyLoss()

model.train()
for images, labels in loader:
    optimizer.zero_grad()
    loss = loss_fn(model(images), labels)
    loss.backward()
    optimizer.step()

trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
total = sum(p.numel() for p in model.parameters())
print("Trainable parameters:", trainable, "of", total)
print("Output shape:", tuple(model(images).shape))
```

```text
Trainable parameters: 2565 of 11179077
Output shape: (8, 5)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A photo moderation team fine tunes a pretrained TorchVision backbone on their own labelled images. They first train only the new head then unfreeze the last block with a lower learning rate. The exact same weights.transforms() preprocessing is used in their inference service.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete inference pipeline with a pretrained ResNet18. It uses the weights enum to get the matching transforms and the ImageNet class names. A random uint8 tensor stands in for a real photo. The first run downloads the ResNet18 weights which are about 45 MB and caches them under ~/.cache/torch.

```python
import torch
from torchvision import models


def build_pipeline():
    weights = models.ResNet18_Weights.IMAGENET1K_V1
    model = models.resnet18(weights=weights)
    model.eval()
    return weights.transforms(), model, weights.meta["categories"]


if __name__ == "__main__":
    preprocess, model, categories = build_pipeline()
    image = torch.randint(0, 256, (3, 300, 400), dtype=torch.uint8)
    batch = preprocess(image).unsqueeze(0)

    with torch.inference_mode():
        probs = model(batch).softmax(dim=1)
    top_prob, top_idx = probs.max(dim=1)
    print("Input batch shape:", tuple(batch.shape))
    print("Output shape:", tuple(probs.shape))
    print("Number of ImageNet classes:", len(categories))
    print("Top class index is valid:", 0 <= top_idx.item() < len(categories))
```

```text
Input batch shape: (1, 3, 224, 224)
Output shape: (1, 1000)
Number of ImageNet classes: 1000
Top class index is valid: True
```

### 7.2 Code explanation

- ResNet18_Weights.IMAGENET1K_V1 names a specific set of pretrained weights. ResNet18_Weights.DEFAULT always points to the best available set.
- weights.transforms() returns the resize centre crop and normalisation those weights were evaluated with so you cannot get the numbers wrong.
- weights.meta["categories"] gives the 1000 ImageNet class names for turning an index into a label.
- The transform accepts a uint8 tensor image so a real photo read with torchvision.io.decode_image works the same way.
- softmax turns logits into probabilities and max picks the top class.

### 7.3 Best coding practices

- Use weights enums instead of the old pretrained=True flag which has been deprecated since TorchVision 0.13.
- Use transforms.v2 for new code and ToImage plus ToDtype instead of ToTensor.
- Use the same preprocessing for training validation and inference without random augmentation at inference.
- Start from a pretrained model when your images are reasonably similar to natural photos.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TorchVision for datasets transforms pretrained models and vision operations.
- timm (PyTorch Image Models) for hundreds of extra pretrained image architectures.
- Hugging Face Transformers for vision transformers and image processors.
- Albumentations as an alternative augmentation library.

### 8.2 Frameworks

Detection and segmentation frameworks such as Detectron2 and Ultralytics YOLO are built on PyTorch and use torchvision.ops for operations such as non maximum suppression.

### 8.3 Tools

Labelling tools such as Label Studio and CVAT export datasets in common formats such as image folders or COCO JSON which TorchVision can load with ImageFolder or CocoDetection.

### 8.4 When to use each

Use TorchVision for standard classification detection and segmentation work. Reach for timm when you need an architecture TorchVision does not ship. Use Detectron2 or Ultralytics when you want a full detection training framework.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Pretrained weights save days of training and work well with small datasets.
- Weights enums bundle the right preprocessing so mistakes are less likely.
- transforms.v2 keeps boxes and masks in sync with the image during augmentation.

### 9.2 Drawbacks

- ImageNet pretrained models may transfer poorly to very different images such as X rays or satellite bands.
- Pretrained weights need a download on first use and have their own licences to check.
- Very specialised preprocessing may still need custom code.

### 9.3 Trade-offs

TorchVision trades some flexibility for speed and reliability. For most image tasks that trade is clearly worth it. Freezing more layers trains faster and needs less data but may limit accuracy while unfreezing more layers can reach higher accuracy but needs more data and care.

### 9.4 Common mistakes

- Using wrong normalisation values for a pretrained model.
- Applying random augmentation at inference time.
- Forgetting to replace the final layer so the model still outputs 1000 ImageNet classes.
- Using the old pretrained=True argument which is deprecated and prints a warning in current TorchVision.

---

## 10. Best Practices

### 10.1 Industry standards

Teams start from a pretrained TorchVision model when their task is reasonably close to natural images and keep preprocessing defined in one place that both training and serving import.

### 10.2 Optimization techniques

Fine tune in stages. Train the new head first with the backbone frozen then unfreeze deeper layers with a smaller learning rate.

### 10.3 Performance recommendations

Pick the architecture from weights.meta using accuracy and compute numbers. Decode images with torchvision.io and run augmentations on batches where possible to keep the GPU busy.

---

## 11. Real Company Usage

### 11.1 The PyTorch team

TorchVision is maintained by the PyTorch team at Meta and ships reference training scripts that reproduce the accuracy of its pretrained weights.

### 11.2 Detectron2

Meta's Detectron2 detection and segmentation library is built on PyTorch and uses torchvision.ops operations such as RoIAlign and non maximum suppression.

### 11.3 Ultralytics YOLO

The Ultralytics YOLO library which is widely used for object detection uses torchvision.ops.nms in its post processing step.

### 11.4 timm

The timm library from Hugging Face extends the TorchVision idea with hundreds of pretrained image models that follow the same PyTorch nn.Module interface.

### 11.5 Hugging Face tutorials

The Hugging Face image classification tutorials use torchvision transforms to preprocess and augment images before fine tuning a vision transformer.

### 11.6 Kaggle

Many public Kaggle notebooks for image competitions start from TorchVision or timm pretrained backbones and fine tune them which you can read freely to see these patterns in practice.

### 11.7 Production architecture

A typical production setup keeps the preprocessing and model definition in a shared package fine tunes a pretrained backbone on labelled data exports the model and serves it with the exact same preprocessing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine tune a pretrained ResNet18 to classify your own small set of images.

### 12.2 Step-by-step implementation

1. Collect a few hundred images into folders such as data/train/cat and data/train/dog.
2. Load them with datasets.ImageFolder and a v2 training transform with augmentation.
3. Load resnet18(weights=ResNet18_Weights.DEFAULT) and replace model.fc for your class count.
4. Train only the new head for a few epochs then unfreeze layer4 with a lower learning rate.
5. Evaluate on a validation folder using weights.transforms() and report accuracy.

### 12.3 Production-ready approach

A production ready approach defines preprocessing once stores the weights enum name and class list with the trained model and checks accuracy on a held out set before export.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is different preprocessing in training and serving such as a different resize or missing normalisation. Accuracy drops in production even though the model itself is fine.

### 13.2 Debugging techniques

Feed the same image through the training and serving pipelines and compare the tensors with torch.allclose. Plot a few transformed images to check that crops and flips look sensible.

### 13.3 Monitoring

Monitor accuracy on fresh labelled samples and watch for drift such as new camera types or lighting.

### 13.4 Logging

Log the TorchVision version the weights enum name and the transform settings for each trained model.

### 13.5 Security

Images can contain faces or private documents so store training data and models with proper access control. Download pretrained weights only from official sources.

### 13.6 Cost optimization

Fine tuning a pretrained model needs far less GPU time and labelled data than training from scratch. Smaller models such as MobileNetV3 also cut serving cost when their accuracy is enough.

---

## 14. Summary

### 14.1 Key takeaways

- TorchVision provides datasets transforms v2 pretrained models and vision operations.
- Weights enums bundle pretrained weights with their matching preprocessing and class names.
- Fine tuning a pretrained model is the standard starting point for most image tasks.

### 14.2 Important points to remember

- Use the same preprocessing in training validation and inference.
- Replace the final layer to match your classes.
- The next lesson covers TorchAudio the matching toolkit for audio tasks.

### 14.3 Quick revision

TorchVision gives image projects tested datasets transforms and pretrained models so you can fine tune instead of starting from scratch. Keep preprocessing consistent and use weights enums. The next lesson covers TorchAudio the matching toolkit for audio tasks.

