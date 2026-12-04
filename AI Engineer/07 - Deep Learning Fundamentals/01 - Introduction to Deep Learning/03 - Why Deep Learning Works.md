# Why Deep Learning Works

*AI Engineer › Deep Learning Fundamentals › Introduction to Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/why-deep-learning-works

The previous lesson explained what deep learning is: layered neural networks that learn their own features from raw data. This lesson explains why it works so well now after decades in which the same core ideas existed without this level of success.

![Large amounts of data and strong compute power combined with deep stacked layers learning hierarchical features automatically](../images/why-deep-learning-works/1785842764544-736730613.png)

*This is exactly why deep learning works now: enough data and compute finally let deep stacked layers learn hierarchical features on their own.*

---

## 1. Introduction

### 1.1 What is it?

This lesson explains two things. First why deep networks are a good fit for problems like images and speech and text at all. Second the combination of data and compute and algorithm improvements that made training them practical and not just theoretically interesting.

The first part is about structure. Real world data is built in layers. Pixels form edges and edges form textures and textures form parts like eyes and wheels and parts form objects. Characters form words and words form phrases and phrases form meaning. A deep network mirrors this. Each layer reuses the features of the layer below so a few layers can represent patterns that a shallow model would need an enormous number of hand made features to capture. This reuse of simpler pieces is called hierarchical or compositional feature learning.

Architectures also build in useful assumptions called inductive biases. A convolutional network assumes a cat is a cat wherever it appears in the image so it reuses the same small filter across the whole picture. That makes it learn from far fewer examples than a network that treats every pixel position separately.

### 1.2 Why does it exist?

Neural networks have existed since the 1950s but only became dominant recently. Understanding why helps clarify when and why deep learning is actually the right tool to reach for.

### 1.3 Why should you learn it?

Understanding why deep learning works helps you correctly judge when it is genuinely the right choice versus when a simpler classical ML approach would actually work better.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A recipe that has existed for decades might only become a viral restaurant hit once the right ingredients finally become affordable and widely available. Deep learning's core ideas are that old recipe waiting for data and compute to become the right ingredients.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deciding between a deep learning model and a simpler classical ML model wants to know whether they actually have enough data and compute to make deep learning worthwhile. Understanding these enablers helps them make this call correctly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding why deep learning needs large data and compute to shine teams might apply it to small datasets where it actually underperforms simpler methods.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Big data | The large labelled and unlabelled datasets modern models train on such as ImageNet with over a million labelled images |
| GPU acceleration | Running the many matrix multiplications of a network in parallel on graphics processors |
| Hierarchical features | Features built in layers where each layer combines the simpler features of the layer below |
| Inductive bias | An assumption built into an architecture such as convolution's reuse of the same filter across an image |
| Vanishing gradient | The training signal shrinking layer by layer until early layers of a deep network stop learning |
| Architectural innovation | Improved designs like ReLU activations and residual connections and normalisation that make deep networks trainable |

### 3.2 Fundamental principles

Deep learning became practical once three factors converged. Large labelled datasets such as ImageNet became available. GPUs made training fast enough. Algorithm improvements such as ReLU activations and better weight initialisation and dropout and batch normalisation and residual connections and the Adam optimizer made deep networks train reliably. The 2012 AlexNet result combined all three and cut the ImageNet top 5 error from about 26 percent to about 15 percent.

![Massive amounts of data available powerful GPU compute better algorithms and architectures together making deep learning practical not just theoretical](../images/why-deep-learning-works/1785755828754-570487538.png)

*This convergence of three separate advances is exactly what turned decades-old ideas into today's dominant technology.*

### 3.3 Important components

- Data availability: the web and phones and sensors produce enough examples for networks with millions of weights to learn without simply memorising.
- GPU compute: a forward and backward pass is mostly matrix multiplication which GPUs run thousands of operations at a time.
- Algorithm improvements: ReLU and careful initialisation keep gradients from vanishing and residual connections let networks with 100 plus layers train.
- Open tools: frameworks like PyTorch compute gradients automatically so researchers can try new architectures in hours instead of weeks.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a large dataset relevant to the problem.
> - Use GPU hardware to train a neural network efficiently on that data.
> - Apply modern architectural techniques to keep training stable.
> - Benefit from the network's ability to keep improving as more data and compute are added.

### 4.2 Internal processing

Internally a neural network spends almost all its time on matrix multiplications. A CPU has a few powerful cores while a GPU has thousands of simpler cores that run the same operation on many numbers at once. Training also needs gradients for every weight. Backpropagation computes them layer by layer from the output back to the input. With sigmoid activations each layer multiplies the gradient by the sigmoid's slope which is at most 0.25 so after 20 layers almost nothing reaches the first layer. ReLU passes the gradient through unchanged wherever the unit is active which is one key reason deep networks became trainable.

### 4.3 Data flow

Batches of training data are copied to GPU memory and pass forward through the layers to give predictions. The loss gradient then flows backward through the same layers. The optimizer updates every weight and the next batch arrives. This repeats over the whole dataset for many passes called epochs.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

On a small dataset classical ML often wins since deep learning has too little data to learn from effectively. On a large dataset deep learning keeps improving and the performance gap between the two grows with more data.

![A small dataset where classical ML often wins a large dataset where deep learning keeps improving and the performance gap growing with more data](../images/why-deep-learning-works/1785755830336-388908050.png)

*This scaling behavior is one of the most important practical facts to understand about when deep learning genuinely pays off.*

### 5.2 Component interaction

- This lesson explains the practical conditions behind the What is Deep Learning lesson at the start of this module.
- It connects to the choice between classical models and deep learning that you will make on every project. Tabular business data often still favours gradient boosting from the classical course.
- History of deep learning covered next traces how these enabling factors came together over time.

### 5.3 Scalability considerations

Research on scaling laws such as Kaplan and others at OpenAI in 2020 and the Chinchilla study from DeepMind in 2022 found that language model loss falls smoothly and predictably as model size and data and compute grow together. This is why the biggest gains go to teams that can scale all three. Small teams usually benefit by starting from a large pretrained model and fine tuning it.

### 5.4 Where it fits in production

Production teams weigh these enabling factors carefully when deciding whether a deep learning approach is actually justified for a given problem's data and compute realities.

---

## 6. Examples

### 6.1 Beginner example

See the vanishing gradient problem and its fix. The script builds two 20 layer networks. One uses sigmoid activations with default initialisation. The other uses ReLU with He initialisation designed for ReLU. It measures the average gradient that reaches the first layer.

```python
import torch
from torch import nn

torch.manual_seed(0)


def first_layer_gradient(activation, depth=20, width=64):
    layers = []
    for _ in range(depth):
        linear = nn.Linear(width, width)
        if activation is nn.ReLU:
            nn.init.kaiming_normal_(linear.weight, nonlinearity="relu")
            nn.init.zeros_(linear.bias)
        layers += [linear, activation()]
    model = nn.Sequential(*layers, nn.Linear(width, 1))
    x = torch.randn(256, width)
    loss = model(x).pow(2).mean()
    loss.backward()
    return model[0].weight.grad.abs().mean().item()


print(f"sigmoid, 20 layers: {first_layer_gradient(nn.Sigmoid):.2e}")
print(f"relu + He init, 20 layers: {first_layer_gradient(nn.ReLU):.2e}")

```

Output:

```text
sigmoid, 20 layers: 6.89e-21
relu + He init, 20 layers: 1.88e-03
```

The sigmoid network's first layer gets a gradient about 10 to the power 17 times smaller so it effectively never learns. The exact tiny numbers can differ slightly across PyTorch versions but the huge gap does not. This is one of the algorithm changes that made deep networks practical.

### 6.2 Intermediate example

See why GPUs matter. Section 7.1 times a large matrix multiplication on the CPU and on a GPU if one is present. On NVIDIA data centre GPUs the speedup over a laptop CPU is usually 10x to 100x or more. On an Apple M series laptop the built in GPU gives a smaller but clear gain.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Companies with massive proprietary datasets like search engines or social media platforms have been among the biggest beneficiaries of deep learning precisely because they have the data and compute scale where it shines.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that times a 2048 x 2048 matrix multiplication on the CPU and on a GPU. It works with NVIDIA GPUs through CUDA and with Apple silicon through MPS and falls back to CPU only.

```python
import time

import torch


def pick_device():
    if torch.cuda.is_available():
        return torch.device("cuda")
    if torch.backends.mps.is_available():
        return torch.device("mps")
    return torch.device("cpu")


def sync(device):
    if device.type == "cuda":
        torch.cuda.synchronize()
    elif device.type == "mps":
        torch.mps.synchronize()


def time_matmul(device, n=2048, repeats=20):
    a = torch.randn(n, n, device=device)
    b = torch.randn(n, n, device=device)
    a @ b
    sync(device)
    start = time.perf_counter()
    for _ in range(repeats):
        a @ b
    sync(device)
    return (time.perf_counter() - start) / repeats


cpu_time = time_matmul(torch.device("cpu"))
print(f"cpu: {cpu_time * 1000:.1f} ms per 2048 x 2048 matrix multiply")

device = pick_device()
if device.type == "cpu":
    print("No GPU found so only the CPU timing is shown")
else:
    gpu_time = time_matmul(device)
    print(f"{device.type}: {gpu_time * 1000:.1f} ms per multiply, {cpu_time / gpu_time:.0f}x faster")

```

Sample output on an Apple M series MacBook. Your numbers will differ by machine:

```text
cpu: 12.6 ms per 2048 x 2048 matrix multiply
mps: 3.0 ms per multiply, 4x faster
```

### 7.2 Code explanation

- pick_device chooses CUDA or Apple MPS when available and otherwise the CPU so the same code runs everywhere.
- GPU calls are asynchronous. PyTorch queues the work and returns at once. sync waits for the GPU to finish so the timing is real. Without it the GPU looks impossibly fast.
- One untimed warm up multiply runs first because the first GPU call also pays one time setup costs.
- Each 2048 x 2048 multiply is about 17 billion floating point operations which is the kind of work a network layer does on a big batch.

### 7.3 Best coding practices

- Always write code that gracefully falls back to CPU when a GPU is not available.
- Profile training time to confirm whether GPU acceleration is actually being used effectively.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow and JAX all run training on GPUs with automatic gradient computation.
- CUDA and cuDNN NVIDIA's platform and library of fast neural network kernels that these frameworks call.
- Apple MPS and AMD ROCm which let PyTorch use Apple and AMD GPUs.

### 8.2 Frameworks

Every major deep learning framework is built around efficiently using GPU hardware to make training large networks practical.

### 8.3 Tools

Cloud GPU rental services have made powerful compute accessible to teams without owning their own specialized hardware.

### 8.4 When to use each

Reach for deep learning specifically when you have enough data and compute to make its scaling advantages actually pay off.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Performance keeps improving as more data and compute are added.
- Automatically learns useful representations without manual feature engineering.

### 9.2 Drawbacks

- Underperforms simpler methods on small datasets.
- Requires meaningful compute investment to train effectively.

### 9.3 Trade-offs

Deep learning offers unmatched scalability with data and compute. But it trades away efficiency on smaller problems where classical ML remains the more practical choice.

### 9.4 Common mistakes

- Applying deep learning to a small dataset where a simpler classical model would perform better and train faster.
- Underestimating the compute investment needed to train a deep network effectively.

---

## 10. Best Practices

### 10.1 Industry standards

Match the choice between classical ML and deep learning to the actual scale of available data and compute.

### 10.2 Optimization techniques

Use GPU acceleration whenever training a genuinely deep network since the speedup is often dramatic.

### 10.3 Performance recommendations

Benchmark a simpler classical model alongside a deep learning model before committing to the added complexity of the latter.

---

## 11. Real Company Usage

### 11.1 Google

Google built custom chips called TPUs for neural network workloads and described the first TPU in a 2017 paper which reported large speed and energy gains over contemporary CPUs and GPUs for inference.

### 11.2 OpenAI

OpenAI published Scaling Laws for Neural Language Models in 2020 showing that loss improves predictably as model size and data and compute increase. That result guided the move to ever larger GPT models.

### 11.3 Meta

Meta announced its AI Research SuperCluster in 2022 a large GPU cluster built to train its biggest models.

### 11.4 Netflix

Netflix researchers reported in their 2021 recommender case study that deep models gave large gains only once they added the right extra data such as time and context signals. Without that data simpler models were competitive.

### 11.5 Amazon

Amazon designed its own Trainium chips for training and Inferentia chips for inference and offers them on AWS.

### 11.6 Microsoft

Microsoft built large Azure GPU supercomputers that were used to train OpenAI's models and announced its own Maia AI accelerator in 2023.

### 11.7 Production architecture

Production deep learning systems are architected around specialized GPU infrastructure to make large-scale training and inference practical.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a classical ML model and a simple neural network on both a small and a large version of the same dataset.

### 12.2 Step-by-step implementation

1. Create a small sample and a much larger sample of the same dataset.
2. Train a classical ML model and a simple neural network on both.
3. Compare performance on the small dataset.
4. Compare performance again on the large dataset and discuss the difference.

### 12.3 Production-ready approach

A production-ready approach chooses between classical ML and deep learning based on an honest assessment of available data volume and compute budget.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming deep learning will automatically outperform classical ML regardless of dataset size leading to wasted effort on small-data problems.

### 13.2 Debugging techniques

If a deep learning model underperforms expectations check whether the dataset is actually large enough to justify the approach.

### 13.3 Monitoring

Monitor GPU utilization during training to confirm compute resources are actually being used efficiently.

### 13.4 Logging

Log dataset size and training hardware details alongside model performance for easier future comparison.

### 13.5 Security

Training data for large models is often scraped or user generated so check licences and remove personal data before training. Large training jobs also need restricted access to the GPU cluster and to the saved weights which are valuable assets.

### 13.6 Cost optimization

Avoid paying for expensive GPU infrastructure on problems small enough that a classical ML model would perform just as well.

---

## 14. Summary

### 14.1 Key takeaways

- Deep learning became practical through the convergence of big data GPU compute and algorithmic improvements.
- Its advantage over classical ML grows specifically with more data and compute.
- It can underperform simpler methods on small datasets.

### 14.2 Important points to remember

- Match the choice of approach to actual data and compute scale.
- Use GPU acceleration for genuinely deep networks.
- Benchmark against classical ML before committing to deep learning.

### 14.3 Quick revision

Deep learning works so well today because of the convergence of massive data powerful GPU compute and better architectures with its advantage growing specifically at scale. The next lesson traces the history of deep learning showing exactly how these enabling factors came together over time.

