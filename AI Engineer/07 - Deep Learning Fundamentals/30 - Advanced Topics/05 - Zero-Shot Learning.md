# Zero-Shot Learning

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/zero-shot-learning

The previous lesson covered few-shot learning learning a new category from a few examples. This lesson covers zero-shot learning handling an entirely new category with no labeled examples at all.

![A task the model was never explicitly trained on handled using general knowledge instead](../images/zero-shot-learning/1785844421114-935182767.png)

*This is exactly what zero-shot learning does: it applies general knowledge to perform a task with no task-specific training at all.*

---

## 1. Introduction

### 1.1 What is it?

Zero-shot learning means predicting classes for which the model saw no labelled examples at all. Instead of examples each class is given by side information: a list of attributes ("has stripes, has hooves") or more commonly today a text description such as "a photo of a zebra". The model maps inputs and class descriptions into the same space and picks the class whose description is closest.

### 1.2 Why does it exist?

Label sets keep changing. A support team adds a new ticket category every month. A moderation team needs to catch a new scam pattern today. Collecting even five examples per class for thousands of classes is slow. If the model already understands language a class name or short description is enough to start.

### 1.3 Why should you learn it?

Zero-shot is how CLIP (from the Multimodal Deep Learning module) classifies images and how you use an LLM or an embedding model to label text on day one before any training data exists. It is often the first baseline you build and the bar a fine-tuned model must beat.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Given a written description of an unfamiliar animal a person can often recognize it in a photo without ever having seen that specific animal before. Zero-shot learning gives a model this same ability recognizing a new category based purely on a description.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to classify content into an enormous constantly growing number of categories making it impractical to collect even a few labeled examples for each one. Zero-shot learning solves this by recognizing new categories from a text description alone.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without zero-shot learning handling every new category would require at least some labeled examples an impractical requirement for tasks involving huge or constantly expanding sets of categories.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Zero-shot learning | Predicting classes that had no labelled training examples |
| Seen and unseen classes | Classes that had training examples versus classes that appear only at test time |
| Side information | What describes an unseen class instead of examples: attributes, a text description or a class name |
| Attribute | A human defined property such as has stripes that can be shared across classes |
| Shared embedding space | A space where inputs and class descriptions can be compared by similarity |
| Prompt template | The sentence wrapped around a class name such as "a photo of a {label}" |
| Generalised zero-shot | The harder test where both seen and unseen classes are possible answers |

### 3.2 Fundamental principles

A new image never seen during training gets compared against a text description of the category. A prediction gets made without any example images of that category at all.

![A new image never seen during training being compared against a text description of the category with a prediction made without any example images](../images/zero-shot-learning/1785783824594-847417707.png)

*This comparison against a text description rather than example images is exactly what enables zero-shot learning to work.*

### 3.3 Important components

- An input encoder for images, text or audio.
- A description encoder that turns class names, prompts or attribute lists into vectors in the same space.
- A similarity score (usually cosine similarity) between the input and each class description.
- A set of candidate labels written by you at prediction time which can change without retraining.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model that maps both examples and category descriptions into a shared semantic space similar to CLIP covered in an earlier module.
> - For a new category write a text description instead of collecting example images.
> - Compare a new query example against this text description within the shared space.
> - Predict the category based on how closely the query matches the description.

### 4.2 Internal processing

Early zero-shot methods (Lampert and others 2009 on the Animals with Attributes dataset) trained one detector per attribute on seen classes then described an unseen class like zebra by its attribute vector. Modern methods use a shared embedding space trained contrastively as in the contrastive learning lesson. CLIP embeds the image and the text "a photo of a zebra" and the label with the highest cosine similarity wins. LLMs do zero-shot differently: the instruction and the candidate labels go in the prompt and the model generates the answer.

### 4.3 Data flow

A category description and a query example both flow into the shared semantic space and their similarity there determines the final prediction.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Traditional learning needs many labeled examples. Few-shot learning covered previously needs a handful of examples. Zero-shot learning needs zero labeled examples. This represents a spectrum of data requirements.

![Traditional learning needing many labeled examples few-shot learning needing a handful and zero-shot learning needing zero as a spectrum of data requirements](../images/zero-shot-learning/1785783826215-990922497.png)

*This spectrum from traditional learning through few-shot to zero-shot shows exactly how far these techniques have reduced the data requirements for recognizing new categories.*

### 5.2 Component interaction

- Zero-shot learning takes the few-shot learning idea from the previous lesson to K = 0 by replacing examples with descriptions.
- CLIP from the Multimodal Deep Learning module and text embedding models are the usual engines for zero-shot classification.
- The shared space is trained with the contrastive learning covered two lessons back.
- Meta-learning in the next lesson studies how to train models that adapt quickly to new tasks.

### 5.3 Scalability considerations

Zero-shot learning scales extremely well to a huge or constantly growing number of categories since adding a new category just requires writing a description.

### 5.4 Where it fits in production

Production systems use zero-shot learning for flexible classification and search tasks involving categories that were never explicitly seen during training.

---

## 6. Examples

### 6.1 Beginner example

This is the classic attribute based approach on synthetic data. Attribute detectors are trained only on horse, tiger, panda, dolphin and cow. Zebra and orca are never seen. They are recognised from their attribute lists alone.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression

attributes = ["stripes", "hooves", "black_and_white", "lives_in_water"]
seen = {
    "horse":   [0, 1, 0, 0],
    "tiger":   [1, 0, 0, 0],
    "panda":   [0, 0, 1, 0],
    "dolphin": [0, 0, 0, 1],
    "cow":     [0, 1, 1, 0],
}
unseen = {"zebra": [1, 1, 1, 0], "orca": [0, 0, 1, 1]}

rng = np.random.default_rng(0)
mixing = rng.normal(size=(4, 20))

def make_images(signature, n=100):
    return np.array(signature) @ mixing + rng.normal(0, 0.5, size=(n, 20))

X = np.vstack([make_images(sig) for sig in seen.values()])
A = np.vstack([np.tile(sig, (100, 1)) for sig in seen.values()])
detectors = [LogisticRegression().fit(X, A[:, j]) for j in range(len(attributes))]

for true_name, signature in unseen.items():
    images = make_images(signature, n=50)
    predicted_attrs = np.column_stack([d.predict_proba(images)[:, 1] for d in detectors])
    names = list(unseen)
    signatures = np.array([unseen[n] for n in names])
    guesses = [names[np.argmin(((signatures - p) ** 2).sum(axis=1))] for p in predicted_attrs]
    accuracy = np.mean([g == true_name for g in guesses])
    print(f"{true_name}: mean predicted attributes {predicted_attrs.mean(axis=0).round(2)} -> accuracy {accuracy:.2f}")
```

Output:

```text
zebra: mean predicted attributes [0.62 0.76 0.97 0.  ] -> accuracy 1.00
orca: mean predicted attributes [0.   0.   0.97 0.94] -> accuracy 1.00
```

The stripes detector learned from tigers, the hooves detector from horses and cows and so on. Combining those detectors identifies a zebra without a single zebra image.

### 6.2 Intermediate example

Here is zero-shot text classification with a small sentence embedding model (it downloads about 90 MB the first time). Each label is turned into a sentence, both sides are embedded and the most similar label wins. Adding a new category is just adding a string to the list.

```python
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

labels = ["refund request", "delivery delay", "payment failure", "account login problem"]
label_texts = [f"This customer message is about a {label}." for label in labels]
messages = [
    "Money got deducted from my UPI but the order shows unpaid",
    "It has been four days and my parcel has still not arrived",
    "I keep getting an OTP error when I try to sign in",
    "Please return my money for the damaged mixer grinder",
]

label_emb = model.encode(label_texts, normalize_embeddings=True)
msg_emb = model.encode(messages, normalize_embeddings=True)
scores = msg_emb @ label_emb.T

for message, row in zip(messages, scores):
    best = row.argmax()
    print(f"{labels[best]:<22} {row[best]:.2f}  <- {message}")
```

Output:

```text
payment failure        0.38  <- Money got deducted from my UPI but the order shows unpaid
delivery delay         0.50  <- It has been four days and my parcel has still not arrived
account login problem  0.53  <- I keep getting an OTP error when I try to sign in
refund request         0.26  <- Please return my money for the damaged mixer grinder
```

All four messages get the right label without a single training example. The scores are modest (0.26 to 0.53) so in production you would also set a minimum score and send low scoring messages to a human or to a fallback class.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An Indian e-commerce support team launches with zero-shot routing. Ticket categories are written as short descriptions and an embedding model or an LLM assigns each ticket. Agents correct wrong labels for a few weeks. Those corrections later become training data for a fine-tuned classifier that beats the zero-shot baseline.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is zero-shot image classification with CLIP through Hugging Face Transformers. Replace photo.jpg with any local image. The model weights download on first run.

```python
import torch
from PIL import Image
from transformers import CLIPModel, CLIPProcessor

model = CLIPModel.from_pretrained("openai/clip-vit-base-patch32")
processor = CLIPProcessor.from_pretrained("openai/clip-vit-base-patch32")

image = Image.open("photo.jpg")
labels = ["rare orchid", "common daisy", "sunflower"]
prompts = [f"a photo of a {label}, a type of flower" for label in labels]

inputs = processor(text=prompts, images=image, return_tensors="pt", padding=True)
with torch.no_grad():
    outputs = model(**inputs)
probs = outputs.logits_per_image.softmax(dim=1)[0]

for label, p in zip(labels, probs):
    print(f"{label:<14} {p.item():.3f}")
print("Predicted:", labels[probs.argmax().item()])
```

### 7.2 Code explanation

- The labels are plain strings chosen at prediction time. Nothing was trained for them.
- Each label is wrapped in a prompt template. The CLIP paper reported that templates like "a photo of a {label}" work better than the bare class name.
- logits_per_image holds the scaled cosine similarity between the image and each prompt. softmax turns them into probabilities over only these candidates.
- Because softmax always sums to 1 the model will pick one of the given labels even if the image shows none of them. Add a "something else" option or a score threshold for open ended input.

### 7.3 Best coding practices

- Write clear descriptive category descriptions for the best zero-shot classification accuracy.
- Test zero-shot performance on representative new categories before relying on it fully in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with CLIP and SigLIP models and the zero-shot-image-classification pipeline.
- The zero-shot-classification pipeline for text which uses an NLI model such as facebook/bart-large-mnli.
- Sentence Transformers for embedding based zero-shot text labelling as in section 6.2.
- OpenCLIP for many open CLIP checkpoints.
- LLM APIs where the labels are listed in the prompt and a structured output restricts the answer to one of them.

### 8.2 Frameworks

Vision-language and language model frameworks increasingly support zero-shot classification as a standard capability.

### 8.3 Tools

Prompt engineering tools help craft effective category descriptions that improve zero-shot classification accuracy.

### 8.4 When to use each

Use zero-shot learning when no labeled examples are available for a category. Use few-shot learning covered in the previous lesson when at least a small number of examples can be collected.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles entirely new categories without needing any labeled examples.
- Scales extremely well to a huge or constantly growing number of categories.

### 9.2 Drawbacks

- Accuracy often lags behind few-shot or fully supervised approaches when examples are available.
- Performance depends heavily on the quality and clarity of the category description used.

### 9.3 Trade-offs

Zero-shot learning offers maximum flexibility with no labeled data requirement but typically at some cost to accuracy compared to approaches that do use labeled examples.

### 9.4 Common mistakes

- Writing vague or ambiguous category descriptions reducing zero-shot classification accuracy.
- Expecting zero-shot performance to match fully supervised approaches on every task.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses zero-shot learning specifically for flexible rapidly expanding category sets where collecting labeled examples is impractical.

### 10.2 Optimization techniques

Experiment with different phrasings of category descriptions to find ones that improve zero-shot classification accuracy.

### 10.3 Performance recommendations

Evaluate zero-shot performance carefully on representative new categories before deploying it for a critical production task.

---

## 11. Real Company Usage

### 11.1 Google

Google Research's ALIGN and later SigLIP models are trained on image and text pairs and support zero-shot image classification the same way CLIP does.

### 11.2 OpenAI

OpenAI's CLIP paper (2021) reported zero-shot ImageNet accuracy of 76.2 percent matching the original ResNet-50 without using any of its 1.28 million labelled training images.

### 11.3 Meta

facebook/bart-large-mnli from Meta AI is one of the most downloaded models for zero-shot text classification through the Hugging Face pipeline.

### 11.4 Netflix

Media companies including Netflix have written about using vision language models to search and tag video frames with free text queries instead of a fixed label list.

### 11.5 Amazon

Amazon Bedrock and Amazon Titan multimodal embeddings let developers embed images and text into a shared space for search and zero-shot style matching.

### 11.6 Microsoft

Microsoft's Florence foundation model and Azure AI Vision support open vocabulary tagging and image retrieval from text queries.

### 11.7 Production architecture

A typical production zero-shot system compares new examples against text descriptions of categories allowing new categories to be added simply by writing a new description.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a zero-shot classification tool that categorizes images using only text descriptions without any labeled example images.

### 12.2 Step-by-step implementation

1. Load a pretrained zero-shot capable model like CLIP.
2. Write text descriptions for several categories including ones the model likely never saw explicitly during training.
3. Classify a set of test images using only these text descriptions.
4. Evaluate accuracy and experiment with rewording descriptions to improve results.

### 12.3 Production-ready approach

A production-ready approach carefully tests and refines category descriptions monitoring zero-shot accuracy closely for critical applications.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using overly generic or ambiguous category descriptions reducing zero-shot classification accuracy.

### 13.2 Debugging techniques

If zero-shot accuracy seems poor try rewording category descriptions more clearly and specifically.

### 13.3 Monitoring

Monitor zero-shot classification accuracy in production especially as new categories get added over time.

### 13.4 Logging

Log the category descriptions and model version used for each zero-shot classification request for reproducibility.

### 13.5 Security

Be aware that zero-shot predictions can reflect biases present in the underlying model's training data.

### 13.6 Cost optimization

Zero-shot learning avoids the cost of collecting labeled examples for every new category making it highly cost-effective for large dynamic category sets.

---

## 14. Summary

### 14.1 Key takeaways

- Zero-shot learning handles a new category correctly without any labeled examples.
- It relies on comparing examples against category descriptions in a shared semantic space.
- It offers maximum flexibility but often at some cost to accuracy compared to labeled approaches.

### 14.2 Important points to remember

- Clear well-written category descriptions significantly improve zero-shot classification accuracy.
- CLIP from the Multimodal Deep Learning module and sentence embedding models are common zero-shot engines.
- The next lesson covers meta-learning learning how to learn new tasks quickly.

### 14.3 Quick revision

Zero-shot learning handles entirely new categories without any labeled examples comparing new examples against text descriptions in a shared semantic space. The next lesson covers meta-learning exploring how a model can learn how to learn new tasks quickly in general.

