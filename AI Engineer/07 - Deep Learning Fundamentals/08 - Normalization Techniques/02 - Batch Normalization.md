# Batch Normalization

*AI Engineer › Deep Learning Fundamentals › Normalization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/batch-normalization

The previous lesson covered feature scaling applied once to raw inputs before training. Batch normalization applies a related idea continuously inside the network normalizing activations at every layer during training.

![Activations across a mini batch normalized using batch mean and variance stabilizing training](../images/batch-normalization/1785843192762-645369931.png)

*This is exactly what batch normalization does: it normalizes activations using statistics computed across the current batch.*

---

## 1. Introduction

### 1.1 What is it?

Batch normalization normalizes the activations of a layer using the mean and variance calculated from the current mini-batch then applies a learnable scale and shift.

### 1.2 Why does it exist?

The 2015 paper by Sergey Ioffe and Christian Szegedy at Google introduced batch normalization to reduce internal covariate shift. This is the idea that the distribution of activations at a layer keeps changing as earlier layers update during training and that this slows learning. Later research such as Santurkar and colleagues in 2018 showed that the speed up comes mainly from a smoother and more predictable loss surface rather than from removing that shift. Both views agree on the practical result. Training becomes faster and more stable.

### 1.3 Why should you learn it?

Batch normalization is one of the most widely used techniques in deep learning enabling faster training and allowing much deeper networks to train successfully.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A relay race where each runner constantly changes their starting position makes it hard for the next runner to prepare properly. Keeping each runner's starting position steady makes handoffs smoother. Batch normalization keeps each layer's input distribution steady in this same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a very deep network finds training is slow and requires a very small carefully tuned learning rate to avoid instability. Batch normalization directly addresses this by keeping layer inputs on a stable predictable scale.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without batch normalization deep networks are harder to train often requiring careful initialization and small learning rates just to remain stable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch normalization | Normalizing layer activations using the current mini-batch's mean and variance |
| Internal covariate shift | Layer input distributions changing during training as earlier layers update |
| Gamma (scale) and beta (shift) | Learnable parameters per feature that let the network undo normalization if needed |
| Epsilon | A tiny constant such as 0.00001 added to the variance so we never divide by zero |
| Running statistics | Moving averages of the batch mean and variance kept for use at inference time |
| Momentum | How fast the running statistics move towards each new batch. PyTorch uses 0.1 by default |

### 3.2 Fundamental principles

As earlier layers update during training the distribution of activations reaching later layers keeps shifting. The original paper called this internal covariate shift and argued that it makes training slower and less stable. Whatever the exact reason the fix is simple. Batch normalization forces each feature to have zero mean and unit variance within a batch and then lets the network pick its own preferred mean and spread through gamma and beta.

![Earlier layers keep changing during training later layers see a constantly shifting input distribution and this slows down and destabilizes training](../images/batch-normalization/1785763193213-347424905.png)

*This chain of events is exactly what batch normalization interrupts by keeping activation distributions steady.*

### 3.3 Important components

- Batch mean and variance calculated fresh from each mini-batch during training.
- The learnable scale and shift parameters letting the network adjust the normalized output as needed.
- Running statistics tracked during training and used instead of batch statistics at inference time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the mean and variance of the activations across the current mini-batch.
> - Normalize the activations using this mean and variance.
> - Apply a learnable scale and shift to the normalized values.
> - At inference time use running statistics tracked during training instead of a single batch's statistics.

### 4.2 Internal processing

For every feature the layer computes the batch mean and batch variance. It subtracts the mean and divides by the square root of the variance plus epsilon. It then multiplies by gamma and adds beta. Gamma starts at 1 and beta starts at 0 and both are trained by backpropagation just like any other weight.

> 💡 **The formula**
> 
> x_hat = (x - batch_mean) / sqrt(batch_variance + epsilon)
> 
> y = gamma * x_hat + beta
> 
> During training PyTorch also updates running_mean = 0.9 * running_mean + 0.1 * batch_mean and does the same for the variance. At inference these running values replace the batch values.

Which values count as one feature depends on the layer. For a fully connected layer with input shape batch by features BatchNorm1d computes one mean per feature across the batch. For images with shape batch by channels by height by width BatchNorm2d computes one mean per channel across the batch and every pixel position. So a layer with 64 channels learns only 64 gammas and 64 betas.

### 4.3 Data flow

Activations flow through the normalization step at every forward pass using the current batch's statistics during training and running statistics during inference.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Batch normalization takes a mini-batch of activations normalizes them using that batch's mean and variance then scales and shifts the result with learnable parameters.

![A mini-batch of activations being normalized using that batch's mean and variance then scaled and shifted with learnable parameters](../images/batch-normalization/1785763194607-113315300.png)

*This scale and shift step is important since it lets the network recover its original representational power if normalization alone is too restrictive.*

### 5.2 Component interaction

- Batch normalization extends the feature scaling idea covered in the previous lesson into the middle of a network.
- Layer normalization covered next normalizes across a different dimension avoiding batch normalization's dependence on batch size.
- It interacts closely with weight initialization covered in an earlier module often reducing sensitivity to the exact initialization scheme used.

### 5.3 Scalability considerations

Batch normalization's effectiveness depends somewhat on batch size since very small batches produce noisy mean and variance estimates.

### 5.4 Where it fits in production

Batch normalization is widely used in production convolutional neural network architectures particularly in computer vision.

---

## 6. Examples

### 6.1 Beginner example

Take a batch of four samples with two features on very different scales. Compute the batch mean and variance by hand and check that nn.BatchNorm1d gives the same normalized values.

```python
import torch
import torch.nn as nn

x = torch.tensor([[1.0, 50.0],
                  [2.0, 60.0],
                  [3.0, 70.0],
                  [6.0, 20.0]])

mean = x.mean(dim=0)
var = x.var(dim=0, unbiased=False)
eps = 1e-5
x_hat = (x - mean) / torch.sqrt(var + eps)

bn = nn.BatchNorm1d(2)
bn.train()
y = bn(x)

print("batch mean:", mean.tolist())
print("batch variance:", var.tolist())
print("manual matches PyTorch:", torch.allclose(x_hat, y, atol=1e-5))
print("output mean per feature:", y.mean(dim=0).detach().round(decimals=4).tolist())
print("running_mean after one batch:", [round(v, 4) for v in bn.running_mean.tolist()])
```

Output:

```python
batch mean: [3.0, 50.0]
batch variance: [3.5, 350.0]
manual matches PyTorch: True
output mean per feature: [0.0, 0.0]
running_mean after one batch: [0.3, 5.0]
```

Two details are worth noticing. The variance used for normalization is the biased one that divides by the batch size. The running mean moved only 10 percent of the way from 0 towards the batch mean because the default momentum is 0.1.

### 6.2 Intermediate example

Train an eight layer network with sigmoid activations twice on the same synthetic data. The only difference is batch normalization after each hidden linear layer. Notice bias=False when batch normalization follows a linear layer since beta already provides the shift.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(2048, 20)
y = (X[:, :5].sum(dim=1, keepdim=True) > 0).float()

def make_net(use_bn):
    layers = []
    width_in = 20
    for _ in range(8):
        layers.append(nn.Linear(width_in, 64, bias=not use_bn))
        if use_bn:
            layers.append(nn.BatchNorm1d(64))
        layers.append(nn.Sigmoid())
        width_in = 64
    layers.append(nn.Linear(64, 1))
    return nn.Sequential(*layers)

def train(use_bn):
    torch.manual_seed(1)
    net = make_net(use_bn)
    opt = torch.optim.SGD(net.parameters(), lr=0.5)
    loss_fn = nn.BCEWithLogitsLoss()
    for epoch in range(5):
        perm = torch.randperm(len(X))
        for i in range(0, len(X), 64):
            idx = perm[i:i + 64]
            loss = loss_fn(net(X[idx]), y[idx])
            opt.zero_grad()
            loss.backward()
            opt.step()
    net.eval()
    with torch.no_grad():
        acc = ((net(X) > 0).float() == y).float().mean().item()
    return loss.item(), acc

for use_bn in [False, True]:
    loss, acc = train(use_bn)
    print(f"batch norm={use_bn}: final batch loss {loss:.3f} accuracy {acc:.3f}")
```

Output:

```python
batch norm=False: final batch loss 0.704 accuracy 0.502
batch norm=True: final batch loss 0.136 accuracy 0.977
```

Without normalization the deep sigmoid stack barely learns in five epochs and stays at chance level. With batch normalization the same learning rate trains the network to about 98 percent accuracy. The exact numbers depend on the random seed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ResNet from Microsoft Research in 2015 places a batch normalization layer after every convolution. This is a big reason networks with 50 and 152 layers could be trained at all. The torchvision ResNet models that many Indian startups fine tune for product image tagging still follow this same pattern.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using batch normalization with PyTorch.

```python
import torch
import torch.nn as nn

model = nn.Sequential(
    nn.Linear(100, 64),
    nn.BatchNorm1d(64),
    nn.ReLU(),
    nn.Linear(64, 1)
)

X = torch.rand(32, 100)

model.train()
train_output = model(X)

model.eval()
eval_output = model(X)

print("Batch normalization behaves differently in train versus eval mode:", not torch.allclose(train_output, eval_output))
```

### 7.2 Code explanation

- nn.BatchNorm1d(64) normalizes each of the 64 features using batch statistics during training and running statistics during evaluation.
- model.train() and model.eval() switch between these two modes similar to dropout covered in the previous module.
- The final line prints True because one training batch has moved the running statistics only a little so eval mode normalizes with different numbers than train mode.

### 7.3 Best coding practices

- Always call model.eval() before evaluation or inference so batch normalization uses running statistics rather than batch statistics.
- Use a reasonably large batch size when using batch normalization since small batches produce noisy statistics.
- Set bias=False on a linear or convolutional layer that feeds straight into batch normalization since the mean subtraction cancels the bias and beta does the same job.
- Training mode needs more than one value per feature. A batch of size 1 into BatchNorm1d raises an error so drop or merge a final batch of one sample.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing BatchNorm1d BatchNorm2d and BatchNorm3d for different data shapes plus SyncBatchNorm for multi GPU training.
- TensorFlow and Keras providing a BatchNormalization layer with the same core behavior. Keras uses momentum 0.99 which means the same thing as PyTorch momentum 0.01.

### 8.2 Frameworks

Every major deep learning framework provides batch normalization as a standard easily configurable layer type.

### 8.3 Tools

Training visualization tools can plot activation statistics across layers to confirm batch normalization is keeping them stable.

### 8.4 When to use each

Use batch normalization in convolutional networks with reasonably large batch sizes. Consider layer normalization covered next when batch sizes are small or variable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Speeds up training and allows higher learning rates to be used safely.
- Reduces sensitivity to weight initialization covered in an earlier module.

### 9.2 Drawbacks

- Performance depends on batch size working poorly with very small batches.
- Behaves differently between training and inference requiring careful mode switching.

### 9.3 Trade-offs

Batch normalization trades some sensitivity to batch size for significantly faster more stable training in networks with reasonably large batches.

### 9.4 Common mistakes

- Forgetting to switch to evaluation mode before testing causing batch normalization to use current batch statistics instead of running statistics.
- Using very small batch sizes that produce unreliable batch statistics.

---

## 10. Best Practices

### 10.1 Industry standards

The original paper and ResNet place batch normalization after a linear or convolutional layer and before the activation function. Some later architectures put it after the activation and both work in practice. Pick one placement and use it consistently.

### 10.2 Optimization techniques

Use a reasonably large batch size and consider layer normalization instead if batch size must be small.

### 10.3 Performance recommendations

Combine batch normalization with a higher learning rate than would otherwise be safe since it helps stabilize training at that faster pace.

---

## 11. Real Company Usage

### 11.1 Google

Batch normalization was invented at Google by Sergey Ioffe and Christian Szegedy in 2015 and was used in the Inception v2 and v3 image models.

### 11.2 Microsoft

ResNet from Microsoft Research uses batch normalization after every convolution and won the ImageNet competition in 2015.

### 11.3 Meta

Meta's open source Detectron2 library for object detection uses frozen batch normalization in its backbones when fine tuning on small batches. This keeps the pretrained running statistics fixed instead of estimating them from tiny batches.

### 11.4 OpenAI

OpenAI's GPT language models use layer normalization rather than batch normalization. This is a useful reminder that transformers avoid batch statistics and the next lesson explains why.

### 11.5 Production architecture

Batch normalization remains a standard component of convolutional backbones such as ResNet and EfficientNet. Any team that fine tunes one of these models inherits its batch normalization layers and must manage train and eval mode correctly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a deep network with and without batch normalization and compare training speed and stability.

### 12.2 Step-by-step implementation

1. Build a moderately deep fully connected network.
2. Train it without batch normalization and record the loss curve.
3. Add batch normalization after each hidden layer and train an identical network.
4. Compare training speed and stability between the two versions.

### 12.3 Production-ready approach

A production-ready approach adds batch normalization to convolutional architectures with reasonably large batch sizes switching to layer normalization otherwise.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is leaving a model in training mode during evaluation. Batch normalization then uses the current possibly small evaluation batch's statistics instead of running statistics and also keeps changing the running statistics. Another frequent bug appears when fine tuning a pretrained model with batch size 2 or 4. The noisy batch statistics overwrite the good running statistics. Freezing the batch normalization layers by keeping them in eval mode fixes this.

### 13.2 Debugging techniques

If evaluation results are inconsistent or depend on batch composition check whether the model was correctly switched to evaluation mode.

### 13.3 Monitoring

Monitor activation statistics across layers during training to confirm batch normalization is keeping them stable.

### 13.4 Logging

Log batch size and any batch normalization configuration alongside training results since batch size affects its behavior.

### 13.5 Security

In training mode each sample's output depends on the other samples in its batch. Never serve a model in training mode because one user's request could then change another user's prediction in the same batch.

### 13.6 Cost optimization

Faster convergence from batch normalization can reduce the total number of training epochs needed lowering overall training cost.

---

## 14. Summary

### 14.1 Key takeaways

- Batch normalization normalizes activations using the current mini-batch's mean and variance.
- It addresses internal covariate shift speeding up and stabilizing training.
- It behaves differently between training and inference requiring correct mode switching.

### 14.2 Important points to remember

- Batch normalization's effectiveness depends on having a reasonably large batch size.
- Always switch to evaluation mode before testing or deploying a model using batch normalization.
- The next lesson covers layer normalization that avoids this batch size dependence.

### 14.3 Quick revision

Batch normalization normalizes each feature using mini batch statistics then rescales it with learnable gamma and beta. It speeds up and stabilizes training. It keeps running statistics for inference and needs reasonably large batches. The next lesson covers layer normalization that normalizes across the feature dimension instead and removes the dependence on batch size.

