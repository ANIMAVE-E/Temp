# Self-Supervised Learning

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/self-supervised-learning

The previous module covered MLOps for deep learning and ended with distributed inference. This lesson opens the Advanced Topics module. These lessons cover techniques that sit behind modern foundation models. We start with self-supervised learning which trains models without manually labelled data.

![Unlabeled data used by a model to create its own labels requiring no human labeling](../images/self-supervised-learning/1785844414528-670377210.png)

*This is exactly what self-supervised learning does: it generates its own training signal directly from unlabeled data.*

---

## 1. Introduction

### 1.1 What is it?

Self-supervised learning (SSL) trains a model on a task whose labels are created automatically from the data itself. You hide or change part of the input and ask the model to predict the missing part. The text after a word becomes the label for that word. A hidden patch of an image becomes the label for the visible patches. No human writes a single label yet the model is trained with an ordinary supervised loss.

### 1.2 Why does it exist?

Labelling is slow and costly. ImageNet needed about 14 million images labelled by people over several years while the public web holds trillions of words and billions of images with no labels at all. SSL turns that unlabelled data into training signal. The model learns general features (grammar, facts, shapes, textures) that later tasks can reuse with only a small labelled set.

### 1.3 Why should you learn it?

SSL is the pretraining step you met in the Transfer Learning module. GPT style models learn by predicting the next token and BERT learns by predicting masked tokens. Both are self-supervised. Vision models like MAE and DINOv2 and speech models like wav2vec 2.0 follow the same idea. Understanding it explains why a pretrained model is useful before you fine-tune it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student studying alone can create their own practice questions from a textbook testing themselves without needing a teacher to write every question. Self-supervised learning gives a model this same ability generating its own training signal directly from raw data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has massive amounts of raw unlabeled data but cannot afford to manually label all of it. Self-supervised learning solves this by letting the model learn useful patterns directly from the unlabeled data itself.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without self-supervised learning training on huge amounts of readily available but unlabeled data would not be possible limiting models to only the smaller amount of data that has been manually labeled.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Self-supervised learning | Training with labels that are generated automatically from the unlabelled data |
| Pretext task | The made-up task used for training such as predicting a masked word or a hidden image patch |
| Downstream task | The real task you care about later such as sentiment classification or defect detection |
| Representation | The feature vector the trained encoder produces for an input |
| Linear probe | A simple linear classifier trained on frozen SSL features to measure how good the features are |
| Unlabelled data | Raw data without any manually assigned labels |

### 3.2 Fundamental principles

Every SSL method hides or transforms part of the input and asks the model to recover something about it. The model can only succeed if it learns real structure in the data. To fill in "the train to [MASK] leaves from platform two" it must learn that a city name fits there.

![Unlabeled raw data having labels created automatically from the data itself and the model training using these created labels](../images/self-supervised-learning/1785783488131-517911232.png)

*This automatic label creation is exactly what makes self-supervised learning possible without any manual labeling effort.*

### 3.3 Important components

- Raw unlabeled data providing the source material for training.
- A pretext task defining how labels get automatically created from this data.
- A model trained to solve this pretext task learning useful patterns along the way.

Most SSL methods fall into a few families:

| Family | Pretext task | Well known examples |
|---|---|---|
| Autoregressive | Predict the next token from the previous ones | GPT models |
| Masked modelling | Hide part of the input and predict it | BERT (masks 15 percent of tokens) and MAE (masks 75 percent of image patches) |
| Contrastive | Pull two views of the same input together and push other inputs apart | SimCLR, MoCo, CLIP |
| Self-distillation | Match the output of a slowly updated teacher copy of the model | BYOL, DINO, DINOv2 |
| Older hand-made tasks | Predict image rotation or solve a jigsaw of patches | RotNet, Jigsaw |

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a large amount of raw unlabelled data.
> - Define a pretext task that creates inputs and labels automatically such as masking 15 percent of tokens as BERT does.
> - Train an encoder on the pretext task with a normal loss like cross entropy.
> - Throw away the pretext head and keep the encoder.
> - Reuse the encoder for downstream tasks either as frozen features with a linear probe or by fine-tuning it on a small labelled set.

### 4.2 Internal processing

Inside the training loop nothing is special. Labels are generated on the fly for every batch then the usual forward pass, loss and backpropagation run. Because a new random mask is drawn each time the model sees many different puzzles from the same example. A collapse risk exists for methods that only compare views: the model could output the same vector for everything. Contrastive methods prevent this with negative examples and BYOL or DINO use tricks like a momentum teacher and centring.

### 4.3 Data flow

Raw data flows through a label-creation step producing a pretext task the model trains on and the resulting learned patterns flow into whatever downstream task comes next.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Supervised learning needs humans to label every example. Self-supervised learning creates labels automatically from data instead. These are two different ways to get training labels.

![Supervised learning needing humans to label every example and self-supervised learning creating labels automatically from data as two ways to get training labels](../images/self-supervised-learning/1785783490674-828194420.png)

*This contrast highlights exactly why self-supervised learning has become so valuable for training on massive amounts of readily available data.*

### 5.2 Component interaction

- Self-supervised learning is the method behind the pretraining lesson of the Transfer Learning module.
- Masked language modelling from the BERT lesson in the Transformer Architectures module is a text pretext task.
- Contrastive learning in the next lesson is one of the most popular SSL families.
- Autoencoders from the Generative Models module are an early form of learning by reconstructing the input.

### 5.3 Scalability considerations

SSL scales with data and compute instead of labelling budget. Results usually keep improving as you add more unlabelled data and bigger models. The cost moves to GPUs: pretraining a large model takes thousands of GPU hours so most teams start from a released SSL model and only fine-tune it.

### 5.4 Where it fits in production

Self-supervised learning underlies the pretraining stage of nearly every modern large language model and vision model used in production.

---

## 6. Examples

### 6.1 Beginner example

This snippet shows how both GPT style and BERT style labels come for free from one plain sentence.

```python
import random

random.seed(3)
sentence = "the train to pune leaves from platform two at nine".split()

next_word_pairs = [(" ".join(sentence[:i]), sentence[i]) for i in range(1, 4)]
print("Next word prediction (GPT style):")
for context, target in next_word_pairs:
    print(f"  input: {context!r:30} label: {target!r}")

print("Masked word prediction (BERT style):")
for _ in range(3):
    pos = random.randrange(len(sentence))
    masked = sentence.copy()
    masked[pos] = "[MASK]"
    print(f"  input: {' '.join(masked)!r}  label: {sentence[pos]!r}")
```

Output:

```text
Next word prediction (GPT style):
  input: 'the'                          label: 'train'
  input: 'the train'                    label: 'to'
  input: 'the train to'                 label: 'pune'
Masked word prediction (BERT style):
  input: 'the train to [MASK] leaves from platform two at nine'  label: 'pune'
  input: 'the train to pune leaves from platform two at [MASK]'  label: 'nine'
  input: 'the train to pune leaves from platform two [MASK] nine'  label: 'at'
```

One sentence of ten words gives nine next word examples and many masked examples. Scale this to billions of sentences and you have a huge labelled dataset that no human wrote.

### 6.2 Intermediate example

This PyTorch example runs the full SSL recipe on the small digits dataset. The encoder is trained to fill in randomly hidden pixels using no digit labels at all. Then a linear probe is trained on its frozen 32 number features using only 50 labelled images.

```python
import torch
import torch.nn as nn
from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
digits = load_digits()
pixels = torch.tensor(digits.data, dtype=torch.float32) / 16.0
X_train, X_test, y_train, y_test = train_test_split(pixels, digits.target, test_size=0.3, random_state=0)

encoder = nn.Sequential(nn.Linear(64, 256), nn.ReLU(), nn.Linear(256, 32))
decoder = nn.Sequential(nn.ReLU(), nn.Linear(32, 64))
optimizer = torch.optim.Adam(list(encoder.parameters()) + list(decoder.parameters()), lr=1e-3)

for step in range(2000):
    keep = (torch.rand_like(X_train) > 0.5).float()
    masked = X_train * keep
    reconstruction = decoder(encoder(masked))
    loss = (((reconstruction - X_train) ** 2) * (1 - keep)).sum() / (1 - keep).sum()
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
print(f"masked pixel loss after training: {loss.item():.4f}")

def probe(features_train, features_test, n_labels=50):
    clf = LogisticRegression(max_iter=5000).fit(features_train[:n_labels], y_train[:n_labels])
    return clf.score(features_test, y_test)

with torch.no_grad():
    z_train, z_test = encoder(X_train).numpy(), encoder(X_test).numpy()
print(f"raw pixels, 50 labels: {probe(X_train.numpy(), X_test.numpy()):.3f}")
print(f"self-supervised features, 50 labels: {probe(z_train, z_test):.3f}")
```

Output:

```text
masked pixel loss after training: 0.0316
raw pixels, 50 labels: 0.770
self-supervised features, 50 labels: 0.757
```

With no digit labels during pretraining the 32 number features match the 64 raw pixels for this tiny dataset. On 8 × 8 images there is little to gain. On real data the gap is large: DINOv2 features with a linear probe reach over 80 percent ImageNet accuracy which raw pixels never come close to.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A hospital in India has 2 lakh unlabelled chest X-rays but radiologists can label only 2,000. The team starts from a self-supervised vision encoder such as DINOv2 or pretrains one with masked image modelling on its own X-rays. It then fine-tunes on the 2,000 labelled images. This usually beats training from scratch on the small labelled set by a wide margin.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the core of a masked prediction task on token ids. It hides one token and returns it as the label.

```python
import torch

def create_masked_example(sequence, mask_token_id, mask_position):
    input_sequence = sequence.clone()
    label = sequence[mask_position].item()
    input_sequence[mask_position] = mask_token_id
    return input_sequence, label

sequence = torch.tensor([10, 25, 42, 7, 88])
masked_input, label = create_masked_example(sequence, mask_token_id=0, mask_position=2)

print("Masked input:", masked_input)
print("Label the model must predict:", label)
```

Output:

```text
Masked input: tensor([10, 25,  0,  7, 88])
Label the model must predict: 42
```

### 7.2 Code explanation

- create_masked_example copies the sequence so the original stays untouched.
- The token at mask_position becomes the label and is replaced by the mask id 0 in the input.
- A model trained on millions of such pairs must learn which tokens fit each context. No human annotation was needed.
- Real BERT training masks about 15 percent of tokens at random positions in every batch instead of one fixed position.

### 7.3 Best coding practices

- Choose a pretext task that encourages the model to learn genuinely useful transferable patterns.
- Validate that self-supervised pretraining actually improves performance on the real downstream task of interest.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for pretrained SSL models like BERT, GPT style models, ViTMAE, DINOv2 and wav2vec 2.0.
- Lightly and solo-learn: PyTorch libraries with ready SSL methods for images such as SimCLR, BYOL and DINO.
- Meta's official DINOv2 repository with released encoders and training code.
- PyTorch for writing custom pretext tasks.

### 8.2 Frameworks

Large SSL pretraining runs on PyTorch with distributed training tools like DeepSpeed or FSDP that you saw in the MLOps module.

### 8.3 Tools

Data pipelines that deduplicate and filter raw text or images matter a lot because SSL quality depends heavily on the unlabelled data. Linear probe and k nearest neighbour evaluation scripts are the standard way to compare encoders.

### 8.4 When to use each

Use a released SSL model plus fine-tuning in almost every project. Pretrain your own SSL model only when your data looks very different from public data (medical scans, satellite images, factory sensor data) and you have lots of it unlabelled.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables training on massive amounts of unlabeled data without manual annotation cost.
- Produces general features that transfer to many downstream tasks with few labels.

### 9.2 Drawbacks

- Choosing an effective pretext task requires careful design and experimentation.
- Self-supervised pretraining alone often still needs some labeled fine-tuning for the best task-specific performance.

### 9.3 Trade-offs

Self-supervised learning removes the need for manual labeling but designing an effective pretext task requires its own careful thought and experimentation.

### 9.4 Common mistakes

- Choosing a pretext task too simple or unrelated to the actual downstream task of interest.
- Assuming self-supervised pretraining alone eliminates the need for any labeled fine-tuning.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses self-supervised pretraining on massive unlabeled datasets followed by task-specific fine-tuning covered in an earlier module.

### 10.2 Optimization techniques

Design pretext tasks that closely relate to the structure of the eventual downstream task for the strongest transfer of learned patterns.

### 10.3 Performance recommendations

Evaluate self-supervised pretraining specifically by its effect on downstream task performance not just on the pretext task itself.

---

## 11. Real Company Usage

### 11.1 Google

Google's BERT (2018) was pretrained with masked language modelling and next sentence prediction and SimCLR (2020) from Google Research made contrastive image SSL popular.

### 11.2 OpenAI

The GPT series is pretrained by next token prediction on web text which is self-supervised. CLIP learned from 400 million image and caption pairs collected from the internet without manual labels.

### 11.3 Meta

Meta AI released MAE (masked autoencoders), DINO and DINOv2 for images and wav2vec 2.0 for speech. All are self-supervised and publicly available.

### 11.4 Netflix

Netflix has written publicly about foundation models for recommendations trained to predict the next interaction in member viewing histories which is the same next token idea applied to user activity.

### 11.5 Amazon

Amazon's Titan and Nova foundation models are pretrained on large unlabelled corpora before instruction tuning as is standard for large language models.

### 11.6 Microsoft

Microsoft Research published BEiT which applies BERT style masked prediction to image patches and WavLM a self-supervised speech model.

### 11.7 Production architecture

A typical production pipeline pretrains a model using self-supervised learning on unlabeled data then fine-tunes it with labeled data for the specific target task.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Pretrain a small encoder with a masked prediction task on unlabelled images or text and measure how well its frozen features work with very few labels.

### 12.2 Step-by-step implementation

1. Take a dataset such as Fashion-MNIST and hide its labels.
2. Pretrain an encoder to reconstruct randomly masked pixels or patches.
3. Freeze the encoder and train a linear probe with 100, 500 and 1,000 labels.
4. Compare against the same encoder trained from scratch on those labels and plot accuracy against label count.

### 12.3 Production-ready approach

A production-ready approach carefully validates that self-supervised pretraining meaningfully improves downstream task performance before investing heavily in it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Shortcut learning is the classic bug. In rotation prediction a model can read the black corner borders left by rotating rather than learning object shapes. In masked modelling leaking the label (for example computing loss on visible tokens or not truly hiding the masked value) makes pretraining look perfect while features stay useless.

### 13.2 Debugging techniques

If self-supervised pretraining does not improve downstream performance reconsider whether the pretext task truly relates to the target task.

### 13.3 Monitoring

Monitor downstream task performance after self-supervised pretraining not just performance on the pretext task itself.

### 13.4 Logging

Log the pretext task design and unlabeled dataset used for each self-supervised pretraining run for reproducibility.

### 13.5 Security

Review unlabeled training data for sensitive content before it becomes embedded into a self-supervised pretrained model.

### 13.6 Cost optimization

Self-supervised learning avoids the significant cost of manual data labeling making it a cost-effective way to use large unlabeled datasets.

---

## 14. Summary

### 14.1 Key takeaways

- Self-supervised learning creates training labels automatically from unlabeled data.
- It underlies the pretraining covered in an earlier module for language and vision models.
- It requires careful pretext task design to produce genuinely useful learned patterns.

### 14.2 Important points to remember

- Self-supervised pretraining is often followed by labeled fine-tuning for the best task-specific results.
- It scales exceptionally well with large amounts of readily available unlabeled data.
- The next lesson covers contrastive learning which learns by comparing pairs of examples.

### 14.3 Quick revision

Self-supervised learning trains a model using labels created automatically from unlabeled data removing the need for expensive manual annotation. The next lesson covers contrastive learning a specific and popular self-supervised approach that learns by comparing examples against each other.

