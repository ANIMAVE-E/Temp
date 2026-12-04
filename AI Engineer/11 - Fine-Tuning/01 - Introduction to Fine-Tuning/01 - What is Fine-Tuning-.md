# What is Fine-Tuning?

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/what-is-fine-tuning

This lesson starts the Fine-Tuning course. In the RAG lessons you improved answers by giving a model better context at question time. Fine-tuning takes a different route. It changes the model itself by training it further on examples of the task you care about. This first topic explains what fine-tuning is and lays the foundation for the rest of the course.

![A pretrained model further trained on a smaller specific dataset becoming adapted to a specific task](../images/what-is-fine-tuning/1785845705107-172695478.png)

*This is exactly what fine-tuning is: taking a model that already knows a lot and training it further on a smaller targeted dataset.*

---

## 1. Introduction

### 1.1 What is it?

Fine-tuning is the process of taking a pretrained model and training it further on a smaller task specific dataset. A model is a large set of numbers called weights. Pretraining sets those weights using a huge general dataset. Fine-tuning starts from those same weights and nudges them using a few hundred or a few thousand examples of your task. For example a general language model can be fine-tuned on 2,000 past support chats so it answers customers in your company's tone and format.

### 1.2 Why does it exist?

Fine-tuning exists because training a large model from scratch for every new task would be enormously expensive and wasteful.

### 1.3 Why should you learn it?

Fine-tuning is one of the most practical widely used techniques for building AI systems specialized to a real business need.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor who already completed years of general medical training does not start from zero to specialize in cardiology they build on what they already know. Fine-tuning lets a model do the same building specialized skill on top of general knowledge.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company needs a model that understands its product terms and replies in its own tone. Training a large language model from scratch would cost far more than it can afford. Fine-tuning solves this by adapting an existing pretrained model instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A general purpose pretrained model knows a lot about language broadly but fine-tuning is what lets that same model become genuinely good at one specific task or domain.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pretrained model | A model already trained on a large general dataset. It is also called a base model |
| Weights | The numbers inside a model that training adjusts. Large language models have billions of them |
| Loss | A number that measures how wrong the model's outputs are on training examples. Training tries to lower it |
| Fine-tuning dataset | A smaller task specific dataset used for further training |
| Full fine-tuning | Updating every weight of the pretrained model |
| Parameter-efficient fine-tuning (PEFT) | Updating only a small number of weights or small added layers to save memory and compute |
| Adaptation | The process of a model becoming specialized to a new task |

### 3.2 Fundamental principles

Training a model from scratch needs huge amounts of data and compute. Fine-tuning builds directly on what a model already knows so it needs far less of both.

![Training from scratch needing huge data and compute compared with fine-tuning building on what a model already knows](../images/what-is-fine-tuning/1785845707694-357911351.png)

*This comparison is exactly why fine-tuning is so widely used: it reuses the enormous investment already made in a pretrained model.*

### 3.3 Important components

- The pretrained model which is the starting point.
- The fine-tuning dataset which is the smaller targeted data that drives adaptation.
- The training process which lowers the loss on that data by updating the model's weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a pretrained model that already has broad general knowledge.
> - Gather a smaller dataset specific to the target task.
> - Continue training the model on this dataset.
> - End up with a model specialized for that specific task.

### 4.2 Internal processing

A pretrained model is trained further on a task specific dataset. The result is a specialized fine-tuned model.

![A pretrained model combined with a task specific dataset further trained and becoming a specialized fine-tuned model](../images/what-is-fine-tuning/1785845709642-243778382.png)

*This flow is exactly the standard fine-tuning pattern adapting general knowledge toward a specific targeted task.*

### 4.3 Data flow

During fine-tuning some or all of the model's weights are updated shifting its behavior toward the new task.

![Some or all weights updated shifting model behavior toward the new task](../images/what-is-fine-tuning/1785845712057-501751768.png)

*This is exactly what fine-tuning changes under the hood: the model's internal weights shift to better fit the new task.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base model goes through a fine-tuning process using a task specific dataset producing a fine-tuned model ready for deployment.

![A base model going through fine-tuning using a task specific dataset producing a deployed fine-tuned model](../images/what-is-fine-tuning/1785845714185-202622718.png)

*This end-to-end view is exactly how fine-tuning fits within the broader model development lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers why fine-tuning is worth doing and when it genuinely makes sense.
- This connects directly to transfer learning covered later in this module since fine-tuning is a specific common application of that broader idea.
- It also connects to pretraining the foundational step that makes fine-tuning possible in the first place.

### 5.3 Scalability considerations

Fine-tuning still needs real compute for large models. With full fine-tuning in 16 bit precision a 7 billion parameter model needs about 14 GB just to hold its weights and several times more for gradients and optimizer state. That is why parameter-efficient methods which you will meet later in this course are so popular.

### 5.4 Where it fits in production

Production teams use fine-tuning to adapt a general model to their specific domain tone or task before deploying it.

---

## 6. Examples

### 6.1 Beginner example

A common first fine-tuning job teaches a model a consistent tone. The data is a file of example conversations where the last message is the reply you want the model to learn. The snippet below builds such a file in the chat JSONL format used by most fine-tuning services and rejects a broken example.

```python
import json

examples = [
    {"messages": [
        {"role": "system", "content": "You are the support assistant for ChaiCart."},
        {"role": "user", "content": "My order is late"},
        {"role": "assistant", "content": "Sorry about the delay! Please share your order ID and I will check it right away."}]},
    {"messages": [
        {"role": "system", "content": "You are the support assistant for ChaiCart."},
        {"role": "user", "content": "Can I change my address?"},
        {"role": "assistant", "content": "Yes, you can change it until the order is packed. Please share your order ID."}]},
    {"messages": [
        {"role": "user", "content": "Do you deliver in Indore?"}]},
]

def check(example):
    roles = [m["role"] for m in example["messages"]]
    if roles[-1] != "assistant":
        return "last message must be the assistant reply the model should learn"
    if any(not m["content"].strip() for m in example["messages"]):
        return "empty message"
    return "ok"

with open("train.jsonl", "w") as f:
    for i, ex in enumerate(examples):
        status = check(ex)
        print(i, status)
        if status == "ok":
            f.write(json.dumps(ex) + "\n")

print(open("train.jsonl").read().count("\n"), "examples written")
```

```text
0 ok
1 ok
2 last message must be the assistant reply the model should learn
2 examples written
```

### 6.2 Intermediate example

For a support model you start from real past conversations. Before training remove exact duplicates and keep some examples aside as a validation set so you can check the model on chats it never saw during training.

```python
import random

conversations = [
    ("How do I reset my password?", "Tap Forgot password on the login screen."),
    ("How do I reset my password?", "Tap Forgot password on the login screen."),
    ("Where is my refund?", "Refunds reach your bank in 5 to 7 working days."),
    ("Can I pay with UPI?", "Yes, we accept all UPI apps."),
    ("Is COD available?", "Cash on delivery is available for orders under 5,000 rupees."),
    ("How do I cancel?", "Open My Orders and tap Cancel."),
    ("Do you ship abroad?", "We ship only within India right now."),
    ("How do I track my order?", "Open My Orders and tap Track."),
]

unique = list(dict.fromkeys(conversations))
print("raw:", len(conversations), "after removing duplicates:", len(unique))

random.seed(42)
random.shuffle(unique)
split = int(len(unique) * 0.75)
train, validation = unique[:split], unique[split:]
print("train:", len(train), "validation:", len(validation))
print("overlap:", len(set(train) & set(validation)))
```

```text
raw: 8 after removing duplicates: 7
train: 5 validation: 2
overlap: 0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company fine-tunes a pretrained language model on its approved support transcripts. The result is an assistant that follows the company's reply format and product terms far more reliably than the general model did.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below shows real fine-tuning on a tiny neural network with PyTorch. First a model is pretrained on 20,000 rows to learn general patterns in the data. Then a new task arrives with only 30 labelled rows. A fresh model trained from scratch on those 30 rows is compared with the pretrained model fine-tuned on the same 30 rows.

```python
import copy
import torch
from torch import nn

torch.manual_seed(0)
HIDDEN_PATTERNS = torch.randn(32, 6)

def patterns(x):
    return torch.relu(x @ HIDDEN_PATTERNS)

def new_task_labels(x):
    score = patterns(x) @ torch.tensor([1.0, 1.0, -1.0, 0.0, 0.5, -0.5])
    return (score > 0).long()

def body():
    return nn.Sequential(nn.Linear(32, 64), nn.ReLU())

def fit(model, x, target, loss_fn, epochs, lr):
    optimizer = torch.optim.Adam(model.parameters(), lr=lr)
    for _ in range(epochs):
        optimizer.zero_grad()
        loss_fn(model(x), target).backward()
        optimizer.step()
    return model

def accuracy(model, x, y):
    with torch.no_grad():
        return (model(x).argmax(dim=1) == y).float().mean().item()

big_x = torch.randn(20000, 32)
pretrained = fit(nn.Sequential(body(), nn.Linear(64, 6)), big_x, patterns(big_x), nn.functional.mse_loss, epochs=500, lr=0.01)

small_x = torch.randn(30, 32)
small_y = new_task_labels(small_x)
test_x = torch.randn(5000, 32)
test_y = new_task_labels(test_x)

scratch = fit(nn.Sequential(body(), nn.Linear(64, 2)), small_x, small_y, nn.functional.cross_entropy, epochs=300, lr=0.01)
print(f"trained from scratch on 30 rows: {accuracy(scratch, test_x, test_y):.2f}")

fine_tuned = copy.deepcopy(pretrained)
fine_tuned[1] = nn.Linear(64, 2)
fit(fine_tuned, small_x, small_y, nn.functional.cross_entropy, epochs=300, lr=0.003)
print(f"fine-tuned on the same 30 rows:  {accuracy(fine_tuned, test_x, test_y):.2f}")

change = (fine_tuned[0][0].weight - pretrained[0][0].weight).abs().mean().item()
print(f"average change in pretrained weights: {change:.4f}")
```

```text
trained from scratch on 30 rows: 0.75
fine-tuned on the same 30 rows:  0.83
average change in pretrained weights: 0.0860
```

### 7.2 Code explanation

- pretrained is trained on 20,000 rows to predict six hidden patterns in the data. This stands in for the general knowledge a large model gains in pretraining.
- scratch starts from random weights and sees only the 30 labelled rows of the new task.
- fine_tuned copies the pretrained model and swaps its last layer for a new two class output layer. It then trains on the same 30 rows with a smaller learning rate so the useful pretrained weights change only gently.
- The fine-tuned model scores 0.83 on 5,000 unseen rows against 0.75 for the model trained from scratch. The last line shows that fine-tuning did change the pretrained weights and did not just add a lookup table on top.

### 7.3 Best coding practices

- Always start from a strong pretrained model rather than training from scratch when fine-tuning is viable.
- Keep the fine-tuning dataset focused and high quality since it directly shapes the model's new behavior.
- Use a smaller learning rate than in pretraining so the model keeps what it already knows.
- Always hold back a validation set and compare against the base model before and after.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for loading pretrained models and training them.
- Hugging Face PEFT for parameter-efficient methods such as LoRA that update only a small part of the model.
- Hugging Face TRL for supervised fine-tuning and preference training of chat models.

### 8.2 Frameworks

Frameworks such as Axolotl LLaMA-Factory and Unsloth wrap these libraries so that a fine-tuning run can be set up mostly through a config file.

### 8.3 Tools

Experiment tracking tools such as Weights and Biases and MLflow record the loss curve settings and results of every run so you can compare attempts.

### 8.4 When to use each

Use full fine-tuning when compute allows it and efficient fine-tuning techniques when resources are more limited.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fine-tuning is far cheaper than training a model from scratch.
- It lets a model become genuinely specialized to a specific task or domain.

### 9.2 Drawbacks

- Fine-tuning still requires a reasonably sized good quality dataset for the target task.
- A poorly fine-tuned model can lose some of its original general capability.

### 9.3 Trade-offs

Fine-tuning trades some general flexibility for stronger more specialized performance on a specific task.

### 9.4 Common mistakes

- Fine-tuning on too little or too low quality data producing a weaker model than expected.
- Assuming fine-tuning is always necessary when a simpler approach like prompting might work just as well.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts from the strongest available pretrained model suited to the task before fine-tuning.

### 10.2 Optimization techniques

Use efficient fine-tuning techniques to reduce compute cost when full fine-tuning is not necessary.

### 10.3 Performance recommendations

Evaluate a fine-tuned model against the original pretrained model to confirm the fine-tuning actually helped.

---

## 11. Real Company Usage

### 11.1 OpenAI InstructGPT

OpenAI's 2022 InstructGPT paper fine-tuned GPT-3 on human written demonstrations and human preference data. People preferred answers from a 1.3 billion parameter fine-tuned model over the 175 billion parameter GPT-3 it started from. This work led to ChatGPT.

### 11.2 Meta Llama chat models

Meta releases each Llama generation as a pretrained base model and an instruction tuned chat model. The chat version is the base model after supervised fine-tuning and preference training.

### 11.3 Sarvam AI OpenHathi

Bengaluru based Sarvam AI released OpenHathi in 2023. It extended Meta's Llama 2 7B with Hindi tokens and trained it further on Hindi and English text instead of building a Hindi model from scratch.

### 11.4 Hugging Face Hub

The Hugging Face Hub hosts a very large number of community fine-tuned models built on open base models such as Llama Mistral Qwen and Gemma. Each model card names the base model it was fine-tuned from.

### 11.5 Cloud fine-tuning services

OpenAI Google Vertex AI Amazon Bedrock and Microsoft Azure AI Foundry all offer managed fine-tuning. You upload example data in a format such as chat JSONL and the service returns a private fine-tuned model.

### 11.6 Production architecture

A typical production system starts with a strong pretrained model and fine-tunes it on carefully curated task specific data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Pretrain a tiny PyTorch model on a large general dataset and then fine-tune it on a small new task to see how much it gains over training from scratch.

### 12.2 Step-by-step implementation

1. Generate a large general dataset and pretrain a small network on it.
2. Create a new task with only 20 to 50 labelled rows and a separate test set.
3. Train one fresh model from scratch and fine-tune a copy of the pretrained model on the same rows.
4. Compare test accuracy and try different learning rates and dataset sizes to see when fine-tuning helps most.

### 12.3 Production-ready approach

A production-ready approach carefully curates fine-tuning data evaluates the resulting model rigorously and monitors it after deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fine-tuning on data that does not actually represent the real task the model will face in production.

### 13.2 Debugging techniques

When a fine-tuned model underperforms check the quality and relevance of the fine-tuning dataset first.

### 13.3 Monitoring

Track a fine-tuned model's performance on real production data after deployment not just on its evaluation set.

### 13.4 Logging

Log which dataset and configuration produced each fine-tuned model version for later comparison.

### 13.5 Security

Ensure fine-tuning data does not contain sensitive information the model should not learn to reproduce.

### 13.6 Cost optimization

Fine-tuning is already far cheaper than training from scratch and efficient techniques can reduce its cost further still.

---

## 14. Summary

### 14.1 Key takeaways

- Fine-tuning adapts a pretrained model to a specific task using a smaller targeted dataset.
- It is far cheaper than training a model from scratch.
- A model's weights shift during fine-tuning specializing its behavior toward the new task.

### 14.2 Important points to remember

- Always start from a strong pretrained model when fine-tuning.
- Fine-tuning dataset quality directly determines the resulting model's quality.
- The next lesson covers why fine-tuning is worth doing and when it pays off.

### 14.3 Quick revision

Fine-tuning adapts a pretrained model to a specific task by training it further on a smaller targeted dataset. It is far cheaper than training from scratch and it works by updating the model's weights. The next lesson covers why fine-tuning is worth doing and when it pays off.

