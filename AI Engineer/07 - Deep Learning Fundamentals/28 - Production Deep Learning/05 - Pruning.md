# Pruning

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/pruning

The previous lesson covered quantization, which reduces the precision of each weight. This lesson covers pruning, which removes weights, neurons or whole channels that matter little to the model's output.

![A trained model with unnecessary weights removed producing a smaller model with similar accuracy](../images/pruning/1785844303467-512045075.png)

*This is exactly what pruning does: it removes weights that contribute little shrinking the model without hurting accuracy much.*

---

## 1. Introduction

### 1.1 What is it?

Pruning removes parts of a trained network that contribute little to its predictions. The removed parts can be single weights (unstructured pruning) or whole groups such as neurons, convolution channels, attention heads or layers (structured pruning). After pruning the model usually needs a short fine tuning run to recover the accuracy it lost.

The simplest rule is magnitude pruning. Weights close to zero barely change a layer's output, so the ones with the smallest absolute value are set to zero. The fraction of weights that are zero is called sparsity. A model with 90 percent sparsity keeps only one weight in ten.

### 1.2 Why does it exist?

Trained networks are heavily over parameterised. Research going back to Han and colleagues in 2015 showed that most weights in networks like AlexNet and VGG could be removed with almost no loss in accuracy after retraining. Large networks are easier to train, but much of that capacity is not needed at inference time. Pruning keeps the trained knowledge and drops the extra parameters, so the model needs less memory and, with the right type of pruning, less compute.

### 1.3 Why should you learn it?

Pruning is one of the three standard compression tools along with quantization and distillation, and they are often used together. It is also easy to get wrong. Setting 90 percent of weights to zero in PyTorch does not make the file smaller or the model faster by itself. Knowing the difference between unstructured, structured and 2:4 sparsity tells you when pruning will actually save money on your hardware.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Trimming unnecessary branches from a tree can make it healthier and easier to manage without harming its overall shape or health. Pruning a model works the same way removing unnecessary weights without significantly harming its performance.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to reduce a model's size and inference cost without retraining it from scratch. Pruning solves this by identifying and removing weights that contribute little to the model's output shrinking it directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without pruning a trained model would keep every weight it learned during training even ones contributing little value wasting memory and compute unnecessarily.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pruning | Removing weights or groups of weights that contribute little to the model's output |
| Sparsity | The fraction of weights that are zero. 0.9 sparsity means 90 percent zeros |
| Magnitude pruning | Removing the weights with the smallest absolute values. Also called L1 pruning |
| Unstructured pruning | Zeroing individual weights anywhere in a tensor. The tensor keeps its shape |
| Structured pruning | Removing whole neurons, channels, heads or layers so the tensors become physically smaller |
| 2:4 sparsity | A semi structured pattern where 2 of every 4 consecutive weights are zero. NVIDIA Ampere and newer GPUs run it with sparse Tensor Cores |
| Global vs layer wise | Global pruning ranks all weights in the model together. Layer wise pruning removes the same fraction from every layer |
| Fine tuning after pruning | Extra training with the pruned positions held at zero so the remaining weights can compensate |

### 3.2 Fundamental principles

A full trained model has weights with little impact on output identified. These weights get removed entirely. The result is a smaller sparser model.

![A full trained model identifying weights with little impact on output removing these weights entirely and producing a smaller sparser model](../images/pruning/1785782498350-448268360.png)

*This removal of low-impact weights is exactly what makes pruning an effective way to shrink a model.*

### 3.3 Important components

- A trained model to start from.
- An importance score for each weight or group. Common choices are weight magnitude, the norm of a whole channel or a score based on activations or gradients.
- A pruning schedule. One shot pruning removes everything at once, while iterative pruning removes a little, fine tunes and repeats.
- A fine tuning step to recover accuracy, and an export step that turns masks into real savings: smaller dense layers for structured pruning or a sparse format for unstructured pruning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a fully trained model and measure its accuracy and latency.
> - Score every weight or group by importance, for example by absolute value.
> - Remove the lowest scoring ones by applying a mask or by rebuilding smaller layers.
> - Fine tune with the mask fixed so pruned weights stay at zero.
> - Repeat steps 2 to 4 for more sparsity, then make the pruning permanent and benchmark on the target hardware.

### 4.2 Internal processing

PyTorch's torch.nn.utils.prune works with masks. When you prune a layer's weight it renames the original tensor to weight_orig, adds a buffer called weight_mask of zeros and ones and computes weight as weight_orig multiplied by the mask before every forward pass. Gradients still flow into weight_orig, but the mask keeps the pruned positions at zero, so fine tuning cannot bring them back. prune.remove later multiplies the mask in and deletes the extra tensors.

This means unstructured pruning in PyTorch saves nothing on its own. The weight is still a dense tensor full of zeros, and while the mask exists the model uses more memory than before. Real savings need one of three things: a sparse storage format such as CSR, sparse kernels that skip zeros, or structured pruning that removes whole rows and columns so the matrix multiplications themselves get smaller.

Large language models use special one shot methods because retraining them is expensive. SparseGPT and Wanda (both 2023) prune LLMs to 50 percent or 2:4 sparsity using a small calibration set, with little loss in quality. NVIDIA's Minitron work and Meta's Llama 3.2 1B and 3B models used structured pruning of a larger model followed by distillation, which the next lesson covers.

### 4.3 Data flow

Trained dense model → importance scores → masks or smaller rebuilt layers → fine tuning with masks fixed → prune.remove or layer rebuild → export (sparse format, 2:4 pattern or smaller dense model) → benchmark on target hardware → deploy.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Quantization keeps every weight but stores each one with fewer bits. Pruning removes some weights or structures entirely. The two are complementary and are often applied one after the other.

![Quantization keeping every weight but reducing their precision and pruning removing some weights entirely as two different ways to shrink a model](../images/pruning/1785782500081-557135371.png)

*This comparison highlights exactly how pruning complements the quantization technique covered in the previous lesson.*

### 5.2 Component interaction

- Pruning combines with quantization from the previous lesson. A model can be pruned first and then quantized to INT8.
- Distillation in the next lesson is often used to recover accuracy after structured pruning, with the original model as teacher.
- TensorRT from an earlier lesson can run 2:4 sparse weights on sparse Tensor Cores when sparsity is enabled in the builder.

### 5.3 Scalability considerations

Unstructured sparsity reaches the highest sparsity for a given accuracy but rarely speeds up GPUs, because dense matrix hardware cannot skip scattered zeros efficiently. Structured pruning gives smaller dense matrices that run faster on any hardware but usually costs more accuracy at the same parameter count. The 2:4 pattern sits in between. It is limited to 50 percent sparsity, but NVIDIA documents up to about twice the matrix multiply throughput on supported GPUs.

### 5.4 Where it fits in production

Pruning is used when a model is too large or slow for its target: phones and edge devices with limited memory, CPU servers or GPU fleets where cost per request matters. It is usually one step in a compression pipeline together with distillation and quantization, followed by export to ONNX or TensorRT.

---

## 6. Examples

### 6.1 Beginner example

Train a small network on a synthetic classification task, then apply global magnitude pruning at increasing levels without any fine tuning. This shows how much of the network can be removed before accuracy starts to fall.

```python
import copy
import torch
import torch.nn as nn
import torch.nn.utils.prune as prune
from sklearn.datasets import make_classification

torch.manual_seed(0)
X, y = make_classification(n_samples=3000, n_features=40, n_informative=15,
                           n_classes=4, random_state=0)
X, y = torch.tensor(X, dtype=torch.float32), torch.tensor(y)
X_train, y_train, X_test, y_test = X[:2400], y[:2400], X[2400:], y[2400:]

model = nn.Sequential(nn.Linear(40, 256), nn.ReLU(), nn.Linear(256, 256), nn.ReLU(), nn.Linear(256, 4))
optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
for step in range(300):
    optimizer.zero_grad()
    nn.functional.cross_entropy(model(X_train), y_train).backward()
    optimizer.step()

def accuracy(m):
    with torch.no_grad():
        return (m(X_test).argmax(1) == y_test).float().mean().item()

print(f"Dense accuracy: {accuracy(model):.3f}")
for amount in [0.3, 0.5, 0.7, 0.9]:
    pruned = copy.deepcopy(model)
    params = [(layer, "weight") for layer in pruned if isinstance(layer, nn.Linear)]
    prune.global_unstructured(params, pruning_method=prune.L1Unstructured, amount=amount)
    print(f"Pruned {amount:.0%} of all weights: accuracy {accuracy(pruned):.3f}")
```

```text
Dense accuracy: 0.847
Pruned 30% of all weights: accuracy 0.845
Pruned 50% of all weights: accuracy 0.843
Pruned 70% of all weights: accuracy 0.818
Pruned 90% of all weights: accuracy 0.628
```

Half of the weights can go with almost no effect. Past about 70 percent accuracy drops quickly, which is where fine tuning becomes necessary. Global pruning was used here because it lets small layers such as the 40 input layer keep more of their weights than the large hidden layer.

### 6.2 Intermediate example

See why unstructured pruning does not shrink a model by itself, and how structured pruning does. The second half removes three quarters of the hidden neurons by keeping the 256 rows of the first layer with the largest L1 norm and the matching columns of the next layer.

```python
import torch
import torch.nn as nn
import torch.nn.utils.prune as prune

torch.manual_seed(0)
layer = nn.Linear(512, 512)
prune.l1_unstructured(layer, name="weight", amount=0.9)
print("Saved tensors with mask:", list(layer.state_dict().keys()))

prune.remove(layer, "weight")
print("After prune.remove:", list(layer.state_dict().keys()))
dense = layer.weight.detach()
zeros = (dense == 0).float().mean().item()
print(f"Zeros: {zeros:.0%}, dense tensor still holds {dense.numel()} numbers")

sparse = dense.to_sparse_csr()
print("CSR stores", sparse.values().numel(), "non zero values")

fc1, fc2 = nn.Linear(512, 1024), nn.Linear(1024, 10)
importance = fc1.weight.abs().sum(dim=1)
keep = importance.topk(256).indices.sort().values
small_fc1, small_fc2 = nn.Linear(512, 256), nn.Linear(256, 10)
small_fc1.weight.data = fc1.weight.data[keep].clone()
small_fc1.bias.data = fc1.bias.data[keep].clone()
small_fc2.weight.data = fc2.weight.data[:, keep].clone()
small_fc2.bias.data = fc2.bias.data.clone()

count = lambda *ms: sum(p.numel() for m in ms for p in m.parameters())
print("Structured pruning params:", count(fc1, fc2), "->", count(small_fc1, small_fc2))
```

```text
Saved tensors with mask: ['bias', 'weight_orig', 'weight_mask']
After prune.remove: ['bias', 'weight']
Zeros: 90%, dense tensor still holds 262144 numbers
CSR stores 26214 non zero values
Structured pruning params: 535562 -> 133898
```

While the mask is attached the layer stores two full size tensors, which is more than before pruning. After prune.remove the weight is a normal dense tensor that happens to be 90 percent zeros. Only converting to a sparse format such as CSR stores fewer numbers, and PyTorch may print a warning that sparse CSR support is in beta. The structured version is a genuinely smaller dense model that runs faster on any hardware, but every layer that consumes the pruned neurons must be updated too.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta built its Llama 3.2 1B and 3B models by applying structured pruning to the larger Llama 3.1 8B model and then using knowledge distillation to recover quality. The result is small enough to run on phones. NVIDIA used the same prune then distil approach in its Minitron work to make 8B and 4B models from a 15B model with far less training compute than training them from scratch.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete prune and fine tune pipeline. It trains a dense model, prunes 90 percent of all linear weights globally, fine tunes with the masks in place so pruned weights stay at zero, and then makes the pruning permanent before saving.

```python
import torch
import torch.nn as nn
import torch.nn.utils.prune as prune
from sklearn.datasets import make_classification

torch.manual_seed(0)
X, y = make_classification(n_samples=3000, n_features=40, n_informative=15,
                           n_classes=4, random_state=0)
X, y = torch.tensor(X, dtype=torch.float32), torch.tensor(y)
X_train, y_train, X_test, y_test = X[:2400], y[:2400], X[2400:], y[2400:]

def train(model, steps, lr):
    optimizer = torch.optim.Adam(model.parameters(), lr=lr)
    for _ in range(steps):
        optimizer.zero_grad()
        nn.functional.cross_entropy(model(X_train), y_train).backward()
        optimizer.step()

def accuracy(model):
    with torch.no_grad():
        return (model(X_test).argmax(1) == y_test).float().mean().item()

def sparsity(model):
    weights = [m.weight for m in model if isinstance(m, nn.Linear)]
    zeros = sum((w == 0).sum().item() for w in weights)
    return zeros / sum(w.numel() for w in weights)

model = nn.Sequential(nn.Linear(40, 256), nn.ReLU(), nn.Linear(256, 256), nn.ReLU(), nn.Linear(256, 4))
train(model, steps=300, lr=1e-3)
print(f"Dense model:        accuracy {accuracy(model):.3f}, sparsity {sparsity(model):.0%}")

params = [(m, "weight") for m in model if isinstance(m, nn.Linear)]
prune.global_unstructured(params, pruning_method=prune.L1Unstructured, amount=0.9)
print(f"After pruning:      accuracy {accuracy(model):.3f}, sparsity {sparsity(model):.0%}")

train(model, steps=100, lr=5e-4)
print(f"After fine-tuning:  accuracy {accuracy(model):.3f}, sparsity {sparsity(model):.0%}")

for module, name in params:
    prune.remove(module, name)
torch.save(model.state_dict(), "pruned_model.pt")
print("Saved keys:", list(model.state_dict().keys())[:2])
```

```text
Dense model:        accuracy 0.847, sparsity 0%
After pruning:      accuracy 0.628, sparsity 90%
After fine-tuning:  accuracy 0.815, sparsity 90%
Saved keys: ['0.bias', '0.weight']
```

### 7.2 Code explanation

- global_unstructured ranks the weights of all three linear layers together and zeroes the 90 percent with the smallest absolute value.
- Right after pruning accuracy falls from 0.847 to 0.628, because the remaining weights were never trained to work without the removed ones.
- The second call to train is the fine tuning step. Adam updates weight_orig, but the mask still multiplies the pruned positions by zero, so sparsity stays at 90 percent while accuracy recovers to 0.815.
- prune.remove bakes the mask into the weight and deletes weight_orig and weight_mask, so the saved state_dict has normal keys and loads into an ordinary model.

### 7.3 Best coding practices

- Prune gradually, for example 50, 70 then 90 percent with fine tuning after each step, rather than all at once.
- Prefer global pruning so each layer keeps as many weights as it needs, and leave small sensitive layers such as the final classifier unpruned if accuracy suffers.
- Fine tune with a lower learning rate than the original training.
- Always call prune.remove before saving or exporting, otherwise the file holds both weight_orig and weight_mask.
- Measure latency and memory on the target hardware. A higher sparsity number is not useful if nothing gets faster.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.nn.utils.prune: built in magnitude, random and structured (ln_structured) pruning based on masks.
- Torch-Pruning: an open source library that does structured pruning in PyTorch and automatically updates every dependent layer.
- PyTorch semi structured sparsity: to_sparse_semi_structured converts 2:4 sparse weights for faster GPU matrix multiplies.
- TensorFlow Model Optimization Toolkit: pruning schedules for Keras models.
- NVIDIA Model Optimizer: pruning and sparsity tools for models deployed with TensorRT.

### 8.2 Frameworks

For LLMs, open source implementations of SparseGPT and Wanda prune Hugging Face models with a few hundred calibration samples. Serving engines and TensorRT can use 2:4 sparse weights on NVIDIA GPUs from Ampere onwards.

### 8.3 Tools

Use a profiler such as torch.profiler or Nsight Systems to check that pruned layers really run faster. Plot accuracy against sparsity for each layer separately to find sensitive layers that should be pruned less.

### 8.4 When to use each

Use structured pruning when you need real speed on ordinary hardware or a smaller model to distil into. Use unstructured pruning mainly for compression when you can store weights in a sparse format, or for research. Use 2:4 sparsity when you serve on recent NVIDIA GPUs and can accept 50 percent sparsity. If you only need smaller memory, quantization is often simpler and should be tried first.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Large reductions in parameter count, often 50 percent or more with little accuracy loss after fine tuning.
- Structured pruning gives smaller dense models that are faster on any hardware.
- Works together with quantization and distillation for further gains.

### 9.2 Drawbacks

- Unstructured sparsity rarely speeds up dense GPU or CPU kernels.
- High sparsity needs fine tuning, which needs training data and compute.
- Structured pruning must update every dependent layer and can break architectures with skip connections if done by hand.
- Accuracy can drop on rare classes or inputs even when average accuracy looks fine.

### 9.3 Trade-offs

More sparsity means a smaller model but a larger accuracy drop. Unstructured pruning keeps more accuracy for the same number of removed weights but gives little speed. Structured pruning gives real speed but loses more accuracy per parameter removed. Fine tuning recovers accuracy at the cost of extra training time.

### 9.4 Common mistakes

- Expecting a speed up from unstructured pruning on standard hardware.
- Saving a model with masks still attached, so the file is bigger than before.
- Pruning every layer by the same fraction, which damages small or sensitive layers.
- Skipping fine tuning at high sparsity and concluding that pruning does not work.

---

## 10. Best Practices

### 10.1 Industry standards

Teams prune iteratively with fine tuning, report accuracy on the full validation set and on important subgroups, and report real latency and memory on target hardware rather than only the sparsity percentage.

### 10.2 Optimization techniques

Combine methods in this order: structured pruning to shrink the architecture, distillation from the original model to recover accuracy, then quantization to INT8 or lower for deployment. For NVIDIA GPUs consider 2:4 sparsity with fine tuning so TensorRT can use sparse Tensor Cores.

### 10.3 Performance recommendations

Benchmark the pruned model on the actual target hardware at real batch sizes. Check per layer timing to confirm that the pruned layers are where time was spent. Pruning a layer that takes 2 percent of runtime will not help.

---

## 11. Real Company Usage

### 11.1 Meta

Meta's Llama 3.2 1B and 3B models were created by structured pruning of Llama 3.1 8B followed by knowledge distillation, as described in Meta's Llama 3.2 release.

### 11.2 NVIDIA

NVIDIA's Minitron research pruned the width and depth of a 15B Nemotron model to produce 8B and 4B models and recovered quality with distillation. NVIDIA GPUs from Ampere onwards also support 2:4 structured sparsity in hardware.

### 11.3 Research origins

Han and colleagues' Deep Compression paper (2016) combined pruning, quantization and Huffman coding to shrink AlexNet by 35 times and VGG-16 by 49 times without loss of accuracy. Frankle and Carbin's Lottery Ticket Hypothesis (2019) showed that small sparse subnetworks inside large networks can train to full accuracy.

### 11.4 LLM pruning

SparseGPT (Frantar and Alistarh, 2023) and Wanda (Sun and colleagues, 2023) showed that large GPT style models can be pruned to 50 percent sparsity in one shot without retraining, with only a small increase in perplexity.

### 11.5 PyTorch

PyTorch ships torch.nn.utils.prune for mask based pruning and semi structured sparse tensors for 2:4 sparsity on supported NVIDIA GPUs.

### 11.6 TensorFlow

The TensorFlow Model Optimization Toolkit provides magnitude pruning with schedules for Keras models and is used to prepare compressed models for TensorFlow Lite on mobile devices.

### 11.7 Production architecture

A typical compression pipeline takes the trained model, applies structured pruning, distils from the original to recover quality, quantizes the result, exports to ONNX or TensorRT and benchmarks accuracy and latency before release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compress a small image classifier such as a ResNet-18 trained on CIFAR-10 using pruning and measure what you really gain in accuracy, file size and latency.

### 12.2 Step-by-step implementation

- Train or load the classifier and record accuracy, file size and CPU latency.
- Apply global unstructured pruning at 50, 70 and 90 percent with fine tuning after each step and record accuracy.
- Save each version after prune.remove and compare file sizes, then compress them with a sparse format and compare again.
- Apply structured channel pruning with Torch-Pruning to remove 30 and 50 percent of channels and fine tune.
- Plot accuracy against latency for all versions and decide which one you would deploy.

### 12.3 Production-ready approach

Automate the prune, fine tune and evaluate loop in a training pipeline, gate release on accuracy and latency thresholds, and store the pruning method, sparsity and fine tuning settings with each model version.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The model file doubles in size because weight_orig and weight_mask were saved. Call prune.remove first.
- Pruned weights come back to non zero values after fine tuning because the masks were removed before training.
- Shape mismatch errors after structured pruning because a following layer, BatchNorm or skip connection was not updated.
- No speed up at all because the model is still dense matrices full of zeros.

### 13.2 Debugging techniques

Measure sparsity per layer to confirm pruning happened where you expected. Prune one layer at a time to find sensitive layers. If accuracy collapses, lower the sparsity of the first and last layers and fine tune longer with a smaller learning rate.

### 13.3 Monitoring

After deployment, compare the pruned model's predictions with the original model on a sample of live traffic. Watch accuracy on rare classes and edge cases, which are often the first to suffer.

### 13.4 Logging

Log the pruning method, sparsity per layer, fine tuning steps and the base model version for each pruned model, so results can be reproduced and compared.

### 13.5 Security

Pruning does not change how model files should be handled. Load only trusted files and use safetensors or weights_only loading as in the serialization lesson. Also re-run safety and bias evaluations, because pruning can change behaviour on rare inputs more than on average accuracy.

### 13.6 Cost optimization

Choose the pruning type that your hardware can turn into savings. Structured pruning cuts compute on any machine, 2:4 sparsity helps on recent NVIDIA GPUs and unstructured sparsity mainly saves storage. Combined with quantization this can let a model move to cheaper hardware.

---

## 14. Summary

### 14.1 Key takeaways

- Pruning removes weights or whole structures that contribute little to the output.
- Magnitude pruning is the simplest method, and global pruning usually works better than equal pruning per layer.
- Fine tuning with masks fixed recovers most of the lost accuracy.
- Unstructured zeros save little without sparse formats or kernels. Structured and 2:4 sparsity give real speed.

### 14.2 Important points to remember

- In PyTorch call prune.remove before saving.
- Always benchmark on the target hardware, not just the sparsity number.
- The next lesson covers distillation, which trains a smaller student model to copy a larger teacher and is often used after pruning.

### 14.3 Quick revision

Pruning removes unimportant weights or structures from a trained model. Prune gradually, fine tune with masks and choose structured or 2:4 sparsity when you need real speed. The next lesson covers distillation, which trains a smaller model to match a larger one.

