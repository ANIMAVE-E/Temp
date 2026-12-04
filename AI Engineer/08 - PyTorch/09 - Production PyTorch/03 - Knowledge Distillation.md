# Knowledge Distillation

*AI Engineer › PyTorch › Production PyTorch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/knowledge-distillation

This module continues with production techniques for making models practical to deploy. This lesson covers knowledge distillation. A small fast student model is trained to copy the behaviour of a large accurate teacher model. The student keeps most of the teacher's accuracy at a fraction of the cost.

![A large accurate teacher model knowledge distillation training a small student to mimic its behavior resulting in compact student model nearly as accurate far cheaper](../images/knowledge-distillation/1785936718163-146021766.png)

*This is exactly what knowledge distillation does: transferring what a large accurate model has learned into a much smaller cheaper model.*

---

## 1. Introduction

### 1.1 What is it?

Knowledge distillation trains a small student model to match the full output probabilities of a large teacher model instead of learning only from the hard labels. The idea was popularised by Hinton and Vinyals and Dean in their 2015 paper Distilling the Knowledge in a Neural Network. The result is a compact model that is often close to the teacher in accuracy.

Why do the teacher's probabilities help? A hard label for a photo of a cat only says cat. The teacher might say cat 0.90 and dog 0.08 and car 0.02. That tells the student that cats look a bit like dogs and nothing like cars. Hinton called this extra information dark knowledge. It gives the student a richer training signal per example than a single correct answer.

### 1.2 Why does it exist?

Knowledge distillation exists because a large highly accurate model is often too slow or expensive to deploy at scale while training a small model from scratch on raw labels alone typically loses meaningful accuracy.

### 1.3 Why should you learn it?

This builds on quantization and pruning covered earlier in this module. Those shrink an existing model. Distillation is a different tool because the student can have a completely different and smaller architecture. Many small open models that you will use as an AI engineer such as DistilBERT were made this way.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An experienced expert mentoring a junior colleague sharing not just correct answers but the full reasoning behind them helps that junior colleague learn far faster than working from a plain answer key alone. Knowledge distillation gives a small model that same rich mentored learning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's highly accurate model was too slow and expensive to run for every real-time request but a smaller model trained from scratch performed noticeably worse. Using knowledge distillation training the small model to mimic the large one's rich outputs closed most of that accuracy gap while keeping the fast cheap inference the smaller model provided.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Quantization and pruning both covered earlier in this module shrink an existing model directly. Knowledge distillation instead trains a genuinely new smaller model to mimic a larger one useful whenever a completely different more compact architecture is actually preferred for deployment.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Teacher model | The large accurate model whose behaviour a smaller model learns to copy |
| Student model | The smaller faster model being trained to match the teacher's outputs |
| Soft labels | The teacher's full output probabilities which carry more information than one correct class |
| Temperature (T) | A number that divides the logits before softmax. T above 1 flattens the probabilities so small differences between wrong classes become visible |
| Distillation loss | Usually the KL divergence between the student's and teacher's softened probabilities multiplied by T squared |

### 3.2 Fundamental principles

Training a small model from scratch relies on hard labels alone. Knowledge distillation lets the small model learn from the teacher's softened probabilities as well. The total loss is a weighted mix: alpha times the distillation loss plus one minus alpha times the normal cross entropy with the true labels.

![Training a small model from scratch on raw labels alone compared with knowledge distillation having the small model learn from the teacher's rich outputs](../images/knowledge-distillation/1785936720872-238417918.png)

*This comparison shows exactly what distillation adds: richer more informative training signal than plain labels alone can provide.*

### 3.3 Important components

- The teacher model a large accurate model whose behavior serves as the training target.
- The student model a smaller architecture being trained to mimic that behavior.
- Soft labels the teacher's full output probabilities giving richer signal than a single correct answer alone.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train or obtain a large accurate teacher model.
> - Run the teacher on training data recording its full output probabilities.
> - Train a smaller student model to match the teacher's outputs.
> - The compact student model is deployed nearly matching teacher accuracy.

### 4.2 Internal processing

You obtain a teacher model run it on training data recording its full output train a smaller student to match those outputs and the student then deploys nearly matching teacher accuracy.

![Training or obtaining a large accurate teacher model running the teacher on training data recording its full output probabilities training a smaller student model to match the teacher's outputs compact student model deployed nearly matching teacher accuracy](../images/knowledge-distillation/1785936724636-370674166.png)

*This flow is exactly the practical process behind training a student model through knowledge distillation.*

### 4.3 Data flow

There are three reasons to use knowledge distillation instead of just deploying the large model. The student is much smaller and faster. It often beats an equally small model trained only on labels. It cuts inference cost a lot while keeping most of the accuracy.

Two details matter in the loss. First the teacher logits are divided by the temperature T before softmax and so are the student logits. Second the KL divergence term is multiplied by T squared. Dividing by T shrinks the gradients by roughly T squared so this factor keeps the soft loss on the same scale as the hard loss when you change T. Typical temperatures are between 2 and 5. The teacher is always run in eval mode with gradients off because only the student is being trained.

![Why use knowledge distillation instead of just deploying the large model including producing a much smaller faster model for deployment student often outperforming an equally small model trained alone and cutting inference cost significantly while keeping most of the accuracy](../images/knowledge-distillation/1785936726825-580977436.png)

*Recognizing these benefits together is exactly what a developer needs to see why knowledge distillation is a valuable technique for practical large-scale deployment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A large accurate model too expensive for real-time deployment has a small student model trained to mimic the teacher's rich outputs. That student deploys in place of the original large teacher delivering fast cheap inference at nearly the same accuracy.

![A large accurate model too expensive for real-time deployment small student model trained to mimic the teacher's rich outputs student deployed in place of the original large teacher fast cheap inference at nearly the same accuracy as the teacher](../images/knowledge-distillation/1785936728712-451464740.png)

*This end-to-end view is exactly how knowledge distillation fits into a real deployment needing both accuracy and efficiency.*

### 5.2 Component interaction

- The next lesson covers profiling measuring exactly where a model spends its time and memory.
- This builds on quantization and pruning both covered earlier in this module.
- It also connects to serving models covered in the Model Saving & Deployment module since a distilled student is often specifically what gets deployed there.

### 5.3 Scalability considerations

A distilled student model scales inference far better than the original teacher handling many more requests within the same compute budget.

### 5.4 Where it fits in production

Production teams use knowledge distillation specifically when a large accurate model exists but a much smaller faster model is needed for real-time or resource-constrained deployment.

---

## 6. Examples

### 6.1 Beginner example

Training a large teacher and a tiny student on a synthetic four class problem. The student has about 180 times fewer parameters but keeps most of the teacher's accuracy.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
X, y = make_classification(n_samples=3000, n_features=20, n_informative=12, n_classes=4, n_clusters_per_class=2, random_state=0)
X_tr, X_te, y_tr, y_te = train_test_split(X, y, test_size=0.3, random_state=0)
X_tr, X_te = torch.tensor(X_tr, dtype=torch.float32), torch.tensor(X_te, dtype=torch.float32)
y_tr, y_te = torch.tensor(y_tr), torch.tensor(y_te)


def make_teacher():
    return nn.Sequential(nn.Linear(20, 256), nn.ReLU(), nn.Linear(256, 256), nn.ReLU(), nn.Linear(256, 4))


def make_student():
    return nn.Sequential(nn.Linear(20, 16), nn.ReLU(), nn.Linear(16, 4))


def accuracy(model):
    model.eval()
    with torch.inference_mode():
        return (model(X_te).argmax(dim=1) == y_te).float().mean().item()


def train(model, loss_fn, epochs=200):
    opt = torch.optim.Adam(model.parameters(), lr=0.01)
    for _ in range(epochs):
        model.train()
        opt.zero_grad()
        loss = loss_fn(model(X_tr))
        loss.backward()
        opt.step()
    return model


def kd_loss(student_logits, teacher_logits, labels, T=4.0, alpha=0.7):
    soft = F.kl_div(F.log_softmax(student_logits / T, dim=1), F.softmax(teacher_logits / T, dim=1), reduction="batchmean") * T * T
    hard = F.cross_entropy(student_logits, labels)
    return alpha * soft + (1 - alpha) * hard


teacher = train(make_teacher(), lambda out: F.cross_entropy(out, y_tr))
teacher.eval()
with torch.inference_mode():
    teacher_logits = teacher(X_tr)

student = train(make_student(), lambda out: kd_loss(out, teacher_logits, y_tr))

count = lambda m: sum(p.numel() for p in m.parameters())
print(f"Teacher: {count(teacher)} parameters, test accuracy {accuracy(teacher):.3f}")
print(f"Student: {count(student)} parameters, test accuracy {accuracy(student):.3f}")

# Output:
# Teacher: 72196 parameters, test accuracy 0.849
# Student: 404 parameters, test accuracy 0.813
```

### 6.2 Intermediate example

Comparing a distilled student against an identical student trained only on labels. Here only 200 examples have labels. The teacher can still produce soft labels for all 2100 training inputs so the distilled student learns from a much larger transfer set. This is where distillation shines most. When both students see the same fully labelled data the gap is often small so always measure it.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
X, y = make_classification(n_samples=3000, n_features=20, n_informative=12, n_classes=4, n_clusters_per_class=2, random_state=0)
X_tr, X_te, y_tr, y_te = train_test_split(X, y, test_size=0.3, random_state=0)
X_tr, X_te = torch.tensor(X_tr, dtype=torch.float32), torch.tensor(X_te, dtype=torch.float32)
y_tr, y_te = torch.tensor(y_tr), torch.tensor(y_te)


def make_teacher():
    return nn.Sequential(nn.Linear(20, 256), nn.ReLU(), nn.Linear(256, 256), nn.ReLU(), nn.Linear(256, 4))


def make_student():
    return nn.Sequential(nn.Linear(20, 16), nn.ReLU(), nn.Linear(16, 4))


def accuracy(model):
    model.eval()
    with torch.inference_mode():
        return (model(X_te).argmax(dim=1) == y_te).float().mean().item()


def train(model, loss_fn, inputs, epochs=200):
    opt = torch.optim.Adam(model.parameters(), lr=0.01)
    for _ in range(epochs):
        model.train()
        opt.zero_grad()
        loss = loss_fn(model(inputs))
        loss.backward()
        opt.step()
    return model


teacher = train(make_teacher(), lambda out: F.cross_entropy(out, y_tr), X_tr)
teacher.eval()
with torch.inference_mode():
    teacher_logits = teacher(X_tr)

X_small, y_small = X_tr[:200], y_tr[:200]


T = 4.0


def distill_on_transfer_set(out):
    soft = F.kl_div(F.log_softmax(out / T, dim=1), F.softmax(teacher_logits / T, dim=1), reduction="batchmean") * T * T
    hard = F.cross_entropy(out[:200], y_small)
    return 0.7 * soft + 0.3 * hard


print(f"Teacher test accuracy: {accuracy(teacher):.3f}")
for seed in [1, 2, 3]:
    torch.manual_seed(seed)
    baseline = train(make_student(), lambda out: F.cross_entropy(out, y_small), X_small)
    torch.manual_seed(seed)
    distilled = train(make_student(), distill_on_transfer_set, X_tr)
    print(f"Seed {seed}: labels only {accuracy(baseline):.3f} | distilled {accuracy(distilled):.3f}")

# Output:
# Teacher test accuracy: 0.849
# Seed 1: labels only 0.639 | distilled 0.799
# Seed 2: labels only 0.646 | distilled 0.802
# Seed 3: labels only 0.660 | distilled 0.793
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team distills a large highly accurate language model into a much smaller student model deploying that student for real-time mobile inference while retaining most of the original teacher's accuracy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the standard distillation loss on its own with a small demo. It shows how temperature softens the teacher's probabilities.

```python
import torch
import torch.nn.functional as F


def distillation_loss(student_logits, teacher_logits, true_labels, temperature=2.0, alpha=0.5):
    soft_teacher = F.softmax(teacher_logits / temperature, dim=1)
    soft_student = F.log_softmax(student_logits / temperature, dim=1)
    distill_loss = F.kl_div(soft_student, soft_teacher, reduction="batchmean") * temperature ** 2
    hard_loss = F.cross_entropy(student_logits, true_labels)
    return alpha * distill_loss + (1 - alpha) * hard_loss


if __name__ == "__main__":
    teacher_logits = torch.tensor([[4.0, 1.0, 0.5], [0.2, 3.5, 1.0], [0.1, 0.3, 5.0], [1.0, 2.5, 2.0]])
    true_labels = torch.tensor([0, 1, 2, 1])

    print("Teacher probabilities at T=1:", [round(v, 3) for v in F.softmax(teacher_logits[0], dim=0).tolist()])
    print("Teacher probabilities at T=2:", [round(v, 3) for v in F.softmax(teacher_logits[0] / 2, dim=0).tolist()])

    student_logits = torch.zeros(4, 3, requires_grad=True)
    loss = distillation_loss(student_logits, teacher_logits, true_labels)
    loss.backward()
    print("Combined loss:", round(loss.item(), 4))
    print("Student gets gradients:", student_logits.grad is not None)

# Output:
# Teacher probabilities at T=1: [0.926, 0.046, 0.028]
# Teacher probabilities at T=2: [0.716, 0.16, 0.124]
# Combined loss: 1.1315
# Student gets gradients: True
```

### 7.2 Code explanation

- Dividing by the temperature softens the teacher's probabilities. At T=2 the wrong classes get visibly more probability so the student can learn how they relate.
- F.kl_div expects log probabilities for the student and plain probabilities for the teacher. reduction batchmean gives the mathematically correct KL average per example.
- The KL term is multiplied by temperature squared so its gradients stay on the same scale as the hard label loss.
- alpha blends learning from the teacher with learning from the true labels.

### 7.3 Best coding practices

- Tune temperature and alpha. They decide how much the student learns from the teacher versus the raw labels.
- Compute teacher outputs under torch.no_grad() or torch.inference_mode() with the teacher in eval mode.
- Always evaluate a distilled student against both the teacher and an equally sized model trained without distillation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch itself provides F.kl_div and F.cross_entropy which are all you need to write a distillation loss.
- Hugging Face Transformers covered later in the PyTorch Ecosystem module hosts many distilled models such as distilbert-base-uncased.

### 8.2 Frameworks

Model compression toolkits often combine distillation with quantization or pruning. For example a distilled student can then be quantized to int8 for even faster inference.

### 8.3 Tools

Use the same evaluation script and test set for the teacher and every student so the comparison is fair.

### 8.4 When to use each

Use knowledge distillation when you want a smaller or different architecture for deployment or when you have lots of unlabelled data the teacher can label. Use quantization or pruning when you want to shrink the existing model without training a new one.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Knowledge distillation produces a much smaller faster model genuinely suited for deployment.
- A distilled student often outperforms an equally small model trained from scratch on raw labels alone.

### 9.2 Drawbacks

- Distillation requires training an additional student model adding real extra training time and effort.
- A student model still typically loses some accuracy compared to the original larger teacher.

### 9.3 Trade-offs

Knowledge distillation trades some accuracy and extra training effort for a dramatically smaller cheaper faster deployed model.

### 9.4 Common mistakes

- Forgetting to multiply the KL term by temperature squared so changing T silently changes how much the soft loss counts.
- Passing probabilities instead of log probabilities as the first argument of F.kl_div.
- Leaving the teacher in train mode so dropout makes its soft labels noisy.
- Never comparing the distilled student against a model trained without distillation so you do not know if distillation helped.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tunes temperature and the blending weight between soft and hard labels carefully and always benchmarks the student against both the teacher and a non-distilled baseline.

### 10.2 Optimization techniques

Combine knowledge distillation with quantization or pruning covered earlier in this module for even greater deployment efficiency.

### 10.3 Performance recommendations

Choose a student architecture genuinely suited to the target deployment environment not just an arbitrarily smaller version of the teacher.

---

## 11. Real Company Usage

### 11.1 Google

The technique was popularised by the 2015 paper Distilling the Knowledge in a Neural Network by Geoffrey Hinton and Oriol Vinyals and Jeff Dean at Google. Google later reported using distillation to train the smaller Gemma 2 models.

### 11.2 Hugging Face

Hugging Face released DistilBERT in 2019. Its paper reports that it is 40 percent smaller and 60 percent faster than BERT base while keeping about 97 percent of its language understanding performance.

### 11.3 Meta

Meta said the Llama 3.2 1B and 3B models used outputs from larger Llama 3.1 models as token level targets during pre-training. This is knowledge distillation applied to large language models.

### 11.4 Microsoft

Microsoft researchers published MiniLM which distils the self attention behaviour of a large transformer into a much smaller one. MiniLM based models are widely used for sentence embeddings.

### 11.5 Huawei

Huawei Noah's Ark Lab published TinyBERT which distils BERT layer by layer into a much smaller model suited for mobile and edge devices.

### 11.6 Amazon

Amazon published research on the Alexa Teacher Model where very large models are trained once and then distilled into smaller models that are cheap enough to run in production.

### 11.7 Production architecture

A typical production architecture trains a large accurate teacher offline then distills it into a compact student deployed for real-time cost-effective inference.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small student model using knowledge distillation from a larger teacher on a sample dataset.

### 12.2 Step-by-step implementation

1. Train a larger teacher model on a small sample classification dataset.
2. Define a smaller student model with fewer parameters.
3. Train the student using a combined distillation and hard-label loss based on the teacher's outputs.
4. Compare the student's accuracy against an identical architecture trained without distillation.

### 12.3 Production-ready approach

A production-ready approach tunes distillation hyperparameters carefully benchmarks against both teacher and non-distilled baselines and chooses a student architecture matched to the deployment target.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing teacher outputs with gradients on and the teacher in train mode. This wastes memory and adds dropout noise to the soft labels. Another is leaving out the temperature squared factor.

### 13.2 Debugging techniques

When a distilled student underperforms expectations experiment with different temperature and blending weight values to find a better balance.

### 13.3 Monitoring

Monitor a distilled student's accuracy against the original teacher over time especially if the underlying data distribution shifts.

### 13.4 Logging

Log the distillation hyperparameters and resulting student accuracy supporting reproducibility and later comparison across experiments.

### 13.5 Security

Ensure both teacher and student models trained on sensitive data are handled with the same access controls throughout the distillation process.

### 13.6 Cost optimization

A distilled student model dramatically reduces inference compute cost while retaining most of the teacher's accuracy a strong return on the extra distillation training effort.

---

## 14. Summary

### 14.1 Key takeaways

- Knowledge distillation trains a small student to match a large teacher's softened output probabilities plus the true labels.
- Temperature softens probabilities and the KL term is scaled by T squared.
- It produces a much smaller faster model and helps most when a large transfer set can be labelled by the teacher.

### 14.2 Important points to remember

- Tune temperature and blending weight carefully for effective distillation.
- Always benchmark the student against both the teacher and a non-distilled baseline.
- The next lesson covers profiling measuring exactly where a model spends its time and memory.

### 14.3 Quick revision

Knowledge distillation trains a small fast student model to mimic a large accurate teacher's rich outputs capturing most of its accuracy at a fraction of the deployment cost. The next lesson covers profiling measuring exactly where a model spends its time and memory.

