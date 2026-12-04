# Transfer Learning

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/transfer-learning

The previous lesson compared fine-tuning with RAG. This lesson steps back to transfer learning which is the general idea behind all fine-tuning. Once you see why knowledge transfers from one task to another it becomes clear why a pretrained LLM can be adapted with a few thousand examples instead of trillions of tokens.

![Knowledge learned on task A reused as a starting point for task B learned faster and with less data](../images/transfer-learning/1785846238816-354159534.png)

*This is exactly what transfer learning is: reusing knowledge from one task to make learning a related task faster and cheaper.*

---

## 1. Introduction

### 1.1 What is it?

Transfer learning means training a model on a source task where data is plentiful and then reusing what it learned as the starting point for a target task where data is scarce. Fine-tuning an LLM is one form of it: the source task is next token prediction on huge web text and the target task is your support bot or classifier.

### 1.2 Why does it exist?

It exists because most useful patterns are shared across tasks. Edges and shapes help with every image task. Grammar and word meanings help with every text task. Learning them again for each new task would waste data and compute that most teams simply do not have.

### 1.3 Why should you learn it?

Almost every model you will fine-tune in this course starts from pretrained weights. Knowing what transfers and what does not helps you pick the right base model and the right amount of training and explains failures such as negative transfer and forgetting.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone who already rides a scooter in Bengaluru traffic learns to ride a motorcycle in a weekend because balance and road sense carry over. They only need to learn the clutch and gears. A person who has never ridden anything needs weeks. Transfer learning gives a model the same head start.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A small agritech startup wants to detect leaf diseases in tomato plants from phone photos. It has only 800 labelled photos. A network trained from scratch on 800 images will overfit badly. Starting from a model pretrained on millions of general images and fine-tuning it on the 800 photos gives a usable model in an afternoon on one GPU.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The earlier lesson on pretraining versus fine-tuning described the two stage recipe. Transfer learning is the reason the recipe works. The Transfer Learning module in the Deep Learning Fundamentals part of this course introduced the idea. Here we connect it directly to fine-tuning LLMs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Source task | The task with lots of data that the model is first trained on such as ImageNet classification or next token prediction |
| Target task | The new task you actually care about usually with much less data |
| Feature extraction | Freezing the pretrained layers and training only a new small head on top |
| Fine-tuning | Continuing to train some or all pretrained layers on the target data usually with a small learning rate |
| Domain shift | A difference between source and target data such as clean scans versus noisy phone photos |
| Negative transfer | When starting from a pretrained model makes the target task worse than training from scratch |
| Catastrophic forgetting | When training on the new task wipes out useful skills from the source task |

### 3.2 Fundamental principles

Training from scratch starts with random weights and must learn everything from the target data. Transfer learning starts from weights that already encode general patterns. Early layers usually hold the most general features and later layers hold the most task specific ones which is why a common recipe freezes or slows down early layers and retrains the later ones.

![Learning from scratch with no prior knowledge compared with transfer learning building on knowledge from a related task](../images/transfer-learning/1785846240924-213750812.png)

*This comparison is exactly why transfer learning is so valuable: it turns previously learned knowledge into a genuine head start.*

### 3.3 Important components

- A pretrained model whose weights carry general knowledge from the source task.
- A new task head such as a classification layer sized for the target labels.
- A transfer strategy: feature extraction or full fine-tuning or a parameter efficient method that trains only small added weights.
- A from scratch baseline so you can prove the transfer actually helped.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a pretrained model whose source data is as close as possible to your target data.
> - Replace or add the output head to match the target task.
> - With very little data freeze the pretrained layers and train only the head. With more data unfreeze some or all layers.
> - Train with a smaller learning rate than pretraining used so useful weights are nudged rather than destroyed.
> - Compare against a from scratch baseline on the same test set.

### 4.2 Internal processing

Under the hood transfer works because the pretrained weights put the model in a good region of the loss surface. Gradient descent on the small target dataset only has to make modest adjustments from there instead of searching from a random starting point.

![A model trained on task A its knowledge generalizing applied to task B learned with far less data](../images/transfer-learning/1785846242736-79811272.png)

*This flow is exactly the standard transfer learning pattern turning knowledge from one task into a genuine advantage on another.*

### 4.3 Data flow

The same principle appears everywhere: ImageNet pretrained CNNs and vision transformers in computer vision and BERT style encoders for text classification and pretrained LLMs adapted with full fine-tuning or LoRA. Speech models such as Whisper are also fine-tuned for new languages and accents in the same way.

![Transfer learning showing up in computer vision natural language processing and fine-tuning large language models](../images/transfer-learning/1785846244317-686421818.png)

*This is exactly why transfer learning matters so broadly: it is the underlying principle behind many of the most successful AI techniques in use today.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A source task with huge data produces a pretrained model. That model is shared on a hub and many teams fine-tune it on their own small target datasets. One expensive pretraining run is reused thousands of times.

![A source task producing a pretrained model knowledge transferred to a target task learned faster and cheaper](../images/transfer-learning/1785846246191-150004103.png)

*This end-to-end view is exactly how transfer learning fits within the broader model development lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers the types of fine-tuning which are the different ways to apply this transfer to LLMs.
- This builds on pretraining-vs-fine-tuning earlier in this module which described the two stage recipe that transfer learning explains.
- It also builds on domain-adaptation from the Deep Learning Fundamentals part of this course which is transfer across a data shift like the one in the code example below.

### 5.3 Scalability considerations

Transfer learning works best when the source and target are related. A model pretrained on English news transfers well to English emails and less well to Tamil legal text. When the gap is large teams first continue pretraining on unlabelled domain text which is covered in the Advanced Topics module.

### 5.4 Where it fits in production

In production almost nobody trains language or vision models from scratch. Teams choose a base model from a hub such as Hugging Face and adapt it. The real decisions are which base model and how much of it to train.

---

## 6. Examples

### 6.1 Beginner example

A retail chain fine-tunes an ImageNet pretrained image model on 2,000 shelf photos to spot empty shelves. Training from scratch on so few photos would not work.

### 6.2 Intermediate example

A legal startup fine-tunes a pretrained BERT style encoder on 5,000 labelled contract clauses to tag clause types. The encoder already understands English grammar so it only needs to learn the clause labels.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A crop advisory app starts from a vision model pretrained on millions of general images and fine-tunes it on a few thousand labelled leaf photos collected from farmers. It reaches useful accuracy in a few hours of GPU time while a scratch model on the same data stays far behind.

---

## 7. Code Implementation

### 7.1 Complete implementation

The runnable PyTorch example below shows real transfer learning on the small digits dataset that ships with scikit-learn. The source task is clean digit scans with 1,000 labelled images. The target task is noisy scans from a new scanner with only 20 labelled images.

```python
import copy

import torch
from torch import nn
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
X, y = load_digits(return_X_y=True)
X = torch.tensor(X / 16.0, dtype=torch.float32)
y = torch.tensor(y)

source_idx, target_idx = train_test_split(torch.arange(len(y)), train_size=1000, random_state=0)
X_source, y_source = X[source_idx], y[source_idx]

noise = torch.rand(len(target_idx), 64, generator=torch.Generator().manual_seed(0))
X_target = X[target_idx] + 0.3 * noise
y_target = y[target_idx]
X_few, X_test, y_few, y_test = train_test_split(
    X_target, y_target, train_size=20, stratify=y_target, random_state=0
)


def make_model():
    return nn.Sequential(nn.Linear(64, 128), nn.ReLU(), nn.Linear(128, 10))


def train(model, X, y, epochs=200, lr=1e-2):
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    for _ in range(epochs):
        opt.zero_grad()
        nn.functional.cross_entropy(model(X), y).backward()
        opt.step()
    return model


def accuracy(model, X, y):
    with torch.no_grad():
        return (model(X).argmax(1) == y).float().mean().item()


pretrained = train(make_model(), X_source, y_source, epochs=300)
fine_tuned = train(copy.deepcopy(pretrained), X_few, y_few)
from_scratch = train(make_model(), X_few, y_few)

print("Target task: noisy scans, only 20 labelled images")
print(f"  Trained from scratch:        {accuracy(from_scratch, X_test, y_test):.2f}")
print(f"  Pretrained model as it is:   {accuracy(pretrained, X_test, y_test):.2f}")
print(f"  Pretrained then fine-tuned:  {accuracy(fine_tuned, X_test, y_test):.2f}")
```

```text
Target task: noisy scans, only 20 labelled images
  Trained from scratch:        0.71
  Pretrained model as it is:   0.88
  Pretrained then fine-tuned:  0.93
```

### 7.2 Code explanation

- The source data is 1,000 clean digit images. The target data adds random noise to mimic a different scanner and keeps only 20 labelled images for training.
- pretrained is trained on the source task for 300 steps. copy.deepcopy keeps it intact so we can fine-tune a copy.
- fine_tuned starts from the pretrained weights and trains on the 20 noisy images. from_scratch trains the same architecture from random weights on the same 20 images.
- With only 20 labels the scratch model reaches 0.71 accuracy. The pretrained model already gets 0.88 without seeing any noisy labels and fine-tuning lifts it to 0.93.
- Exact numbers can shift slightly with different library versions but the gap between scratch and transfer stays large.

### 7.3 Best coding practices

- Pick a base model whose source data looks like your target data.
- Use a smaller learning rate for fine-tuning than for training from scratch.
- Always keep a from scratch or zero shot baseline to prove the transfer helps.
- With very little data try freezing most layers first to avoid overfitting.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers and the Hugging Face Hub for pretrained text and vision and audio models.
- torchvision and timm for pretrained image models such as ResNet and ViT.
- PEFT for parameter efficient transfer such as LoRA on large models.

### 8.2 Frameworks

PyTorch and Keras both support loading pretrained weights and freezing layers with a line or two. In PyTorch you set requires_grad to False on parameters you want frozen.

### 8.3 Tools

Experiment trackers such as MLflow and Weights and Biases help compare scratch and transfer runs side by side with the same test set.

### 8.4 When to use each

| Target data | Similar to source | Different from source |
|---|---|---|
| Very small | Freeze the base and train only a new head | Freeze early layers and fine-tune later layers carefully |
| Medium to large | Fine-tune all layers with a small learning rate | Continue pretraining on domain text or images first then fine-tune |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Needs far less labelled data than training from scratch.
- Uses far less compute because pretraining is done once and shared.
- Usually gives better accuracy on small datasets.

### 9.2 Drawbacks

- Biases and errors in the source data can carry into the target model.
- Unrelated source tasks can cause negative transfer.
- Aggressive fine-tuning can cause catastrophic forgetting of general skills.
- You inherit the base model's licence terms and size limits.

### 9.3 Trade-offs

You trade some control over what the model learned for huge savings in data and compute. The risk is inheriting things you did not want such as bias or a licence that blocks your use case.

### 9.4 Common mistakes

- Using a high learning rate that destroys the pretrained features in the first few steps.
- Choosing a base model from an unrelated domain just because it is popular.
- Not checking the base model licence before building a product on it.
- Skipping the baseline and assuming transfer helped.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to start from the closest available pretrained model and only train from scratch when no suitable model exists or the data is truly unlike anything public.

### 10.2 Optimization techniques

Try two or three candidate base models on a small slice of your data before committing. Also try freezing and full fine-tuning since the better option depends on how much data you have.

### 10.3 Performance recommendations

Read the base model card for its training data and known limitations. Test the fine-tuned model on groups your users care about to catch inherited bias.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers released BERT in 2018 for pretraining once and fine-tuning on many tasks and the T5 paper in 2019 was titled Exploring the Limits of Transfer Learning with a Unified Text-to-Text Transformer.

### 11.2 OpenAI

OpenAI's 2018 GPT paper Improving Language Understanding by Generative Pre-Training showed that a model pretrained on plain text and then fine-tuned beat task specific models on many language benchmarks. The OpenAI fine-tuning API applies the same idea to its current models.

### 11.3 Meta

Meta releases Llama base models with open weights and thousands of community fine-tunes on the Hugging Face Hub start from them. PyTorch which Meta created also ships pretrained vision weights through torchvision.

### 11.4 fast.ai

The 2018 ULMFiT paper by Jeremy Howard of fast.ai and Sebastian Ruder showed that pretraining a language model and fine-tuning it with tricks such as gradual unfreezing gave strong text classifiers from small labelled sets. It helped make transfer learning standard in NLP.

### 11.5 Amazon

Amazon SageMaker JumpStart offers a catalogue of pretrained models that customers can fine-tune on their own data with a few clicks or a few lines of code.

### 11.6 Microsoft

Microsoft Research introduced ResNet in 2015 and ImageNet pretrained ResNet weights became one of the most common starting points for transfer learning in computer vision.

### 11.7 Production architecture

A typical production system pins a specific base model version from a hub and fine-tunes it on company data and evaluates it against a baseline before release. When a better base model appears the same pipeline is rerun on it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the code example into a small study of how much labelled data transfer learning saves.

### 12.2 Step-by-step implementation

1. Run the scratch and fine-tuned models with 10 and 20 and 50 and 200 labelled target images.
2. Plot accuracy against the number of labels for both.
3. Add a frozen base variant that trains only the last layer and compare it too.
4. Write down at what data size the scratch model catches up.

### 12.3 Production-ready approach

A production ready approach records the base model name and version and licence with every fine-tuned model and always reports results against a scratch or zero shot baseline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to switch the model to evaluation mode or reusing the pretraining preprocessing incorrectly. Pretrained models expect inputs normalised exactly as during pretraining.

### 13.2 Debugging techniques

When transfer underperforms check the learning rate first then check whether source and target data really look alike then try freezing more layers.

### 13.3 Monitoring

Track target accuracy and also a few general capability checks so you notice catastrophic forgetting early.

### 13.4 Logging

Log the base model id and its exact revision and the frozen layers and learning rate for every run so results can be reproduced.

### 13.5 Security

Download base models only from trusted sources and prefer the safetensors format since older pickle based weight files can run arbitrary code when loaded.

### 13.6 Cost optimization

Transfer learning is itself a huge cost saving. Parameter efficient methods such as LoRA push it further by training only a tiny fraction of the weights.

---

## 14. Summary

### 14.1 Key takeaways

- Transfer learning reuses knowledge from a data rich source task to learn a data poor target task.
- Fine-tuning an LLM is transfer learning from web scale pretraining to your task.
- Related source and target tasks transfer best and a small learning rate protects useful weights.

### 14.2 Important points to remember

- Freeze more layers when data is tiny and fine-tune more when data grows.
- Watch for negative transfer and catastrophic forgetting and inherited bias.
- The next lesson covers the types of fine-tuning.

### 14.3 Quick revision

Transfer learning starts from a model trained on a related data rich task and adapts it to a new task with far less data and compute. Fine-tuning is its most common form. The next lesson covers the types of fine-tuning.

