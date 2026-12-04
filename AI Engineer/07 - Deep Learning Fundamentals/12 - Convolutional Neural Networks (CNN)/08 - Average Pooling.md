# Average Pooling

*AI Engineer › Deep Learning Fundamentals › Convolutional Neural Networks (CNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/average-pooling

The previous lesson covered max pooling that keeps only the strongest signal in a patch. Average pooling blends every value together instead producing a smoother summary of the same local region.

![A region of values with the average value taken as the output](../images/average-pooling/1785843393618-188781463.png)

*This is exactly what average pooling does: it smooths a region down to its average value.*

---

## 1. Introduction

### 1.1 What is it?

Average pooling summarizes each small patch of a feature map by calculating the average of all its values rather than keeping only the maximum.

For a 2 × 2 patch holding 1 and 3 and 5 and 6 the output is (1 + 3 + 5 + 6) / 4 = 3.75. Max pooling would give 6 for the same patch. Like every pooling layer it works on each channel separately and has no learnable weights.

### 1.2 Why does it exist?

Average pooling exists to provide a smoother more balanced summary of a local region useful when the overall presence of a pattern matters more than its single strongest point.

### 1.3 Why should you learn it?

Average pooling is a common alternative to max pooling and it forms the basis of global average pooling covered in a later lesson of this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Judging a team's overall performance by its average score across every game rather than only its single best game gives a more balanced sense of consistent quality. Average pooling applies this same balanced view to a small patch of feature values.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team finds max pooling sometimes reacts too strongly to a single unusually large value and wants a smoother more stable summary instead. Average pooling directly provides this smoother alternative.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without average pooling teams would lack a smoother more balanced alternative to max pooling for tasks where an overall regional summary matters more than a single peak value.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Average pooling | Summarizing a small patch of a feature map by averaging its values |
| Smoothing effect | The reduced sensitivity to any single extreme value that averaging provides |
| count_include_pad | PyTorch option that decides whether padded zeros are counted when averaging at the border |
| Global average pooling | A related technique covered in a later lesson that averages an entire feature map |

### 3.2 Fundamental principles

Average pooling takes a small patch of feature values and averages them all together. It produces a smooth balanced summary rather than keeping just one extreme value.

![A small patch of feature values being averaged together producing a smooth balanced summary](../images/average-pooling/1785765591686-736587513.png)

*This averaging step gives a genuinely different character to the resulting feature map compared to max pooling covered in the previous lesson.*

Average pooling is exactly a convolution with a fixed filter. A 2 × 2 average pool is the same as a 2 × 2 filter where every weight is 1 / 4 applied to each channel on its own with stride 2. The difference from a normal convolution layer is that these weights never change during training.

| Patch values | Max pooling | Average pooling |
|---|---|---|
| 1 3 5 6 | 6 | 3.75 |
| 0 0 0 8 | 8 | 2 |
| 4 4 4 4 | 4 | 4 |
| 9 1 1 1 | 9 | 3 |

The second row shows the main difference. When a single strong activation sits among zeros max pooling keeps it at full strength while average pooling divides it by four.

### 3.3 Important components

- The pooling window covered in an earlier lesson defining the patch examined.
- The averaging operation the specific summarization rule that defines average pooling.
- Smoothing the general effect this averaging has on the resulting feature map.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a pooling window size such as two by two.
> - Slide this window across the feature map following the stride covered in an earlier lesson.
> - At each position calculate the average of all values within the window.
> - Record this average as the output for that position producing a smaller feature map.

### 4.2 Internal processing

Internally average pooling sums the values within each window and divides by the number of values. It needs no learnable parameters just like max pooling covered in the previous lesson.

During backpropagation the gradient for each output is split equally across its window. With a 2 × 2 window every input position receives one quarter of the gradient. Max pooling instead gives the whole gradient to one position so average pooling lets every unit in the window learn.

At the border with padding PyTorch counts the padded zeros in the average by default (count_include_pad=True). Set it to False if you want edge outputs to be the average of the real values only.

### 4.3 Data flow

A feature map flows through the average pooling window at each sliding position with the averaged value from each window flowing into the smaller output feature map.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Max pooling keeps the single strongest signal in a patch while average pooling blends every signal together smoothly. These represent two different ways to summarize a patch.

![Max pooling keeping the single strongest signal average pooling blending every signal together smoothly and both representing different ways to summarize a patch](../images/average-pooling/1785765593082-688960551.png)

*Choosing between these two approaches depends on whether peak detection or overall balance matters more for the task.*

### 5.2 Component interaction

- Average pooling directly contrasts with max pooling covered in the previous lesson.
- It is the foundation for global average pooling covered in a later lesson of this module.
- Receptive field covered next describes how much of the original image any given feature value from either pooling method actually represents.

### 5.3 Scalability considerations

Average pooling scales as efficiently as max pooling requiring only a simple sum and division at each window position.

### 5.4 Where it fits in production

Average pooling is used in DenseNet transition layers and in the pooling branch of Inception modules. Its biggest use today is global average pooling at the end of almost every modern CNN.

---

## 6. Examples

### 6.1 Beginner example

This example computes average pooling by hand with plain Python and checks it against PyTorch.

```python
import torch
import torch.nn.functional as F

fm = [[1, 3, 2, 4],
      [5, 6, 1, 2],
      [1, 2, 8, 0],
      [3, 4, 1, 2]]

manual = []
for r in range(0, 4, 2):
    row = []
    for c in range(0, 4, 2):
        total = fm[r][c] + fm[r][c + 1] + fm[r + 1][c] + fm[r + 1][c + 1]
        row.append(total / 4)
    manual.append(row)

print("by hand:", manual)
print("PyTorch:", F.avg_pool2d(torch.tensor([[fm]], dtype=torch.float), 2)[0, 0].tolist())

```

```text
by hand: [[3.75, 2.25], [2.5, 2.75]]
PyTorch: [[3.75, 2.25], [2.5, 2.75]]
```

### 6.2 Intermediate example

This example shows that average pooling equals a convolution with a fixed filter of 1 / 4 values. It then compares max and average pooling on a map with one strong spike and on a noisy map.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
fm = torch.rand(1, 1, 4, 4)
uniform = torch.full((1, 1, 2, 2), 0.25)
print("avg pool equals fixed conv:", torch.allclose(F.avg_pool2d(fm, 2), F.conv2d(fm, uniform, stride=2)))

spike = torch.zeros(1, 1, 2, 2)
spike[0, 0, 0, 0] = 8.0
print("spike  max:", F.max_pool2d(spike, 2).item(), "avg:", F.avg_pool2d(spike, 2).item())

noisy = torch.tensor([[[[1.0, 1.2], [0.9, 7.0]]]])
print("noisy  max:", F.max_pool2d(noisy, 2).item(), "avg:", round(F.avg_pool2d(noisy, 2).item(), 3))

```

```text
avg pool equals fixed conv: True
spike  max: 8.0 avg: 2.0
noisy  max: 7.0 avg: 2.525
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DenseNet uses a 2 × 2 average pooling layer with stride 2 in every transition layer between its dense blocks to halve height and width. The ResNet-D tweak from the Bag of Tricks paper by Amazon researchers puts a 2 × 2 average pool in the shortcut path so that the downsampling shortcut no longer ignores three quarters of its input.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying average pooling with PyTorch. It also shows the effect of count_include_pad when padding is used.

```python
import torch
import torch.nn as nn

feature_map = torch.tensor([[[[1.0, 3.0, 2.0, 4.0],
                               [5.0, 6.0, 1.0, 2.0],
                               [1.0, 2.0, 8.0, 0.0],
                               [3.0, 4.0, 1.0, 2.0]]]])

avg_pool = nn.AvgPool2d(kernel_size=2)
output = avg_pool(feature_map)

print("Output after average pooling:")
print(output)

ones = torch.ones(1, 1, 3, 3)
with_pad = nn.AvgPool2d(3, stride=1, padding=1)
without_pad = nn.AvgPool2d(3, stride=1, padding=1, count_include_pad=False)
print("corner with padded zeros counted:", round(with_pad(ones)[0, 0, 0, 0].item(), 4))
print("corner with padding ignored:", without_pad(ones)[0, 0, 0, 0].item())

```

```text
Output after average pooling:
tensor([[[[3.7500, 2.2500],
          [2.5000, 2.7500]]]])
corner with padded zeros counted: 0.4444
corner with padding ignored: 1.0
```

### 7.2 Code explanation

- nn.AvgPool2d with kernel_size=2 divides the 4 × 4 feature map into four 2 × 2 patches.
- Each output is the mean of its patch. The top left patch gives (1 + 3 + 5 + 6) / 4 = 3.75 and the bottom right gives (8 + 0 + 1 + 2) / 4 = 2.75.
- On a map of all ones the corner window with padding 1 has 4 real ones and 5 padded zeros. Counting the zeros gives 4 / 9 = 0.4444 while count_include_pad=False gives 1.0.

### 7.3 Best coding practices

- Use average pooling when a smooth balanced summary of a region is preferred over the sharper signal from max pooling.
- Compare both pooling methods empirically on validation performance when unsure which suits the task better.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.AvgPool2d with kernel_size and stride and padding and ceil_mode and count_include_pad plus nn.AdaptiveAvgPool2d.
- TensorFlow and Keras providing AveragePooling2D and GlobalAveragePooling2D.

### 8.2 Frameworks

Every major deep learning framework provides a standard efficient average pooling layer implementation.

### 8.3 Tools

Plotting the outputs of max pooling and average pooling side by side with matplotlib imshow makes the difference clear. Average pooled maps look softer and their bright spots are dimmer.

### 8.4 When to use each

Use average pooling for smoother more balanced summaries and max pooling covered in the previous lesson for sharper pattern detection.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a smooth balanced summary less sensitive to any single extreme value.
- Simple fast and requires no learnable parameters.

### 9.2 Drawbacks

- Can dilute a strong important signal by averaging it with weaker nearby values.
- In small classification CNNs between convolution layers max pooling often gives slightly better accuracy for detecting whether a pattern is present.

### 9.3 Trade-offs

Average pooling trades away the sharp peak-preserving behavior of max pooling for a smoother more stable summary a trade-off that suits some tasks better than others.

### 9.4 Common mistakes

- Defaulting to average pooling between early convolution layers in a classifier without testing max pooling.
- Forgetting that count_include_pad=True makes border outputs smaller whenever padding is used.
- Not comparing both pooling methods empirically before settling on one.

---

## 10. Best Practices

### 10.1 Industry standards

Classic CNNs use max pooling between convolution blocks and average pooling at the end. Global average pooling before the final classifier is now standard in ResNet and EfficientNet and ConvNeXt.

### 10.2 Optimization techniques

Try both max and average pooling during architecture experimentation comparing validation performance to decide which fits the task better.

### 10.3 Performance recommendations

Consider global average pooling covered in a later lesson as a specific powerful application of the averaging idea near the end of a network.

---

## 11. Real Company Usage

### 11.1 LeNet-5

LeNet-5 (1998) used subsampling layers that average each 2 × 2 block and then apply a trainable scale and bias. It is the ancestor of average pooling.

### 11.2 GoogLeNet and Inception

GoogLeNet from Google (2014) replaced large fully connected layers with an average pool over the final 7 × 7 map. Later Inception versions also use 3 × 3 average pooling as one branch inside their modules.

### 11.3 DenseNet

DenseNet (2017) uses 2 × 2 average pooling with stride 2 in its transition layers between dense blocks.

### 11.4 ResNet-D from Amazon researchers

The Bag of Tricks paper (He and others 2019 at Amazon Web Services) improved ResNet by adding a 2 × 2 average pool before the 1 × 1 convolution in downsampling shortcuts. This gave a small accuracy gain at almost no cost.

### 11.5 Anti-aliased CNNs

Zhang (2019 at Adobe Research) showed that a small blur filter which is a weighted average applied before striding makes CNNs more stable when the input shifts by a pixel.

### 11.6 Production architecture

In production average pooling appears mostly as global average pooling at the end of the backbone and as a cheap downsampling step in DenseNet style transitions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a small convolutional network using max pooling against one using average pooling on the same classification task.

### 12.2 Step-by-step implementation

1. Build a small convolutional network with max pooling layers.
2. Build an identical network swapping in average pooling instead.
3. Train both on the same classification dataset.
4. Compare their validation accuracy and discuss which pooling method performed better.

Here is a starter on a small synthetic task where each image holds one short bright line that is either vertical or horizontal. Swap in MNIST or CIFAR-10 from torchvision for a real comparison.

```python
import torch
import torch.nn as nn

def make_data(n, seed):
    g = torch.Generator().manual_seed(seed)
    x = torch.rand(n, 1, 16, 16, generator=g) * 0.2
    y = torch.randint(0, 2, (n,), generator=g)
    for i in range(n):
        r, c = torch.randint(2, 11, (2,), generator=g).tolist()
        if y[i] == 0:
            x[i, 0, r:r + 4, c] = 1.0
        else:
            x[i, 0, r, c:c + 4] = 1.0
    return x, y

def build(pool):
    return nn.Sequential(
        nn.Conv2d(1, 8, 3, padding=1), nn.ReLU(), pool(2),
        nn.Conv2d(8, 16, 3, padding=1), nn.ReLU(), pool(2),
        nn.Flatten(), nn.Linear(16 * 4 * 4, 2),
    )

train_x, train_y = make_data(400, 1)
val_x, val_y = make_data(200, 2)

for pool in (nn.MaxPool2d, nn.AvgPool2d):
    torch.manual_seed(0)
    model = build(pool)
    opt = torch.optim.Adam(model.parameters(), lr=0.01)
    for step in range(40):
        opt.zero_grad()
        loss = nn.functional.cross_entropy(model(train_x), train_y)
        loss.backward()
        opt.step()
    with torch.no_grad():
        acc = (model(val_x).argmax(1) == val_y).float().mean().item()
    print(f"{pool.__name__}: validation accuracy {acc:.2f}")

```

```text
MaxPool2d: validation accuracy 1.00
AvgPool2d: validation accuracy 1.00
```

Both versions reach full accuracy on this easy task. That itself is a useful lesson: the pooling choice rarely matters on simple data. Run the same comparison on CIFAR-10 to see a real gap.

### 12.3 Production-ready approach

A production-ready approach compares both pooling methods empirically defaulting to max pooling unless average pooling shows a clear advantage for the task.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing average pooling for a classification task without testing whether max pooling would perform better.

### 13.2 Debugging techniques

If a model seems to lose important signal strength consider whether average pooling is diluting a strong sparse activation that max pooling would have preserved.

### 13.3 Monitoring

Monitor validation performance when switching between pooling methods to confirm the choice benefits the specific task.

### 13.4 Logging

Log which pooling method was used at each layer alongside overall model performance.

### 13.5 Security

Average pooling has no security role of its own. Because it spreads each output over many inputs it is slightly less sensitive to a single changed pixel than max pooling but it does not make a model robust to adversarial inputs.

### 13.6 Cost optimization

Average pooling reduces feature map size cheaply similar to max pooling lowering computational cost in subsequent layers.

---

## 14. Summary

### 14.1 Key takeaways

- Average pooling summarizes a small patch by averaging its values producing a smooth result.
- It contrasts with max pooling that keeps only the strongest value.
- It forms the basis of global average pooling covered in a later lesson.

### 14.2 Important points to remember

- Average pooling can dilute a strong sparse signal by blending it with weaker nearby values.
- Max pooling often works better between convolution layers for detecting whether a pattern is present.
- The next lesson covers receptive field describing how much of the original image a given feature value represents.

### 14.3 Quick revision

Average pooling blends every value in a patch into a smooth summary contrasting with the peak-preserving behavior of max pooling. The next lesson covers receptive field that describes how large an area of the original image any given feature value from either pooling method actually represents.

