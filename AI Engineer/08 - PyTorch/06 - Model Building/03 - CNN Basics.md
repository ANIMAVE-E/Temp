# CNN Basics

*AI Engineer › PyTorch › Model Building* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/cnn-basics

The previous lesson covered the MLP a general-purpose stack of linear layers. This lesson covers CNN basics a specialized architecture built specifically for images sliding small filters across a pixel grid to detect visual patterns.

![An image pixels arranged in a meaningful spatial grid CNN sliding small filters across that grid to detect patterns resulting in model learns visual features like edges shapes and textures](../images/cnn-basics/1785935338595-505619818.png)

*This is exactly what a CNN does: sliding small filters across an image's spatial grid to detect the visual patterns that actually matter.*

---

## 1. Introduction

### 1.1 What is it?

A convolutional neural network or CNN uses convolutional layers that slide small filters across an image's pixel grid. Each filter detects one kind of visual pattern such as an edge a corner or a texture while the layer keeps the image's spatial layout.

In PyTorch images are tensors of shape (batch, channels, height, width). A greyscale 28 by 28 image is (1, 1, 28, 28) and a colour image has 3 channels for red green and blue. nn.Conv2d(in_channels, out_channels, kernel_size) learns out_channels filters and each filter looks at all input channels inside a small kernel_size window.

### 1.2 Why does it exist?

CNNs exist because a plain MLP covered in the previous lesson treats an image as a flat list of numbers completely ignoring its spatial structure. A CNN instead is built specifically to respect and exploit that structure.

### 1.3 Why should you learn it?

This builds directly on the MLP covered in the previous lesson adapting the general idea of stacked layers into an architecture specialized for the spatial nature of images.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A magnifying glass sliding across a photograph examining small regions one at a time for interesting details mirrors exactly how a CNN's filters slide across an image looking for meaningful patterns.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early prototype flattened images into a long list of pixel values and fed them into a plain MLP and the model struggled badly since it completely lost any sense of which pixels were spatially near each other. Switching to a CNN respecting the image's actual grid structure dramatically improved accuracy on the exact same data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> An MLP covered in the previous lesson treats every input independently with no sense of spatial relationships. A CNN instead is purpose-built for image data useful whenever the spatial arrangement of the input like nearby pixels genuinely carries meaning.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Filter (kernel) | A small learnable grid of weights sliding across the image to detect a pattern |
| Convolution | The sliding weighted sum a filter performs at every position of the image |
| Feature map | The output grid of one filter showing where its pattern was found |
| Channel | One layer of values per pixel. Input images have 1 or 3 and each filter adds one output channel |
| Stride | How many pixels the filter moves at each step. Stride 2 halves the output size |
| Padding | Extra border pixels (usually zeros) added so the output can keep the input's size |
| Pooling | Shrinking a feature map by taking the max or average of each small region |

### 3.2 Fundamental principles

An MLP on raw pixels covered earlier ignores spatial structure entirely. A CNN instead has filters slide across the image respecting its spatial structure directly.

![An MLP on raw pixels covered earlier ignoring spatial structure entirely compared with CNN having filters slide across the image respecting its spatial structure](../images/cnn-basics/1785935340660-678828643.png)

*This comparison shows exactly why CNNs work so much better for images: they are purpose-built to respect spatial relationships an MLP simply ignores.*

### 3.3 Important components

- Filters small learnable weight grids detecting specific visual patterns.
- Convolutional layers applying filters across the entire image to extract features.
- Pooling layers reducing feature map size while preserving important detected patterns.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take an image as a grid of pixel values.
> - Slide a small filter across the image computing a local sum.
> - Stack several filters to detect different visual patterns.
> - Deeper layers combine simple patterns into complex features.

### 4.2 Internal processing

At every position the filter multiplies its weights by the pixels under it adds them up with a bias and writes one number into the feature map. The output size follows a simple rule: out = floor((in + 2 × padding − kernel) / stride) + 1. A 28 pixel input with a 3 by 3 kernel no padding and stride 1 gives 26. A 2 by 2 max pool then halves 26 to 13.

The same filter weights are used at every position. This weight sharing is why a conv layer is so small. Eight 3 by 3 filters on a greyscale image need only 8 × 9 + 8 = 80 parameters. A fully connected layer producing the same 8 × 26 × 26 outputs from 784 pixels would need 784 × 5408 + 5408 = 4,245,280 parameters.

![Taking an image as a grid of pixel values sliding a small filter across the image computing a local sum stacking several filters to detect different visual patterns deeper layers combine simple patterns into complex features](../images/cnn-basics/1785935342239-19431848.png)

*This flow is exactly the practical process behind how a CNN extracts visual features from an image.*

### 4.3 Data flow

Reasons to use a CNN instead of a plain MLP for images include respecting an image's spatial structure sharing filter weights across the whole image so far fewer parameters are needed and detecting a pattern wherever it appears. A shifted input gives a shifted feature map and pooling then makes the final prediction tolerant of small shifts.

![Why use a CNN instead of a plain MLP for images including respecting an image's spatial structure unlike a flat MLP sharing filter weights across the whole image using far fewer parameters and detecting the same pattern regardless of where it appears in the image](../images/cnn-basics/1785935344051-669851900.png)

*Recognizing these benefits together is exactly what a developer needs to see why a CNN is the standard effective choice for image-based problems.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw image data needing visual pattern recognition has convolutional layers slide filters across the image extracting features. Pooling layers reduce size while keeping important features and fully connected layers turn extracted features into a final prediction.

![Raw image data needing visual pattern recognition convolutional layers sliding filters across the image extracting features pooling layers reduce size while keeping important features fully connected layers turn extracted features into a final prediction](../images/cnn-basics/1785935345710-172777595.png)

*This end-to-end view is exactly how a CNN fits together from raw pixels to a final usable prediction.*

### 5.2 Component interaction

- The next lesson covers RNN basics specialized layers built for understanding sequential data.
- This builds directly on the MLP covered in the previous lesson.
- It also connects to TorchVision covered in the PyTorch Ecosystem module that provides pre-built well-tested CNN architectures.

### 5.3 Scalability considerations

CNNs scale to very large images and deep architectures and pooling layers help keep computation manageable as networks grow deeper.

### 5.4 Where it fits in production

Production computer vision systems from photo tagging to medical imaging rely on CNN architectures as their standard foundational building block.

---

## 6. Examples

### 6.1 Beginner example

A hand made vertical edge filter applied to a tiny image that is dark on the left and bright on the right. F.conv2d is the function behind nn.Conv2d. The feature map lights up (value 3) only where the window covers the dark to bright boundary.

```python
import torch
import torch.nn.functional as F

image = torch.zeros(1, 1, 5, 5)
image[..., :, 2:] = 1.0

vertical_edge = torch.tensor([[[[-1.0, 0.0, 1.0],
                                [-1.0, 0.0, 1.0],
                                [-1.0, 0.0, 1.0]]]])

feature_map = F.conv2d(image, vertical_edge)
print(image[0, 0])
print(feature_map[0, 0])

```

```text
tensor([[0., 0., 1., 1., 1.],
        [0., 0., 1., 1., 1.],
        [0., 0., 1., 1., 1.],
        [0., 0., 1., 1., 1.],
        [0., 0., 1., 1., 1.]])
tensor([[3., 3., 0.],
        [3., 3., 0.],
        [3., 3., 0.]])
```

In a real CNN nobody writes these numbers. Training learns filters like this one by itself because they help reduce the loss.

### 6.2 Intermediate example

A small CNN trained to tell images with one vertical line from images with one horizontal line at a random position. It uses padding=1 to keep sizes and AdaptiveAvgPool2d(1) to average each feature map into a single number so the final linear layer does not depend on the image size.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


def make_images(n):
    images = torch.rand(n, 1, 16, 16) * 0.3
    labels = torch.randint(0, 2, (n,))
    for i in range(n):
        pos = torch.randint(2, 14, (1,)).item()
        if labels[i] == 0:
            images[i, 0, :, pos] = 1.0
        else:
            images[i, 0, pos, :] = 1.0
    return images, labels


model = nn.Sequential(
    nn.Conv2d(1, 4, kernel_size=3, padding=1),
    nn.ReLU(),
    nn.MaxPool2d(2),
    nn.Conv2d(4, 8, kernel_size=3, padding=1),
    nn.ReLU(),
    nn.AdaptiveAvgPool2d(1),
    nn.Flatten(),
    nn.Linear(8, 2),
)

train_x, train_y = make_images(512)
test_x, test_y = make_images(200)
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.CrossEntropyLoss()

for epoch in range(30):
    optimizer.zero_grad()
    loss = loss_fn(model(train_x), train_y)
    loss.backward()
    optimizer.step()

model.eval()
with torch.no_grad():
    accuracy = (model(test_x).argmax(dim=1) == test_y).float().mean().item()
print(f"Test accuracy: {accuracy:.2f}")
print("Parameters:", sum(p.numel() for p in model.parameters()))

```

```text
Test accuracy: 1.00
Parameters: 354
```

Only 354 parameters reach full accuracy because the conv filters learn to spot vertical or horizontal strokes wherever they are.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A photo-sharing platform uses a CNN to automatically detect and tag objects in uploaded images relying on the network's learned filters to recognize the same object regardless of where it appears in the frame.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a basic CNN for 28 by 28 greyscale images and 10 classes such as handwritten digits. The forward method prints each shape so you can check the 8 × 13 × 13 size the linear layer expects.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


class SimpleCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.conv1 = nn.Conv2d(in_channels=1, out_channels=8, kernel_size=3)
        self.pool = nn.MaxPool2d(kernel_size=2)
        self.activation = nn.ReLU()
        self.fc = nn.Linear(8 * 13 * 13, 10)

    def forward(self, x):
        x = self.conv1(x)
        print("after conv1:", tuple(x.shape))
        x = self.pool(self.activation(x))
        print("after pool:", tuple(x.shape))
        x = torch.flatten(x, start_dim=1)
        print("after flatten:", tuple(x.shape))
        return self.fc(x)


if __name__ == "__main__":
    model = SimpleCNN()
    images = torch.rand(4, 1, 28, 28)

    output = model(images)
    print("Output shape:", tuple(output.shape))
    print("Conv parameters:", sum(p.numel() for p in model.conv1.parameters()))
    print("Total parameters:", sum(p.numel() for p in model.parameters()))

```

```text
after conv1: (4, 8, 26, 26)
after pool: (4, 8, 13, 13)
after flatten: (4, 1352)
Output shape: (4, 10)
Conv parameters: 80
Total parameters: 13610
```

### 7.2 Code explanation

- Conv2d slides eight learnable 3 by 3 filters across the input producing eight 26 by 26 feature maps.
- MaxPool2d keeps the largest value in each 2 by 2 region so 26 by 26 becomes 13 by 13.
- torch.flatten(x, start_dim=1) keeps the batch dimension and turns 8 × 13 × 13 into 1352 numbers per image.
- The final linear layer maps those 1352 features to 10 class scores. It holds 13,530 of the 13,610 parameters while the conv layer holds only 80.

### 7.3 Best coding practices

- Compute intermediate tensor shapes carefully. Pass a dummy batch through the layers and print shapes before training.
- Use nn.AdaptiveAvgPool2d before the classifier when input sizes can vary so the linear layer always gets a fixed size.
- Start with a small number of filters and layers and grow the architecture only when needed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing Conv2d MaxPool2d and related layers as the core CNN building blocks.
- TorchVision covered in the PyTorch Ecosystem module providing well-tested pre-trained CNN architectures like ResNet.

### 8.2 Frameworks

Transfer learning workflows commonly start from a pre-trained CNN covered in TorchVision rather than training a new one entirely from scratch.

### 8.3 Tools

Visualization tools can show exactly what pattern each CNN filter has learned to detect aiding interpretability.

### 8.4 When to use each

Use a CNN specifically for image or other spatially structured data and an MLP or a sequence model for data without that same spatial arrangement.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A CNN respects an image's spatial structure unlike a flat MLP treating every pixel independently.
- It shares filter weights across the whole image using far fewer parameters than an equivalent MLP would need.

### 9.2 Drawbacks

- Designing a correct CNN architecture matching shapes at every step takes more care than a simple MLP.
- A CNN specifically suited to images does not transfer directly to unrelated data types like plain tabular data.

### 9.3 Trade-offs

A CNN trades some of an MLP's general-purpose simplicity for architecture specifically optimized to exploit spatial structure in images.

### 9.4 Common mistakes

- Miscalculating the flattened feature size before the final linear layer causing a shape mismatch error.
- Using a plain MLP on raw image pixels instead of a CNN missing out on far better performance for the same data.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a CNN as the default architecture for any image-based problem often starting from a pre-trained model rather than training from scratch.

### 10.2 Optimization techniques

Use pooling layers deliberately to control feature map size and computation as a CNN grows deeper.

### 10.3 Performance recommendations

Test intermediate tensor shapes carefully during CNN development catching a shape mismatch before it causes a confusing training error.

---

## 11. Real Company Usage

### 11.1 Reading cheques

Yann LeCun's LeNet CNN built at AT&T Bell Labs was used in the 1990s by banks in the United States to read handwritten digits on cheques. It is one of the first large scale commercial uses of a CNN.

### 11.2 ImageNet and AlexNet

In 2012 the AlexNet CNN won the ImageNet image classification challenge by a large margin. Later CNNs such as VGG and ResNet built on it and pre trained versions of these models are available in TorchVision today.

### 11.3 Medical imaging

U-Net is a CNN published in 2015 for segmenting biomedical images. U-Net style models are still widely used to outline organs tumours and cells in scans.

### 11.4 Production architecture

A typical production architecture uses a CNN often starting from a pre-trained model as the standard building block for any image-based recognition or classification task.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small CNN and pass a sample image through it tracking shape changes at each layer.

### 12.2 Step-by-step implementation

1. Define a small CNN with one convolutional layer a pooling layer and a final linear layer.
2. Create a sample image tensor and pass it through each layer individually printing shapes.
3. Confirm the final flattened shape matches what the linear layer expects.
4. Discuss what change would be needed if the input image size were doubled.

### 12.3 Production-ready approach

A production-ready approach carefully tracks tensor shapes through a CNN starts from a pre-trained model when appropriate and tests thoroughly before scaling up.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a shape mismatch between a CNN's flattened convolutional output and its first fully connected layer's expected input size.

### 13.2 Debugging techniques

When a CNN throws a shape error print the tensor shape after each convolutional and pooling layer to trace exactly where the mismatch occurs.

### 13.3 Monitoring

Monitor training and validation accuracy for a CNN watching for signs of overfitting as depth or filter count grows.

### 13.4 Logging

Log a CNN's architecture details including filter counts and sizes alongside training results for later comparison.

### 13.5 Security

CNN image classifiers can be fooled by adversarial examples. These are tiny pixel changes that a person cannot see but that flip the prediction. If a CNN makes safety or fraud decisions test it against such attacks and keep a human check for high risk cases. Images of people are also personal data so store training images with access controls.

### 13.6 Cost optimization

Starting from a pre-trained CNN covered in the PyTorch Ecosystem module often reaches good performance far more cheaply than training entirely from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- A CNN uses convolutional layers sliding filters across an image to detect visual patterns.
- It respects an image's spatial structure and shares weights using far fewer parameters than an MLP would need.
- It is the standard foundational architecture for image-based problems.

### 14.2 Important points to remember

- Track tensor shapes carefully through convolutional and pooling layers.
- Consider starting from a pre-trained CNN rather than training from scratch.
- The next lesson covers RNN basics specialized layers built for understanding sequential data.

### 14.3 Quick revision

A CNN slides small filters across an image's pixel grid detecting visual patterns while respecting its spatial structure. The next lesson covers RNN basics specialized layers built for understanding sequential data.

