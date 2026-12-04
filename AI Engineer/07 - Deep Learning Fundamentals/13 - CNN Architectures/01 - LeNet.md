# LeNet

*AI Engineer › Deep Learning Fundamentals › CNN Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/lenet

The previous module covered the individual building blocks of convolutional networks convolution pooling and more. This module covers complete real architectures built from those blocks starting with LeNet one of the earliest successful examples.

![A small image passed through a few convolution and pooling layers an early success on digit recognition as in LeNet](../images/lenet/1785843453533-984867195.png)

*This is exactly what LeNet was: one of the first CNNs to succeed using just a few convolution and pooling layers for digit recognition.*

---

## 1. Introduction

### 1.1 What is it?

LeNet is a family of early convolutional neural networks built by Yann LeCun and colleagues at AT&T Bell Labs for reading handwritten digits. The first version (1989) read US postal zip codes. The best known version LeNet-5 was described in the 1998 paper Gradient-Based Learning Applied to Document Recognition by LeCun Bottou Bengio and Haffner.

LeNet-5 takes a 32 × 32 greyscale image and has about 60,000 parameters. Its layers are usually named C1 S2 C3 S4 C5 F6 and output where C means convolution S means subsampling (pooling) and F means fully connected.

### 1.2 Why does it exist?

LeNet exists because researchers needed a practical way to recognise handwritten characters without hand designing features. It proved that convolution and pooling (covered in the previous module) trained end to end with backpropagation could learn those features directly from pixels.

### 1.3 Why should you learn it?

LeNet is historically important as one of the first architectures to demonstrate the power of convolutional networks and its simple structure makes it an excellent starting point for understanding how full architectures are built.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Automated check processing at banks needed to reliably read handwritten numbers on paper checks a task well suited to LeNet's original design for digit recognition. LeNet was one of the very first systems to make this kind of automated reading practical.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Banks and postal services needed a reliable automated way to read handwritten digits on checks and mail. LeNet provided one of the first practical solutions to this exact problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without LeNet's early success the broader adoption of convolutional networks for computer vision might have taken much longer to gain traction.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| LeNet-5 | The 1998 seven layer CNN for digit recognition with about 60,000 parameters |
| Architecture | The specific arrangement and configuration of layers in a network |
| Subsampling layer | LeNet's name for pooling: an average over a 2 × 2 window followed in the original by a trainable scale and bias |
| C1 S2 C3 S4 C5 F6 | The paper's layer names: convolution subsampling convolution subsampling convolution fully connected |
| Handwritten digit recognition | The original task LeNet was designed to solve and the task behind the MNIST dataset |

### 3.2 Fundamental principles

LeNet alternates convolution and pooling layers covered in the previous module to extract features from an image then uses fully connected layers covered in an earlier module to make a final classification decision.

![Convolution and pooling repeated twice followed by flattening covered earlier and then a few fully connected layers for classification](../images/lenet/1785766270136-809656151.png)

*This simple repeating structure became a template that many later architectures covered in upcoming lessons would build upon and expand.*

### 3.3 Important components

- Convolutional layers covered in the previous module extracting local visual features.
- Pooling layers covered in the previous module reducing spatial size between convolutions.
- Fully connected layers covered in an earlier module producing the final classification.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass the input image through a convolution layer to extract initial features.
> - Apply pooling to reduce spatial size covered in the previous module.
> - Repeat convolution and pooling once more to extract higher-level features.
> - Flatten the result and pass it through fully connected layers to produce the final classification.

### 4.2 Internal processing

Internally each convolution layer learns filters that detect increasingly complex patterns: strokes and edges in C1 then combinations of strokes in C3. The table below gives the exact shapes of LeNet-5 for a 32 × 32 input.

| Layer | Operation | Output shape | Parameters |
|---|---|---|---|
| Input | Greyscale image | 1 × 32 × 32 | 0 |
| C1 | 6 filters 5 × 5 | 6 × 28 × 28 | 156 |
| S2 | 2 × 2 subsampling | 6 × 14 × 14 | 0 (12 in the original) |
| C3 | 16 filters 5 × 5 | 16 × 10 × 10 | 2,416 (1,516 in the original) |
| S4 | 2 × 2 subsampling | 16 × 5 × 5 | 0 (32 in the original) |
| C5 | 120 filters 5 × 5 | 120 × 1 × 1 | 48,120 |
| F6 | Fully connected | 84 | 10,164 |
| Output | 10 classes | 10 | 850 (840 RBF weights in the original) |

The original paper differs from most modern re-implementations in four ways. It used a scaled tanh activation instead of ReLU. Its subsampling layers had a trainable weight and bias. C3 connected each of its 16 maps to only some of the 6 S2 maps to save computation and break symmetry. The output layer used Euclidean RBF units instead of a plain linear layer with softmax.

### 4.3 Data flow

An input image flows through alternating convolution and pooling layers then through flattening and fully connected layers producing a final class prediction.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

LeNet proved that convolution and pooling could work together effectively for recognition tasks paving the way for later larger architectures like AlexNet VGG and beyond covered in upcoming lessons.

![LeNet proving convolution and pooling could work together for recognition and later architectures like AlexNet VGG and beyond building on this foundation](../images/lenet/1785766271566-616969159.png)

*This historical role as a proof of concept is exactly why LeNet remains an important starting point for learning about CNN architectures.*

### 5.2 Component interaction

- LeNet directly combines convolution pooling and fully connected layers all covered in earlier modules.
- It established the alternating convolution and pooling pattern that later architectures covered in upcoming lessons would scale up significantly.
- Its simplicity makes it a common first architecture taught before moving to more modern designs.

### 5.3 Scalability considerations

LeNet is small and computationally light by modern standards. It trains in seconds on a laptop CPU. It lacks the capacity for natural photos with many classes though and its fixed 32 × 32 input and flatten based classifier do not adapt to other image sizes.

### 5.4 Where it fits in production

LeNet-style architectures are still sometimes used for simple resource-constrained tasks such as reading digits on meters or recognising a small set of symbols on a microcontroller. For most real tasks teams start from a pre-trained modern network instead.

---

## 6. Examples

### 6.1 Beginner example

A LeNet-5 style network in the classic form with tanh and average pooling. We pass a random 32 × 32 image through it and print the shape after each layer. Notice how C5 is a 5 × 5 convolution on a 5 × 5 map so its output is 120 × 1 × 1 which acts like a fully connected layer.

```python
import torch
import torch.nn as nn

lenet5 = nn.Sequential(
    nn.Conv2d(1, 6, kernel_size=5),
    nn.Tanh(),
    nn.AvgPool2d(2),
    nn.Conv2d(6, 16, kernel_size=5),
    nn.Tanh(),
    nn.AvgPool2d(2),
    nn.Conv2d(16, 120, kernel_size=5),
    nn.Tanh(),
    nn.Flatten(),
    nn.Linear(120, 84),
    nn.Tanh(),
    nn.Linear(84, 10),
)

x = torch.rand(1, 1, 32, 32)
print(f"{'input':<10} {tuple(x.shape)}")
for layer in lenet5:
    x = layer(x)
    if not isinstance(layer, nn.Tanh):
        print(f"{type(layer).__name__:<10} {tuple(x.shape)}")

print("Parameters:", f"{sum(p.numel() for p in lenet5.parameters()):,}")
```

```text
input      (1, 1, 32, 32)
Conv2d     (1, 6, 28, 28)
AvgPool2d  (1, 6, 14, 14)
Conv2d     (1, 16, 10, 10)
AvgPool2d  (1, 16, 5, 5)
Conv2d     (1, 120, 1, 1)
Flatten    (1, 120)
Linear     (1, 84)
Linear     (1, 10)
Parameters: 61,706
```

### 6.2 Intermediate example

We train the classic tanh and average pooling version and a modern ReLU and max pooling version on scikit-learn's built in handwritten digits dataset (1,797 images of size 8 × 8 upscaled to 32 × 32 so no download is needed) and compare test accuracy.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

torch.manual_seed(0)

digits = load_digits()
images = torch.tensor(digits.images, dtype=torch.float32).unsqueeze(1) / 16.0
images = F.interpolate(images, size=(32, 32), mode="bilinear", align_corners=False)
labels = torch.tensor(digits.target)
x_train, x_test, y_train, y_test = train_test_split(
    images, labels, test_size=0.25, random_state=0, stratify=labels
)


def make_lenet(activation, pool):
    return nn.Sequential(
        nn.Conv2d(1, 6, 5), activation(), pool(2),
        nn.Conv2d(6, 16, 5), activation(), pool(2),
        nn.Flatten(),
        nn.Linear(16 * 5 * 5, 120), activation(),
        nn.Linear(120, 84), activation(),
        nn.Linear(84, 10),
    )


def train_and_test(model, epochs=15):
    optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
    for _ in range(epochs):
        model.train()
        order = torch.randperm(len(x_train))
        for start in range(0, len(order), 64):
            idx = order[start:start + 64]
            optimizer.zero_grad()
            loss = F.cross_entropy(model(x_train[idx]), y_train[idx])
            loss.backward()
            optimizer.step()
    model.eval()
    with torch.no_grad():
        return (model(x_test).argmax(1) == y_test).float().mean().item()


for name, act, pool in [("Classic (tanh + avg pool)", nn.Tanh, nn.AvgPool2d),
                        ("Modern (ReLU + max pool)", nn.ReLU, nn.MaxPool2d)]:
    torch.manual_seed(0)
    model = make_lenet(act, pool)
    acc = train_and_test(model)
    params = sum(p.numel() for p in model.parameters())
    print(f"{name}: test accuracy {acc:.3f}, parameters {params:,}")
```

```text
Classic (tanh + avg pool): test accuracy 0.969, parameters 61,706
Modern (ReLU + max pool): test accuracy 0.962, parameters 61,706
```

Both versions reach about 96 to 97 percent and have exactly the same parameter count. On a small shallow network the choice of activation and pooling barely matters. ReLU and max pooling start to matter in the deeper networks you will meet next starting with AlexNet. Your numbers may differ slightly on another machine or PyTorch version.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the 1990s LeNet based systems developed at AT&T Bell Labs and deployed by NCR read the amounts on bank cheques. By the late 1990s these systems were reported to be reading more than 10 percent of all cheques written in the United States.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the modern LeNet variant used in many tutorials. It accepts 28 × 28 MNIST images by adding padding=2 to the first convolution which gives the same 28 × 28 map as the original 32 × 32 input without padding. It also swaps tanh for ReLU and average pooling for max pooling.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


class LeNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.features = nn.Sequential(
            nn.Conv2d(1, 6, kernel_size=5, padding=2),
            nn.ReLU(),
            nn.MaxPool2d(2),
            nn.Conv2d(6, 16, kernel_size=5),
            nn.ReLU(),
            nn.MaxPool2d(2),
        )
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Linear(16 * 5 * 5, 120),
            nn.ReLU(),
            nn.Linear(120, 84),
            nn.ReLU(),
            nn.Linear(84, 10),
        )

    def forward(self, x):
        x = self.features(x)
        return self.classifier(x)


model = LeNet()
image = torch.rand(1, 1, 28, 28)
print("After features:", tuple(model.features(image).shape))
output = model(image)
print("Output shape:", tuple(output.shape))
print("Parameters:", f"{sum(p.numel() for p in model.parameters()):,}")
```

```text
After features: (1, 16, 5, 5)
Output shape: (1, 10)
Parameters: 61,706
```

### 7.2 Code explanation

- features contains the alternating convolution and pooling layers that extract visual patterns. Its output is 16 × 5 × 5 = 400 numbers per image.
- classifier flattens those 400 numbers and passes them through fully connected layers of size 120 84 and 10. The Linear(400, 120) layer plays the role of LeNet-5's C5 layer.
- The total of 61,706 parameters matches the classic version because only the activation and pooling type changed.

### 7.3 Best coding practices

- Use LeNet as a simple educational starting point before moving to more capable modern architectures.
- Understand the flow from convolution through pooling to fully connected layers since this pattern recurs throughout later architectures.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow both easily support a from-scratch LeNet implementation using standard layers. Neither ships a pre-trained LeNet because it is so quick to train.
- torchvision.datasets.MNIST and tf.keras.datasets.mnist download the MNIST digits that LeNet is usually trained on. scikit-learn's load_digits is a smaller dataset bundled with the library.

### 8.2 Frameworks

Most deep learning frameworks make it straightforward to implement LeNet from basic building blocks since it uses only standard layer types.

### 8.3 Tools

Architecture visualization tools can display LeNet's simple layered structure clearly useful for teaching purposes.

### 8.4 When to use each

Use LeNet for learning purposes or genuinely simple tasks. Use more modern architectures covered in upcoming lessons for real-world production tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple small and fast to train making it accessible for learning purposes.
- Historically important as one of the first successful convolutional architectures.

### 9.2 Drawbacks

- Too small and limited for natural photos with many classes and complex backgrounds.
- Lacks later techniques such as ReLU dropout batch normalization and data augmentation that made deeper networks trainable.

### 9.3 Trade-offs

LeNet's simplicity makes it easy to understand and fast to train but this same simplicity limits its capacity for the complex tasks that later architectures covered in upcoming lessons were designed to handle.

### 9.4 Common mistakes

- Attempting to use LeNet directly for complex modern computer vision tasks it was never designed for.
- Feeding a 28 × 28 image into the original unpadded LeNet-5 and getting a shape error at the first Linear layer.
- Calling every small CNN LeNet. Strictly LeNet-5 has the C1 to F6 layer pattern described above.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice treats LeNet primarily as an educational and historical reference rather than a production-ready architecture today.

### 10.2 Optimization techniques

Study LeNet's structure to build intuition before moving to the more complex architectures covered in the rest of this module.

### 10.3 Performance recommendations

Reserve LeNet-style architectures for genuinely simple tasks using more capable modern architectures otherwise.

---

## 11. Real Company Usage

### 11.1 Zip code reading (1989)

LeCun and colleagues at AT&T Bell Labs published Backpropagation Applied to Handwritten Zip Code Recognition in 1989. It trained a small convolutional network on digits from US Postal Service envelopes and is the direct ancestor of LeNet-5.

### 11.2 Cheque reading at banks

A LeNet-5 based cheque reading system was deployed commercially by NCR in the 1990s. The 1998 paper describes it and reports that it was processing several million cheques per day.

### 11.3 MNIST

LeCun Cortes and Burges released the MNIST dataset of 70,000 handwritten digits alongside this work. It became the standard first benchmark for neural networks and is still the usual dataset for teaching LeNet.

### 11.4 Production architecture

LeNet itself is rarely used directly in modern production but its foundational design principles echo throughout every architecture covered in this module.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and train a LeNet-style architecture on a handwritten digit dataset evaluating its accuracy.

### 12.2 Step-by-step implementation

1. Implement a LeNet-style architecture using standard convolution pooling and fully connected layers.
2. Train it on a handwritten digit dataset.
3. Evaluate its accuracy on a held-out test set.
4. Discuss what modern improvements covered in upcoming lessons might improve its performance further.

### 12.3 Production-ready approach

A production-ready approach uses LeNet primarily for learning moving to more modern architectures covered in upcoming lessons for real production tasks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is miscalculating the flattened size between the convolutional and fully connected layers. With a 28 × 28 input and no padding the features end at 16 × 4 × 4 = 256 not 16 × 5 × 5 = 400 and Linear(400, 120) raises a shape mismatch error.

### 13.2 Debugging techniques

If a shape error occurs when building LeNet carefully recalculate feature map sizes through each convolution and pooling layer.

### 13.3 Monitoring

Monitor training and validation accuracy to confirm the architecture learns as expected on its intended simple task.

### 13.4 Logging

Log architecture configuration and training results when experimenting with LeNet variants for educational purposes.

### 13.5 Security

There are no special security concerns unique to LeNet.

### 13.6 Cost optimization

LeNet's small size makes it extremely cheap to train and run ideal for learning and experimentation without significant compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- LeNet is one of the earliest successful convolutional neural network architectures.
- It alternates convolution and pooling before finishing with fully connected layers.
- It proved convolutional networks could work well for recognition tasks.

### 14.2 Important points to remember

- LeNet is small and simple best suited for learning rather than modern production tasks.
- Its structure inspired the many larger architectures covered throughout this module.
- The next lesson covers AlexNet a much larger architecture that proved deep learning could scale.

### 14.3 Quick revision

LeNet is one of the earliest convolutional architectures alternating convolution and pooling before fully connected layers proving this approach could work for recognition tasks. The next lesson covers AlexNet a much larger architecture that proved deep learning could scale to far more complex problems.

