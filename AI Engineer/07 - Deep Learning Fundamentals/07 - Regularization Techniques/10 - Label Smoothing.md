# Label Smoothing

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/label-smoothing

The previous lesson covered data augmentation that regularizes by varying the input data. Label smoothing takes a related but different approach regularizing by softening the target labels instead.

![A hard label of exactly zero or one softened slightly toward the middle reducing overconfident predictions](../images/label-smoothing/1785843147872-376249153.png)

*This is exactly what label smoothing does: it softens hard labels slightly so the model does not become overconfident.*

---

## 1. Introduction

### 1.1 What is it?

Label smoothing replaces a hard one hundred percent correct label with a softer target. The correct class keeps most of the probability and a small share ε is spread evenly over all the classes.

### 1.2 Why does it exist?

Label smoothing exists because training a model to be perfectly one hundred percent confident can make it overconfident and less well calibrated on new data.

### 1.3 Why should you learn it?

Label smoothing is a simple low-cost technique used in many modern classification architectures to improve calibration and generalization.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A forecaster who always claims one hundred percent certainty about tomorrow's weather will eventually be proven overconfident and wrong. A forecaster who leaves a small margin for uncertainty tends to be more trustworthy over time. Label smoothing teaches a model to leave this same small margin.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their classification model is often extremely confident even when wrong making its confidence scores unreliable for downstream decisions. Label smoothing directly helps by discouraging this kind of overconfidence.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without label smoothing a model trained with hard labels can become overconfident that hurts both generalization and the usefulness of its confidence scores.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hard label | A target where the correct class gets one hundred percent probability |
| Soft label | A target where the correct class gets most but not all of the probability |
| Calibration | How well a model's confidence scores match its actual accuracy |
| Smoothing factor | A hyperparameter controlling how much probability is redistributed away from the correct class |

### 3.2 Fundamental principles

A hard label gives the correct class one hundred percent and every other class zero percent. Label smoothing mixes this hard label with a uniform distribution: soft target = (1 − ε) × hard target + ε / K where K is the number of classes and ε is the smoothing factor.

Dry run with K = 5 classes and ε = 0.1: every class first gets 0.1 / 5 = 0.02. The correct class gets 0.9 + 0.02 = 0.92 and each of the four other classes gets 0.02. The total is still 1. This is the formula PyTorch and Keras use. Some papers instead spread ε only over the wrong classes (correct class 0.9 and others 0.025) and the effect is nearly the same.

![A hard label giving one class one hundred percent making the model overconfident versus a soft label giving the correct class most probability and others a small share keeping the model slightly less overconfident](../images/label-smoothing/1785762858430-546116606.png)

*This small deliberate softening is the entire mechanism behind label smoothing.*

### 3.3 Important components

- The smoothing factor controlling how much probability moves away from the correct class.
- Cross entropy loss covered earlier in this course that label smoothing modifies indirectly through its target.
- Calibration the model property label smoothing aims to improve.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a smoothing factor ε such as 0.1.
> - Multiply the one hot label by (1 − ε).
> - Add ε / K to every class so the target still sums to 1.
> - Train with the normal cross entropy loss covered earlier in this course against this soft target.

### 4.2 Internal processing

The loss formula stays the same and only the target changes. With a hard label the loss keeps falling as the correct logit grows so the model is rewarded for pushing it toward infinity. With a soft label the wrong classes still expect a little probability so very extreme logits are punished. The best logits become finite and the gap between the correct logit and the others settles at a moderate value.

### 4.3 Data flow

Original hard labels flow through a smoothing step before reaching the loss function so the model always trains against these softened targets rather than the original hard ones.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Cross entropy loss compares a prediction to its target label. Label smoothing changes the target label itself keeping the same loss function but giving it a softer target to compare against.

![Cross entropy loss comparing a prediction to a target label label smoothing changing the target label itself resulting in the same loss function with a softer target](../images/label-smoothing/1785762859897-596146339.png)

*This connection to cross entropy loss covered earlier in this course shows exactly where label smoothing fits into the training process.*

### 5.2 Component interaction

- Label smoothing modifies the target used by cross entropy loss covered earlier in this course without changing the loss formula itself.
- It complements data augmentation covered in the previous lesson. Mixup and CutMix from that lesson also produce soft labels so they are often used with a smaller ε or none.
- Weight decay covered next goes back to the weights and shrinks them inside the optimizer update.

### 5.3 Scalability considerations

Label smoothing adds essentially no extra computational cost since it only requires a simple adjustment to the target values before computing the loss.

### 5.4 Where it fits in production

Label smoothing is used in several production image classification and language model architectures especially where calibrated confidence matters.

---

## 6. Examples

### 6.1 Beginner example

Build the soft target by hand for a five class problem and check that it gives the same loss as PyTorch's built in option.

```python
import torch
import torch.nn.functional as F

num_classes = 5
epsilon = 0.1
target = torch.tensor([2])

hard = F.one_hot(target, num_classes).float()
soft = hard * (1 - epsilon) + epsilon / num_classes
print("Hard target:", hard[0].tolist())
print("Soft target:", [round(v, 3) for v in soft[0].tolist()])

logits = torch.tensor([[0.5, 1.0, 3.0, -0.5, 0.2]])
manual = -(soft * F.log_softmax(logits, dim=1)).sum()
built_in = F.cross_entropy(logits, target, label_smoothing=epsilon)
print("Manual soft target loss:", round(manual.item(), 4))
print("Built in label_smoothing:", round(built_in.item(), 4))
```

```text
Hard target: [0.0, 0.0, 1.0, 0.0, 0.0]
Soft target: [0.02, 0.02, 0.92, 0.02, 0.02]
Manual soft target loss: 0.4848
Built in label_smoothing: 0.4848
```

The correct class gets 0.92 and the rest get 0.02 each exactly as in the dry run above. The manual loss and the built in loss match so label_smoothing is nothing more than this soft target.

### 6.2 Intermediate example

Now check calibration. A small network is trained on 600 noisy four class examples with three smoothing values. Calibration error here is the expected calibration error: predictions are grouped by confidence and we measure how far confidence is from actual accuracy in each group (lower is better).

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(3000, 20)
true_logits = X @ torch.randn(20, 4)
y = torch.distributions.Categorical(logits=0.6 * true_logits).sample()
X_train, y_train, X_val, y_val = X[:600], y[:600], X[600:], y[600:]

def calibration_error(probs, labels, bins=10):
    confidence, predicted = probs.max(dim=1)
    correct = (predicted == labels).float()
    error = 0.0
    for i in range(bins):
        in_bin = (confidence > i / bins) & (confidence <= (i + 1) / bins)
        if in_bin.any():
            gap = (correct[in_bin].mean() - confidence[in_bin].mean()).abs()
            error += in_bin.float().mean() * gap
    return float(error)

for smoothing in [0.0, 0.1, 0.2]:
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(20, 128), nn.ReLU(), nn.Linear(128, 4))
    optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
    loss_fn = nn.CrossEntropyLoss(label_smoothing=smoothing)
    for epoch in range(300):
        optimizer.zero_grad()
        loss_fn(model(X_train), y_train).backward()
        optimizer.step()
    with torch.no_grad():
        probs = model(X_val).softmax(dim=1)
    accuracy = (probs.argmax(dim=1) == y_val).float().mean().item()
    confidence = probs.max(dim=1).values.mean().item()
    print(f"smoothing={smoothing}: accuracy {accuracy:.3f}  avg confidence {confidence:.3f}  calibration error {calibration_error(probs, y_val):.3f}")
```

```text
smoothing=0.0: accuracy 0.694  avg confidence 0.811  calibration error 0.118
smoothing=0.1: accuracy 0.678  avg confidence 0.708  calibration error 0.040
smoothing=0.2: accuracy 0.658  avg confidence 0.633  calibration error 0.028
```

Without smoothing the model says it is 81 percent sure on average while it is right only 69 percent of the time. That is overconfidence. With ε = 0.1 the average confidence drops to 71 percent which is close to the 68 percent accuracy and calibration error falls from 0.118 to 0.040. Accuracy dipped a little on this small noisy task. On large image and translation tasks label smoothing often improves accuracy slightly so always measure both.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Image classifiers such as Inception v3 and DeiT and the original Transformer for translation all trained with ε = 0.1. torchvision's ImageNet training recipes also pass label smoothing 0.1.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example with PyTorch's built in option. It compares the loss with and without smoothing and shows what happens to a very confident correct prediction.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
logits = torch.randn(8, 5)
targets = torch.randint(0, 5, (8,))

plain = nn.CrossEntropyLoss()
smooth = nn.CrossEntropyLoss(label_smoothing=0.1)
print("Loss without smoothing:", round(plain(logits, targets).item(), 4))
print("Loss with smoothing:   ", round(smooth(logits, targets).item(), 4))

perfect = torch.full((1, 5), -20.0)
perfect[0, 2] = 20.0
label = torch.tensor([2])
print("Very confident correct answer, no smoothing:", round(plain(perfect, label).item(), 4))
print("Very confident correct answer, smoothing:   ", round(smooth(perfect, label).item(), 4))
```

```text
Loss without smoothing: 1.8913
Loss with smoothing:    1.8993
Very confident correct answer, no smoothing: 0.0
Very confident correct answer, smoothing:    3.2
```

### 7.2 Code explanation

- label_smoothing=0.1 in CrossEntropyLoss builds the soft target internally so you still pass plain class indices.
- On random logits the two losses are close.
- For a hugely confident correct prediction the plain loss is 0 but the smoothed loss is 3.2. Each of the four wrong classes expects 0.02 probability and gets almost none (log probability about −40) so 4 × 0.02 × 40 = 3.2. This is the push against overconfidence.
- Because of this the smoothed training loss never reaches zero. Compare runs with the same ε only.

### 7.3 Best coding practices

- Start with ε = 0.1 and adjust based on validation accuracy and calibration.
- Use the built in label_smoothing argument rather than building soft target tensors by hand.
- Report validation loss without smoothing so it is comparable across experiments.
- Avoid label smoothing on a teacher model you plan to use for knowledge distillation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: the label_smoothing argument of nn.CrossEntropyLoss and F.cross_entropy.
- Keras: label_smoothing in CategoricalCrossentropy and BinaryCrossentropy.

### 8.2 Frameworks

Both PyTorch and Keras use the (1 − ε) × hard + ε / K formula. For binary labels Keras smooths 1 to 1 − ε/2 and 0 to ε/2. PyTorch BCEWithLogitsLoss has no option so you smooth the 0 and 1 targets yourself.

### 8.3 Tools

Calibration analysis tools can compare model confidence against actual accuracy to check whether label smoothing is improving calibration.

### 8.4 When to use each

Use label smoothing for classification tasks where confidence calibration matters or where a model tends to become overconfident.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves confidence calibration making predicted probabilities more trustworthy.
- Adds essentially no extra computational cost.

### 9.2 Drawbacks

- Too much smoothing can reduce accuracy by making the model less decisive.
- Müller and others (Google Brain 2019) showed that teachers trained with label smoothing make worse teachers for knowledge distillation because the smoothing erases information about which wrong classes are similar.
- Confidence scores are pulled down so any downstream thresholds must be retuned.

### 9.3 Trade-offs

Label smoothing trades a small amount of decisiveness for improved calibration and often slightly better generalization at essentially no extra computational cost.

### 9.4 Common mistakes

- Using too large a smoothing factor that can noticeably hurt accuracy.
- Applying label smoothing to a regression task where it does not apply.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses a small smoothing factor commonly around 0.1 for classification tasks where calibration matters.

### 10.2 Optimization techniques

Compare calibration and accuracy with and without label smoothing to confirm it is providing a genuine benefit for the specific task.

### 10.3 Performance recommendations

Combine label smoothing with other regularization techniques from this module for a well-rounded approach to reducing overfitting.

---

## 11. Real Company Usage

### 11.1 Google Inception v3

Label smoothing was introduced in Google's 2015 paper Rethinking the Inception Architecture for Computer Vision. With ε = 0.1 on ImageNet it reported about 0.2 percent better top 1 error.

### 11.2 Google Transformer

Attention Is All You Need (2017) used ε = 0.1. The authors note it made perplexity worse because the model learns to be less sure but it improved BLEU score and accuracy.

### 11.3 Google Brain research

The 2019 paper When Does Label Smoothing Help by Müller and Kornblith and Hinton showed better calibration with label smoothing and also the distillation drawback above.

### 11.4 Meta DeiT

Meta AI's DeiT vision transformers trained with label smoothing 0.1 together with strong data augmentation.

### 11.5 Production architecture

In production label smoothing is one line in the training loss. Inference is unchanged. Teams that use confidence scores for decisions such as sending low confidence cases to a human still check calibration after training and may add temperature scaling.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a classifier with and without label smoothing and compare their confidence calibration on a held-out test set.

### 12.2 Step-by-step implementation

1. Train a classification model using standard hard labels.
2. Train an identical model using label smoothing with a smoothing factor of 0.1.
3. Compare the confidence scores of both models on a set of test examples including some the models get wrong.
4. Discuss whether the label-smoothed model produced more reasonable confidence scores.

### 12.3 Production-ready approach

A production-ready approach applies a small amount of label smoothing by default for classification tasks where confidence calibration matters.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is comparing the training loss of a smoothed run with an unsmoothed run and concluding the smoothed model is worse. The smoothed loss has a higher floor so compare accuracy and validation loss computed without smoothing instead. Another is applying label smoothing on top of Mixup soft labels and over smoothing.

### 13.2 Debugging techniques

If accuracy drops after adding label smoothing try reducing the smoothing factor before removing it entirely.

### 13.3 Monitoring

Monitor both accuracy and calibration metrics together when evaluating the effect of label smoothing.

### 13.4 Logging

Log the smoothing factor used for each training run alongside accuracy and calibration results.

### 13.5 Security

Label smoothing has no special security risk. Lower raw confidence can change thresholds used in fraud or content moderation systems so retune those thresholds after switching it on.

### 13.6 Cost optimization

Label smoothing adds no meaningful extra computational cost making it a cheap technique to try for improved calibration.

---

## 14. Summary

### 14.1 Key takeaways

- Label smoothing replaces hard one hundred percent labels with softened targets.
- It improves confidence calibration and can reduce overfitting.
- It works by modifying the target used in cross entropy loss covered earlier in this course.

### 14.2 Important points to remember

- Only use label smoothing for classification tasks not regression.
- Start with a small smoothing factor such as 0.1.
- The next lesson covers weight decay which shrinks weights directly inside the optimizer update.

### 14.3 Quick revision

Label smoothing mixes each hard label with a uniform distribution so the correct class gets (1 − ε) + ε / K and every other class gets ε / K. This stops the model from chasing infinite confidence and improves calibration. The next lesson covers weight decay which shrinks weights directly inside the optimizer update.

