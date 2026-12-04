# Few-Shot Learning

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/few-shot-learning

The previous lesson covered metric learning a general distance for comparing examples. This lesson covers few-shot learning using this kind of comparison to learn a new task from just a handful of labeled examples.

![A handful of examples used by a model to learn a new task generalizing with very little data](../images/few-shot-learning/1785844419572-732052386.png)

*This is exactly what few-shot learning does: it lets a model learn a new task from just a small number of examples.*

---

## 1. Introduction

### 1.1 What is it?

Few-shot learning means classifying examples of new classes after seeing only a few labelled examples (often 1 to 10) of each. The task is usually described as N-way K-shot: choose between N new classes given K labelled examples per class. A 5-way 1-shot task gives one example each of five classes and asks the model to label new queries.

### 1.2 Why does it exist?

Normal supervised training needs hundreds or thousands of labelled examples per class and overfits badly with five. Yet many real problems only ever have a few examples: a new product added to the catalogue today, a rare defect on a factory line or a rare disease. Few-shot methods move the heavy learning to a large base dataset ahead of time so that adding a new class needs only a tiny support set.

### 1.3 Why should you learn it?

The idea shows up in many forms you will use: nearest neighbour on embeddings from the metric learning lesson, prototype classifiers on top of CLIP or DINOv2 features, light fine-tuning of a pretrained model and few-shot prompting of LLMs where examples are placed in the prompt.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person can often recognize a new type of fruit after seeing just a couple of examples comparing new instances against those few examples in their memory. Few-shot learning gives a model this same ability learning a new category from just a handful of examples.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to recognize a new rare product category but only has a handful of labeled example images available. Few-shot learning solves this by letting the model learn to recognize the new category from this small amount of data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without few-shot learning recognizing a new category would require collecting a large labeled dataset that is often impractical for rare or newly emerging categories.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Few-shot learning | Learning to recognise new classes from only a few labelled examples each |
| N-way K-shot | A task with N classes to choose from and K labelled examples per class |
| Support set | The N × K labelled examples given for the new classes |
| Query set | The new examples that must be classified using the support set |
| Episode | One small N-way K-shot task used for training or testing |
| Prototype | The mean embedding of the support examples of one class |
| Base and novel classes | Classes seen in large numbers during training versus the new classes seen only in the support set |

### 3.2 Fundamental principles

A handful of labeled example images serve as the support set. A new image gets compared against these few examples. The closest match determines the prediction.

![A handful of labeled example images being compared against a new image with the closest match determining the prediction](../images/few-shot-learning/1785783738042-873443026.png)

*This comparison against a small set of known examples is exactly how few-shot learning classifies new instances of a rarely seen category.*

### 3.3 Important components

- An encoder pretrained on many base classes or with self-supervised learning so its embeddings generalise.
- A support set with K labelled examples for each of the N new classes.
- A decision rule: nearest neighbour, nearest prototype, a small linear classifier on frozen features or brief fine-tuning.
- Episodic evaluation on novel classes the encoder never saw during training.

Few-shot methods fall into three main families:

| Family | Idea | Examples |
|---|---|---|
| Metric based | Embed everything and classify by distance to the support set | Siamese networks, Matching Networks, Prototypical Networks |
| Optimisation based | Learn an initialisation that fine-tunes well in a few gradient steps | MAML, Reptile (covered in the meta-learning lesson) |
| Transfer and prompting | Use a strong pretrained model then fine-tune lightly or show examples in the prompt | Linear probe on DINOv2 features, SetFit, few-shot prompts for GPT style LLMs |

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model on a broad range of categories to learn how to compare examples effectively.
> - Provide a small support set of labeled examples for a new previously unseen category.
> - Compute the distance between a new query example and each example in the support set.
> - Predict the category based on the closest matching examples in the support set.

### 4.2 Internal processing

Prototypical Networks (Snell and others 2017) are the clearest example. The encoder embeds the support examples and the prototype for each class is the mean of its K embeddings. A query is assigned to the class with the nearest prototype using squared Euclidean distance. During training the encoder is shown thousands of random episodes built from base classes so that it learns embeddings where this rule works. Research has also shown that a well pretrained encoder with a simple linear classifier is a very strong few-shot baseline.

### 4.3 Data flow

A query example and the support set both flow through the model to produce embeddings and their distances flow into a decision about which category the query most likely belongs to.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Traditional training needs thousands of labeled examples per category. Few-shot learning needs only a handful of examples per category instead. Few-shot learning needs far less data overall.

![Traditional training needing thousands of labeled examples per category and few-shot learning needing only a handful with few-shot learning needing far less data](../images/few-shot-learning/1785783740297-448424906.png)

*This dramatic reduction in required data is exactly what makes few-shot learning valuable for rare or newly emerging categories.*

### 5.2 Component interaction

- Few-shot learning builds directly on the metric learning in the previous lesson because most methods compare embeddings by distance.
- It relies on transfer learning from the Transfer Learning module since a broadly pretrained encoder is what makes a few examples enough.
- Zero-shot learning in the next lesson goes further and needs no labelled examples at all.
- Meta-learning two lessons ahead trains models specifically to adapt from few examples.

### 5.3 Scalability considerations

Few-shot learning scales well to supporting many new categories since adding a new category just requires a small support set rather than a full retraining cycle.

### 5.4 Where it fits in production

Production systems use few-shot learning for tasks like recognizing new products or rare categories without needing extensive labeled data collection.

---

## 6. Examples

### 6.1 Beginner example

This toy example shows the prototype rule with two classes and two examples each in a 2D embedding space.

```python
import numpy as np

support = {
    "cat": np.array([[0.9, 0.1], [0.8, 0.2]]),
    "dog": np.array([[0.2, 0.9], [0.1, 0.7]]),
}
query = np.array([0.7, 0.3])

prototypes = {name: examples.mean(axis=0) for name, examples in support.items()}
for name, proto in prototypes.items():
    print(name, "prototype", proto, "distance", round(float(np.linalg.norm(query - proto)), 3))
print("prediction:", min(prototypes, key=lambda n: np.linalg.norm(query - prototypes[n])))
```

Output:

```text
cat prototype [0.85 0.15] distance 0.212
dog prototype [0.15 0.8 ] distance 0.743
prediction: cat
```

### 6.2 Intermediate example

Large language models do few-shot learning in the prompt without any weight updates. This is called in-context learning. The code builds a three example chat prompt in the message format used by chat completion APIs. You would pass this list as the messages argument of the API call.

```python
examples = [
    ("Delivery partner was very polite and early", "positive"),
    ("Paneer was cold and the box was leaking", "negative"),
    ("Order came on time, nothing special", "neutral"),
]

def build_messages(review):
    messages = [{"role": "system", "content": "Classify the food delivery review as positive, negative or neutral. Reply with one word."}]
    for text, label in examples:
        messages.append({"role": "user", "content": text})
        messages.append({"role": "assistant", "content": label})
    messages.append({"role": "user", "content": review})
    return messages

for m in build_messages("Biryani was amazing but delivery took 90 minutes"):
    print(f"{m['role']:>9}: {m['content']}")
```

Output:

```text
   system: Classify the food delivery review as positive, negative or neutral. Reply with one word.
     user: Delivery partner was very polite and early
assistant: positive
     user: Paneer was cold and the box was leaking
assistant: negative
     user: Order came on time, nothing special
assistant: neutral
     user: Biryani was amazing but delivery took 90 minutes
```

The three labelled pairs act as the support set and the final review is the query. Changing behaviour now means editing examples in the prompt instead of retraining a model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A visual search team embeds every catalogue image with a pretrained encoder such as CLIP or DINOv2. When a seller adds a new product line they upload 5 photos. The system stores the mean embedding as a prototype and starts matching customer photos to it the same day without retraining the encoder.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete prototype classifier evaluated the standard way with random 5-way episodes on the digits dataset. To keep it small the features are raw pixels. In a real system you would replace them with embeddings from a pretrained encoder.

```python
import torch
from sklearn.datasets import load_digits

digits = load_digits()
features = torch.tensor(digits.data, dtype=torch.float32) / 16.0
labels = torch.tensor(digits.target)

def run_episode(n_way, k_shot, n_query, g):
    classes = torch.randperm(10, generator=g)[:n_way]
    prototypes, queries, query_labels = [], [], []
    for new_label, c in enumerate(classes):
        idx = (labels == c).nonzero().flatten()
        idx = idx[torch.randperm(len(idx), generator=g)]
        prototypes.append(features[idx[:k_shot]].mean(dim=0))
        queries.append(features[idx[k_shot:k_shot + n_query]])
        query_labels += [new_label] * n_query
    distances = torch.cdist(torch.cat(queries), torch.stack(prototypes))
    predictions = distances.argmin(dim=1)
    return (predictions == torch.tensor(query_labels)).float().mean().item()

g = torch.Generator().manual_seed(0)
for k_shot in (1, 5, 10):
    accs = [run_episode(n_way=5, k_shot=k_shot, n_query=15, g=g) for _ in range(300)]
    print(f"5-way {k_shot:2d}-shot accuracy over 300 episodes: {sum(accs) / len(accs):.3f}")
```

Output:

```text
5-way  1-shot accuracy over 300 episodes: 0.746
5-way  5-shot accuracy over 300 episodes: 0.892
5-way 10-shot accuracy over 300 episodes: 0.921
```

### 7.2 Code explanation

- run_episode picks 5 random classes and relabels them 0 to 4 just as a real few-shot task gives you classes the model has no fixed index for.
- For each class the first k_shot shuffled images form the support set and their mean is the prototype. The next 15 images are queries.
- torch.cdist computes every query to prototype distance and argmin picks the nearest prototype.
- Accuracy is averaged over 300 episodes because a single episode is noisy. Going from 1 shot to 5 shots raises accuracy from 0.746 to 0.892 which is the typical shape of few-shot results.

### 7.3 Best coding practices

- Train the embedding model on a broad diverse range of categories to produce good general-purpose embeddings.
- Provide a well-chosen representative support set for each new category.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- learn2learn and Torchmeta style libraries for episodic data loaders, Prototypical Networks and MAML.
- SetFit from Hugging Face for few-shot text classification by contrastively fine-tuning a sentence embedding model.
- pytorch-metric-learning for training the embedding models few-shot methods rely on.
- Hugging Face Transformers and timm for pretrained encoders such as DINOv2 and CLIP.

### 8.2 Frameworks

Standard deep learning frameworks support few-shot learning naturally since it builds on embedding and comparison techniques covered throughout this course.

### 8.3 Tools

Nearest neighbor search tools help efficiently find the closest support examples for a given query at scale.

### 8.4 When to use each

Use few-shot learning when only a small number of labeled examples are available for a new category.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables recognizing new categories with minimal labeled data.
- Adapts quickly to new categories without requiring a full retraining cycle.

### 9.2 Drawbacks

- Performance depends heavily on the quality of the underlying learned embeddings.
- A poorly chosen or unrepresentative support set can lead to inaccurate predictions.

### 9.3 Trade-offs

Few-shot learning requires much less labeled data than traditional training but its accuracy depends heavily on how well the underlying embedding model generalizes.

### 9.4 Common mistakes

- Using an underlying embedding model not well suited to the target domain.
- Providing a support set that does not represent the true variety within a new category.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice trains the underlying embedding model on a broad diverse dataset before applying it to few-shot tasks for new categories.

### 10.2 Optimization techniques

Choose a diverse representative support set for each new category to improve prediction accuracy.

### 10.3 Performance recommendations

Always evaluate on novel classes that the encoder never saw. Report mean accuracy over hundreds of episodes with a confidence interval because single episodes vary a lot.

---

## 11. Real Company Usage

### 11.1 Google

Google DeepMind's Matching Networks paper (Vinyals and others 2016) introduced episodic training and the miniImageNet few-shot benchmark.

### 11.2 OpenAI

OpenAI's GPT-3 paper "Language Models are Few-Shot Learners" (2020) showed that a large language model can perform new tasks from a few examples placed in the prompt.

### 11.3 Meta

Meta AI released DINOv2 (2023) whose frozen image features work well with simple nearest neighbour or linear classifiers when only a few labels per class are available.

### 11.4 Netflix

Recommendation systems face a cold start problem for new titles and new users with little history. Teams commonly use content embeddings to place a new item near similar ones.

### 11.5 Amazon

Amazon Rekognition Custom Labels lets customers train a custom image model starting from a small set of labelled images by building on pretrained models.

### 11.6 Microsoft

Azure AI Custom Vision similarly trains a usable custom classifier from a small number of labelled images per tag by transferring from a pretrained base model.

### 11.7 Production architecture

A typical production few-shot system maintains a general-purpose embedding model adding new categories quickly by simply providing a small support set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple few-shot image classifier that can recognize a new category from just a handful of example images.

### 12.2 Step-by-step implementation

1. Train or load a general-purpose embedding model.
2. Provide a small support set of labeled examples for a new category.
3. Classify new query examples by comparing them against this support set.
4. Evaluate accuracy on a set of held-out query examples for the new category.

### 12.3 Production-ready approach

A production-ready approach maintains a strong general-purpose embedding model and carefully curates representative support sets for each new category.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using a support set too small or unrepresentative to capture the true variety within a new category.

### 13.2 Debugging techniques

If few-shot accuracy seems poor check whether the underlying embedding model generalizes well to the target domain.

### 13.3 Monitoring

Monitor few-shot classification accuracy for newly added categories in production.

### 13.4 Logging

Log the support set and embedding model version used for each new category for reproducibility.

### 13.5 Security

Review support set examples for quality and correctness before relying on them for production predictions.

### 13.6 Cost optimization

Few-shot learning avoids the cost of collecting and labeling large datasets for every new category making it a cost-effective approach for rare categories.

---

## 14. Summary

### 14.1 Key takeaways

- Few-shot learning recognizes a new category from just a small number of labeled examples.
- It often relies on the metric learning approach covered in the previous lesson.
- Its accuracy depends heavily on the quality of the underlying embedding model.

### 14.2 Important points to remember

- A well-chosen representative support set improves few-shot prediction accuracy.
- Few-shot learning adapts quickly to new categories without a full retraining cycle.
- The next lesson covers zero-shot learning handling a new category with no examples at all.

### 14.3 Quick revision

Few-shot learning recognizes a new category from just a handful of labeled examples comparing new instances against this small support set. The next lesson covers zero-shot learning that takes this idea even further handling entirely new categories without any labeled examples at all.

