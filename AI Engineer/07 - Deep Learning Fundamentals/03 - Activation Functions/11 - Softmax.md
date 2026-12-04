# Softmax

*AI Engineer › Deep Learning Fundamentals › Activation Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/softmax

Every activation function covered so far in this module works on one neuron at a time. This final lesson of the module covers Softmax that instead converts an entire layer of raw scores into a full set of probabilities together.

![Several raw scores converted by softmax into probabilities that sum to one](../images/softmax/1785842906893-341519315.png)

*This is exactly what softmax does: it turns a set of raw scores into a proper probability distribution.*

---

## 1. Introduction

### 1.1 What is it?

Softmax converts a whole layer of raw output scores into a set of probabilities that all sum to exactly one. For scores z1 to zK it computes softmax(zi) = e^zi / (e^z1 + ... + e^zK). It is the standard choice for multi-class classification output layers.

### 1.2 Why does it exist?

A multi-class classification problem needs probabilities across every class that fairly compare against each other and sum to one. Softmax exists specifically to produce exactly this.

### 1.3 Why should you learn it?

Softmax is the standard output layer for multi-class classification. It also sits inside every transformer twice over. Attention uses it to turn similarity scores into weights and a language model uses it to turn its final scores into next token probabilities.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Dividing a whole pie among several people so every slice adds up to the complete pie is exactly what softmax does with probability distributing a total of exactly 100 percent confidence fairly across every possible class.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a model to classify images into 10 categories wants a clean set of probabilities across all 10 that add up to 100 percent making the model's confidence directly interpretable. Softmax provides exactly this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without softmax a multi-class network's raw output scores would have no natural fair way to be compared or interpreted as probabilities across every class at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Logits | The raw unprocessed scores produced before softmax is applied |
| Normalization | Adjusting values so they sum to a specific total like one |
| Class probability | The final softmax-produced likelihood of belonging to a specific class |
| Temperature | A number the logits are divided by before softmax. Below 1 sharpens the distribution and above 1 flattens it |

### 3.2 Fundamental principles

Softmax exponentiates every raw score then divides each by the sum of all the exponentiated scores guaranteeing the final results are all positive and sum to exactly one.

![Raw output scores for each class softmax converting them all together and a full set of probabilities summing to one](../images/softmax/1785758150540-750795632.png)

*This layer-wide conversion considering every class together at once is what makes softmax fundamentally different from the per-neuron activations covered earlier.*

### 3.3 Important components

- Logits the raw scores produced before softmax is applied.
- Exponentiation ensuring every value becomes positive before normalizing.
- Normalization dividing by the total sum so probabilities add up to exactly one.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the raw output score or logit for every class.
> - Exponentiate each of these raw scores.
> - Sum all the exponentiated scores together.
> - Divide each individual exponentiated score by this total sum.

### 4.2 Internal processing

Internally softmax needs every class's score at once since each probability depends on how that score compares to all the others. Adding the same number to every score does not change the result. Implementations use this to subtract the largest score first so no exponential can overflow.

### 4.3 Data flow

A full set of raw class scores flows into softmax together producing a corresponding full set of probabilities that flow forward as the network's final interpretable output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

With sigmoid each neuron decides independently with no direct comparison to other neurons. Softmax instead compares every neuron against every other forcing a fair relative comparison across all classes at once.

![Sigmoid having each neuron decided independently softmax comparing every neuron against every other and softmax forcing a fair comparison across all classes](../images/softmax/1785758151925-658086153.png)

*This forced relative comparison across the whole layer is exactly what makes softmax suited for multi-class problems in a way sigmoid is not.*

### 5.2 Component interaction

- Softmax is commonly paired with the categorical cross entropy loss function covered in the next module of this course.
- It serves the exact output layer role for multi-class classification covered back in Module 2.
- This closes out the Activation Functions module. The next module covers loss functions that measure how wrong a network's predictions actually are.

### 5.3 Scalability considerations

Softmax cost grows linearly with the number of classes. For ten classes this is nothing. For a language model with a vocabulary of 50000 to 200000 tokens the final projection and softmax become a large share of the work. Training tricks such as sampled softmax and hierarchical softmax were invented for this case.

### 5.4 Where it fits in production

Softmax is the standard output layer activation in virtually every production multi-class classification model.

---

## 6. Examples

### 6.1 Beginner example

Write a softmax that handles temperature and batches and check two of its properties: shifting every score changes nothing and every row of a batch sums to one.

```python
import numpy as np

def softmax(logits, temperature=1.0, axis=-1):
    z = np.asarray(logits, dtype=float) / temperature
    z = z - z.max(axis=axis, keepdims=True)
    e = np.exp(z)
    return e / e.sum(axis=axis, keepdims=True)

logits = np.array([2.0, 1.0, 0.1])
print("plain:        ", softmax(logits).round(3))
print("shifted +100: ", softmax(logits + 100).round(3))
print("temperature 0.5:", softmax(logits, 0.5).round(3))
print("temperature 2.0:", softmax(logits, 2.0).round(3))

batch = np.array([[2.0, 1.0, 0.1], [0.0, 0.0, 3.0]])
print("batch rows sum to:", softmax(batch, axis=1).sum(axis=1))
```

```text
plain:         [0.659 0.242 0.099]
shifted +100:  [0.659 0.242 0.099]
temperature 0.5: [0.864 0.117 0.019]
temperature 2.0: [0.502 0.304 0.194]
batch rows sum to: [1. 1.]
```

Adding 100 to every logit gives the same probabilities which is why the max subtraction is safe. A temperature of 0.5 makes the top class more dominant and 2.0 spreads the probability out. Language models use exactly this knob when they sample text.

### 6.2 Intermediate example

PyTorch's nn.CrossEntropyLoss applies log softmax inside itself and expects raw logits. This example shows what happens if you add your own softmax first and what happens if you pick the wrong dimension.

```python
import torch
import torch.nn as nn

logits = torch.tensor([[4.0, 1.0, -2.0], [0.5, 2.5, 0.0]])
targets = torch.tensor([0, 1])
loss_fn = nn.CrossEntropyLoss()

right = loss_fn(logits, targets)
double_softmax = loss_fn(torch.softmax(logits, dim=1), targets)
print(f"loss on raw logits:        {right:.4f}")
print(f"loss after extra softmax:  {double_softmax:.4f}")

probs = torch.softmax(logits, dim=1)
print("probabilities:", [[round(p, 3) for p in row] for row in probs.tolist()])
print("predicted classes:", probs.argmax(dim=1).tolist())
print("row sums with dim=0:", [round(s, 3) for s in torch.softmax(logits, dim=0).sum(dim=1).tolist()])
```

```text
loss on raw logits:        0.1238
loss after extra softmax:  0.6289
probabilities: [[0.95, 0.047, 0.002], [0.111, 0.821, 0.067]]
predicted classes: [0, 1]
row sums with dim=0: [1.272, 1.728]
```

The extra softmax squashes the inputs to the loss so it reports 0.63 instead of 0.12 and the gradients become much weaker. Using dim=0 normalizes down the batch instead of across classes so the rows no longer sum to one. For a batch of shape (batch, classes) always use dim=1 or dim=-1.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A GPT style language model ends with a linear layer that gives one score for every token in its vocabulary. GPT-2 has 50257 tokens. Softmax turns those scores into a probability distribution and the next token is sampled or picked from it. This happens once for every token the model writes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing softmax and confirming its output sums to one.

```text
Probabilities: [0.65900114 0.24243297 0.09856589]
Sum of probabilities: 1.0
```

```python
import numpy as np

def softmax(x):
    exp_scores = np.exp(x - np.max(x))
    return exp_scores / np.sum(exp_scores)

raw_scores = np.array([2.0, 1.0, 0.1])
probabilities = softmax(raw_scores)

print("Probabilities:", probabilities)
print("Sum of probabilities:", np.sum(probabilities))
```

### 7.2 Code explanation

- Subtracting the maximum value before exponentiating improves numerical stability without changing the final result.
- The printed sum confirms softmax's defining property: every output always adds up to exactly one.
- This version works on a single vector. For a batch take the max and the sum along the class axis with keepdims=True as in section 6.1.

### 7.3 Best coding practices

- Always subtract the maximum value before exponentiating for numerical stability with large scores.
- Pass raw logits to nn.CrossEntropyLoss in PyTorch. In Keras use from_logits=True. Apply softmax yourself only when you need probabilities to show or to sample from.
- Always state the class dimension such as torch.softmax(logits, dim=-1).

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow both providing numerically stable built-in softmax implementations.
- scikit-learn providing softmax internally within its multi-class classification models.

### 8.2 Frameworks

Every major deep learning framework provides softmax as a standard well-optimized function for multi-class classification output layers.

### 8.3 Tools

Model interpretation tools commonly display softmax probabilities directly since they provide an intuitive confidence score for each class.

### 8.4 When to use each

Use softmax specifically for multi-class classification output layers and sigmoid for binary or independent multi-label classification instead.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces a clean interpretable probability distribution across all classes.
- Forces a fair relative comparison between every class at once.

### 9.2 Drawbacks

- Assumes classes are mutually exclusive unsuitable for multi-label problems where several labels can apply at once.
- Can be numerically unstable without careful implementation for very large or small scores.

### 9.3 Trade-offs

Softmax provides a clean interpretable multi-class probability distribution. But it trades away suitability for multi-label problems where sigmoid applied per class is more appropriate instead.

### 9.4 Common mistakes

- Using softmax for a multi-label problem where multiple classes can apply simultaneously.
- Implementing softmax without the numerical stability trick risking overflow on large input scores.

---

## 10. Best Practices

### 10.1 Industry standards

Use softmax specifically for mutually exclusive multi-class classification output layers.

### 10.2 Optimization techniques

Let the loss handle softmax. nn.CrossEntropyLoss in PyTorch combines log softmax and the loss in one numerically stable step. In Keras use SparseCategoricalCrossentropy(from_logits=True) or CategoricalCrossentropy(from_logits=True).

### 10.3 Performance recommendations

Use independent sigmoid activations per class instead of softmax for multi-label classification problems.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's GPT models produce next token probabilities with a softmax over the vocabulary. The temperature setting in their API is applied to the logits before this softmax.

### 11.2 Google

The 2017 Transformer paper from Google defines attention as softmax(QK^T / sqrt(d)) V. Every transformer since uses softmax to turn attention scores into weights.

### 11.3 YouTube

Google's 2016 paper on YouTube recommendations framed picking the next video as a classification over millions of videos with a softmax output. They trained it with sampled softmax to keep the cost manageable.

### 11.4 University of Toronto

AlexNet ends with a 1000 way softmax that gives a probability for each ImageNet class. Most image classifiers since follow the same pattern.

### 11.5 Production architecture

Softmax is the near universal output for mutually exclusive classification and the core of attention. Large vocabulary systems add tricks such as sampled softmax during training to control its cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-class classifier with a softmax output layer and interpret the resulting probability distribution for several test examples.

### 12.2 Step-by-step implementation

1. Load a dataset with more than two classes.
2. Build a network with a softmax output layer matching the number of classes.
3. Train the model and examine its softmax probability outputs for several test examples.
4. Discuss what the relative probabilities across classes reveal about model confidence.

### 12.3 Production-ready approach

A production-ready approach uses softmax with numerically stable framework-optimized implementations for any multi-class classification output layer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Three bugs are common. Exponentiating large scores without subtracting the maximum overflows to inf. Applying softmax before nn.CrossEntropyLoss applies it twice and weakens training. Using the wrong dim normalizes across the batch instead of across the classes.

### 13.2 Debugging techniques

If softmax produces NaN or infinite values check whether the numerical stability adjustment is being applied correctly.

### 13.3 Monitoring

Monitor softmax output distributions during training watching for overly confident or overly uniform predictions as signs of potential issues.

### 13.4 Logging

Log full softmax probability distributions for a sample of predictions to support easier model debugging.

### 13.5 Security

Returning the full softmax probability vector from a public API gives attackers more signal for copying the model or for guessing whether a record was in the training data. If users only need the top label return that or round the probabilities.

### 13.6 Cost optimization

Softmax computation cost grows with the number of classes that can matter for problems with extremely large class counts like large vocabularies.

---

## 14. Summary

### 14.1 Key takeaways

- Softmax converts a whole layer of raw scores into probabilities summing to exactly one.
- It forces a fair relative comparison across every class at once.
- It is the standard output activation for mutually exclusive multi-class classification.

### 14.2 Important points to remember

- Use softmax for mutually exclusive multi-class problems not multi-label ones.
- Always apply the numerical stability trick when implementing it manually.
- Pair it with categorical cross entropy loss covered in the next module.

### 14.3 Quick revision

Softmax converts a whole layer of raw scores into a fair interpretable set of probabilities summing to exactly one making it the standard choice for multi-class classification. This closes out the Activation Functions module. The next module covers loss functions the tools that measure exactly how wrong a network's predictions are.

