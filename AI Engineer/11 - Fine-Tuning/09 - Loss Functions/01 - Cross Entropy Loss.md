# Cross-Entropy Loss

*AI Engineer › Fine-Tuning › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/cross-entropy-loss

The previous module covered training fundamentals such as learning rate, optimizers and the scheduler. This module turns to loss functions, starting with cross entropy loss, the most widely used way to measure how wrong a model's predictions are.

![A model's predicted probabilities compared against the true label with cross-entropy loss measuring the gap](../images/cross-entropy-loss/1785864163851-798551165.png)

*This is exactly what cross-entropy loss does: it compares a model's predicted probabilities against the true label and measures how large the gap between them is.*

---

## 1. Introduction

### 1.1 What is it?

Cross entropy loss compares the probability distribution a model predicts with the true answer. For a single example with one correct class it is simply the negative log of the probability the model gave to that correct class: loss = −log p(correct). The lower the probability on the right answer, the higher the loss.

### 1.2 Why does it exist?

Gradient descent needs one number per example that goes down when predictions get better and whose gradient points in a useful direction. Cross entropy has exactly this property. Combined with softmax its gradient with respect to the logits is just (predicted probabilities − one hot target), which is simple, stable and never vanishes while the prediction is still wrong.

### 1.3 Why should you learn it?

Every loss in this module is cross entropy applied to a different setup: next token prediction, sequence to sequence generation, per token labels and preference pairs. The training loss you see in every fine-tuning log is a cross entropy value, so you need to know what numbers like 10.4, 2.0 or 0.5 actually mean.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone confidently giving the wrong answer on a quiz feels like a bigger mistake than someone unsure who happens to guess wrong. Cross-entropy loss penalizes confident wrong predictions the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Pune fine-tunes a model to route customer emails to 12 departments. Accuracy alone says nothing about how sure the model is. Cross entropy rewards putting high probability on the right department and punishes a confident wrong routing much more than an unsure one, which is the signal training needs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Optimizers and the learning rate covered in the previous module decide how to use a loss signal. Cross entropy is how that signal is computed for almost every classification and language model task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Logits | The raw scores a model outputs, one per class, before softmax |
| Softmax | Turns logits into probabilities that are positive and sum to 1 |
| Probability distribution | The probabilities a model assigns across all possible answers |
| True label | The correct answer, usually given as a class index |
| Negative log likelihood (NLL) | −log of the probability given to the true label; for one hot labels it equals cross entropy |
| Perplexity | exp(average cross entropy); roughly how many choices the model is torn between |

### 3.2 Fundamental principles

When the model gives the true label probability 0.9 the loss is −ln(0.9) ≈ 0.105. At 0.4 it is about 0.916, and at 0.05 it is about 3.0. Because of the log, the penalty grows without limit as the probability approaches zero. A model that knows nothing and spreads probability evenly over C classes has loss ln(C), which is the natural starting point to compare against.

![Confident and correct predictions keeping loss very low compared with confident but wrong predictions producing very high loss](../images/cross-entropy-loss/1785864165942-883360867.png)

*This comparison is exactly why cross-entropy loss pushes models toward being both correct and appropriately confident.*

### 3.3 Important components

- The logits and the softmax that turns them into a probability distribution.
- The true label, given as a class index (or a full target distribution with label smoothing).
- The negative log of the probability on the true label, averaged over the batch.
- Optional extras such as ignore_index for padded positions and label_smoothing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model outputs logits for every class.
> - Log softmax turns them into log probabilities in a numerically stable way.
> - Pick the log probability of the true label for each example.
> - Negate it and average over the batch (skipping ignored positions) to get the loss.

### 4.2 Internal processing

Frameworks never compute softmax and then log separately, because softmax of large logits can overflow and log of a tiny probability can underflow to −inf. Instead they compute log softmax directly as logits − logsumexp(logits), which is stable. That is why PyTorch's F.cross_entropy takes raw logits, not probabilities.

![A model outputting a probability distribution picking out the probability for the true label taking its negative log as the loss](../images/cross-entropy-loss/1785864167632-501972161.png)

*This flow is exactly how cross-entropy loss gets computed for a single prediction during training.*

### 4.3 Data flow

The negative log turns multiplication of probabilities across examples into a sum, and it matches maximum likelihood: minimising average cross entropy is the same as maximising the probability the model assigns to the training data. Over a dataset, cross entropy between the true distribution and the model equals the entropy of the data plus the KL divergence between them, so training is really pushing the KL divergence down.

![Negative log giving low loss for high probability on the correct answer and high loss for low probability on the correct answer](../images/cross-entropy-loss/1785864169482-678628422.png)

*This is exactly the mathematical property that makes cross-entropy such an effective training signal.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

For each batch, the model produces logits, F.cross_entropy turns them into one loss per example, those are averaged, and the optimizer uses the gradient of that average to update weights. The same loss on a held out validation set tells you whether the model generalises.

![A training batch with the model predicting probabilities cross-entropy loss computed per example average loss updating weights](../images/cross-entropy-loss/1785864171130-520379622.png)

*This end-to-end view is exactly how cross-entropy loss fits into a full training step from prediction to weight update.*

### 5.2 Component interaction

- The next lesson covers causal language modeling loss, which applies cross entropy to every next token prediction in a sequence.
- This connects to optimizers covered in the previous module, which use this loss's gradient to update weights.
- Sequence to sequence loss and token classification loss later in this module are also cross entropy on different targets.
- Preference losses at the end of this module use a log sigmoid, which is binary cross entropy on preference pairs.

### 5.3 Scalability considerations

For language models the expensive part is the logits tensor of shape batch × sequence length × vocabulary. With a 128K vocabulary, 8 sequences of 4,096 tokens already produce about 4 billion logit values, which is 8 GB in bf16 before gradients. Fused and chunked cross entropy kernels such as Liger Kernel and Cut Cross Entropy avoid materialising the full tensor and save a lot of memory.

### 5.4 Where it fits in production

Every classification and language model training pipeline reports cross entropy as its main training and validation loss. Perplexity, the exponential of that loss, is a common way to report it for language models.

---

## 6. Examples

### 6.1 Beginner example

Three predictions for the same example whose true class is 0. The loss for a confident wrong answer is about 28 times larger than for a confident correct one.

```python
import math

def cross_entropy(probs, true_index):
    return -math.log(probs[true_index])

true_index = 0
cases = {
    "confident and correct": [0.90, 0.05, 0.05],
    "unsure":                [0.40, 0.30, 0.30],
    "confident but wrong":   [0.05, 0.05, 0.90],
}
for name, probs in cases.items():
    print(f"{name:<22} p(true)={probs[true_index]:.2f}  loss={cross_entropy(probs, true_index):.3f}")

# Output:
# confident and correct  p(true)=0.90  loss=0.105
# unsure                 p(true)=0.40  loss=0.916
# confident but wrong    p(true)=0.05  loss=2.996
```

### 6.2 Intermediate example

A language model predicting the next token out of a 32,000 token vocabulary. An untrained model starts near ln(32000) ≈ 10.37, which is why a model trained from scratch starts around 10 to 11, while a pretrained model starts far lower. Perplexity converts loss back into an intuitive number.

```python
import math
import torch
import torch.nn.functional as F

vocab_size = 32000
print(f"Loss of a model that guesses uniformly: ln({vocab_size}) = {math.log(vocab_size):.2f}")

torch.manual_seed(0)
logits = torch.randn(4, vocab_size)
targets = torch.tensor([17, 512, 9001, 31999])
loss = F.cross_entropy(logits, targets)
print(f"Loss of random logits: {loss.item():.2f}")
print(f"Perplexity = exp(loss) = {math.exp(2.0):.2f} when loss is 2.0")

# Output:
# Loss of a model that guesses uniformly: ln(32000) = 10.37
# Loss of random logits: 11.31
# Perplexity = exp(loss) = 7.39 when loss is 2.0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> While fine-tuning a support bot, a team sees training loss drop from 1.9 to 0.3 while validation loss starts rising after the second epoch. Cross entropy on the validation set is their early stopping signal, and they keep the checkpoint from the end of epoch two.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script computes cross entropy from logits by hand with log softmax, checks it against PyTorch's F.cross_entropy, shows the common double softmax bug, and uses ignore_index and label_smoothing.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
logits = torch.randn(5, 3)
targets = torch.tensor([0, 2, 1, 1, 0])

log_probs = logits - torch.logsumexp(logits, dim=-1, keepdim=True)
manual = -log_probs[torch.arange(len(targets)), targets].mean()

builtin = F.cross_entropy(logits, targets)
wrong = F.cross_entropy(F.softmax(logits, dim=-1), targets)

print(f"manual log-softmax loss : {manual.item():.4f}")
print(f"F.cross_entropy(logits)  : {builtin.item():.4f}")
print(f"softmax applied twice    : {wrong.item():.4f}")

labels_with_padding = torch.tensor([0, 2, -100, 1, -100])
masked = F.cross_entropy(logits, labels_with_padding, ignore_index=-100)
print(f"loss ignoring -100 labels: {masked.item():.4f}")

smoothed = F.cross_entropy(logits, targets, label_smoothing=0.1)
print(f"with label smoothing 0.1 : {smoothed.item():.4f}")

# Output:
# manual log-softmax loss : 1.3412
# F.cross_entropy(logits)  : 1.3412
# softmax applied twice    : 1.1054
# loss ignoring -100 labels: 1.3006
# with label smoothing 0.1 : 1.3582
```

### 7.2 Code explanation

- logits − logsumexp(logits) is a stable log softmax; picking the true label's value and averaging the negatives gives the loss.
- F.cross_entropy gives the same value because it does log softmax and NLL internally on raw logits.
- Passing softmax probabilities into F.cross_entropy applies softmax twice. The loss looks plausible but is squashed towards ln(3) ≈ 1.10 and the gradients become tiny, so training stalls.
- ignore_index=-100 drops masked positions from the average, which is how padding and prompt tokens are skipped in LLM training.
- label_smoothing=0.1 moves 10% of the target probability to the other classes, which slightly raises the loss but can reduce overconfidence.

### 7.3 Best coding practices

- Pass raw logits to F.cross_entropy or nn.CrossEntropyLoss; never apply softmax first.
- Use ignore_index=-100 for positions that should not count, which matches the Hugging Face convention.
- Compute the loss in float32 even when the model runs in bf16, which frameworks usually do for you.
- Compare your starting loss with ln(number of classes) as a quick sanity check.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: nn.CrossEntropyLoss and F.cross_entropy, with ignore_index, label_smoothing, weight and reduction options.
- Hugging Face Transformers: models return a cross entropy loss automatically when you pass labels.
- Liger Kernel and Cut Cross Entropy: memory efficient cross entropy kernels for large vocabularies.

### 8.2 Frameworks

JAX users get the same loss from optax.softmax_cross_entropy_with_integer_labels, and Keras provides SparseCategoricalCrossentropy. All of them take logits or have a from_logits option.

### 8.3 Tools

Weights & Biases and TensorBoard plot training and validation loss curves; logging perplexity next to loss makes language model runs easier to read.

### 8.4 When to use each

Use cross entropy for any single label classification and for next token prediction. For multi label problems, where several classes can be true at once, use binary cross entropy with logits (BCEWithLogitsLoss) instead.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple, stable gradient (probabilities − targets) that stays strong while the prediction is wrong.
- It is a proper scoring rule, so it is minimised only when predicted probabilities match the true ones.
- It directly corresponds to maximum likelihood training.

### 9.2 Drawbacks

- Lower loss does not always mean better task quality; accuracy, exact match or human ratings can disagree.
- It is sensitive to noisy labels because a wrong label is treated as certain truth.
- Large neural networks trained with it can still end up overconfident, so calibration may need checking.
- With very large vocabularies the logits tensor is a major memory cost.

### 9.3 Trade-offs

Cross entropy gives a clean, well behaved training signal at the cost of some sensitivity to label noise. Label smoothing or cleaner data are the usual fixes.

### 9.4 Common mistakes

- Applying softmax before nn.CrossEntropyLoss, which makes training stall.
- Passing one hot float labels where class indices are expected, or the wrong tensor shape (for sequences PyTorch wants batch × classes × length, or flattened logits).
- Forgetting to mask padding, so the model is trained to predict pad tokens.
- Reading a low training loss as success without checking validation loss.

---

## 10. Best Practices

### 10.1 Industry standards

Teams use the built-in numerically stable implementation, mask ignored positions with -100 and report validation loss or perplexity with every checkpoint.

### 10.2 Optimization techniques

Track cross entropy together with task metrics such as accuracy, F1 or exact match, since loss alone does not capture everything that matters.

### 10.3 Performance recommendations

Watch for a growing gap between training and validation loss, a common sign of overfitting. On large vocabularies, switch to a fused cross entropy kernel if the logits are the memory bottleneck.

---

## 11. Real Company Usage

### 11.1 Google

Google's T5 and PaLM papers train with cross entropy on next token or span targets, and Google's Gemma models are trained the same way.

### 11.2 OpenAI

OpenAI's GPT papers describe training language models by maximising the likelihood of the next token, which is minimising cross entropy.

### 11.3 Meta

Meta's Llama papers report training loss as next token cross entropy, and Meta's torchtune fine-tuning recipes use cross entropy loss by default.

### 11.4 Hugging Face

Every causal and sequence classification model in Hugging Face Transformers computes cross entropy internally when labels are passed, ignoring positions labelled -100.

### 11.5 LinkedIn

LinkedIn open sourced Liger Kernel in 2024, which includes a fused linear plus cross entropy kernel that cuts the memory used by the loss on large vocabularies.

### 11.6 Apple

Apple researchers published Cut Cross Entropy in 2024, a method that computes the loss without storing the full logits matrix.

### 11.7 Production architecture

A typical production pipeline logs training loss every few steps, computes validation loss and perplexity at each checkpoint, and keeps the checkpoint with the best validation loss.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that computes cross entropy by hand and with PyTorch, and visualises how loss changes as the probability on the true class goes from 0.01 to 0.99.

### 12.2 Step-by-step implementation

1. Implement −log(p) and plot it for p from 0.01 to 0.99.
2. Implement log softmax with logsumexp and check it against F.cross_entropy on random logits.
3. Reproduce the double softmax bug and train a tiny classifier with and without it to see the difference.
4. Add ignore_index and label_smoothing and observe how the loss changes.

### 12.3 Production-ready approach

In production, use the framework loss on raw logits, mask with -100, log loss and perplexity for both training and validation, and sanity check the first step against ln(number of classes).

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is applying softmax in the model and then using nn.CrossEntropyLoss, which applies it again. Another is wrong tensor shapes for sequence data, which can either raise an error or silently compute the loss over the wrong dimension.

### 13.2 Debugging techniques

Check the loss at step 0. It should be close to ln(C) for an untrained head. If it is stuck near ln(C) and barely moves, look for double softmax; if it is NaN, look for log of zero in a custom loss or bad inputs.

### 13.3 Monitoring

Track training and validation loss together, plus perplexity for language models, to catch overfitting early.

### 13.4 Logging

Log loss at regular step intervals, the number of non masked tokens or examples in each batch and the validation loss at every checkpoint.

### 13.5 Security

Review custom loss code carefully, since a silent bug here produces a model that looks trained but behaves badly. Keep the masking rules in tests.

### 13.6 Cost optimization

A quick step 0 sanity check against ln(C) catches broken loss code in seconds instead of after hours of wasted GPU time.

---

## 14. Summary

### 14.1 Key takeaways

- Cross entropy is −log of the probability the model gives to the true label, averaged over examples.
- It punishes confident wrong answers far more than unsure ones.
- Frameworks take raw logits and compute a stable log softmax internally.
- A uniform guess over C classes gives loss ln(C); perplexity is exp(loss).

### 14.2 Important points to remember

- Never apply softmax before F.cross_entropy.
- Use ignore_index=-100 for positions that should not count.
- Track validation loss and task metrics, not training loss alone.
- The next lesson covers causal language modeling loss, which applies cross entropy to every next token prediction.

### 14.3 Quick revision

Cross entropy loss is the negative log probability of the true label, computed from logits with a stable log softmax. It punishes confident mistakes, starts near ln(C) for an untrained model and is the base of every loss in this module. The next lesson covers causal language modeling loss, which applies cross entropy to every next token prediction.

