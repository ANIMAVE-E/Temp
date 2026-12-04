# Fine-Tuning Fundamentals

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-fine-tuning-fundamentals

A large model learns general skills from huge amounts of text before you ever use it. That stage is called pretraining. Your task may use words and labels and styles the model rarely saw. Prompts and examples can teach some of this at call time but long prompts cost tokens on every call. **Fine tuning** continues training a pretrained model on your own labelled examples so the skill is stored in its weights. The model starts from what it already knows and adjusts a little toward your data. A few settings control how far it moves. These are the number of passes over the data and the learning rate. A held out split shows whether it is learning the task or only memorising the examples.

![Start from a pretrained base model. Add your labelled examples. Train for a few epochs. Check on held out examples. The result is a tuned model for your task](../images/aad-fine-tuning-fundamentals/overview.png)

*Teach the weights and not the prompt.*

This lesson explains what fine tuning changes and the main settings. It also covers the signs of overfitting and forgetting. A Python example then fine tunes a tiny message classifier for a cardamom cooperative.

---

## 1. Understanding Fine Tuning

These words come up whenever a model is trained further.

- **Pretrained model:** A model already trained on broad data before your task.
- **Weights:** The numbers inside a model that training changes.
- **Training example:** An input paired with the output you want.
- **Epoch:** One full pass over the training examples.
- **Learning rate:** How big each update to the weights is.
- **Loss:** A number that measures how wrong the model is on examples.

> 💡 **Think of It Like This**
> 
> Think of an experienced shop clerk who moves to a cardamom trading house in Singtam. He already knows how to sort customer letters about prices and delivery and complaints. Local traders write in their own words like maund and challan and gaadi.
> 
> The owner gives him a stack of old letters already sorted. He reads them a few times and soon sorts new letters well. If he reads only those few letters a hundred times he starts to expect every letter to look exactly like them.
> 
> **The clerk's past skill is the pretrained model. The sorted stack is the training data. Reading it too many times is overfitting.**

---

## 2. A Real Story: Sixty Examples in Every Prompt

Singtam is a town in East Sikkim on the Teesta river. It sits on the road from Gangtok to Siliguri and is a trading point for large cardamom.

### 2.1 The Setup

A cardamom growers cooperative in Singtam used an agent to sort buyer messages into price and shipping and quality. Secretary Karma Bhutia wanted each message routed to the right desk. Developer Sangeeta Rai used a general model with instructions.

### 2.2 What Went Wrong

Buyers wrote in trade words like lot and maund and challan and gaadi. The model often sent shipping questions to the price desk. Sangeeta kept adding examples to the prompt until it held sixty of them. Every call became slower and dearer and new phrasings were still missed.

![The base model misread local trade words. The prompt grew to sixty examples. Every call cost more and ran slower. It still missed new phrasings](../images/aad-fine-tuning-fundamentals/prompt.png)

*Examples in the prompt hit a limit.*

### 2.3 Fine Tuning a Small Model

Sangeeta tried fine tuning instead.

> 💡 **Step by Step**
> 
> - She gathered past messages already sorted by staff.
> - Some phrasings were kept out of training for checking.
> - A small model was trained on the rest for a few epochs.
> - Loss on the held out messages was watched after each epoch.
> - A run with a very high learning rate was compared.
> - The tuned model was also tested on ordinary messages.

---

## 3. The Main Settings

A few settings shape every run.

![A fine tuning run is shaped by the training data and the number of epochs and the learning rate and the validation split](../images/aad-fine-tuning-fundamentals/knobs.png)

*Small changes here matter a lot.*

| Setting | Too Low | Too High |
|---|---|---|
| Examples | Model cannot learn the pattern | Costly to label |
| Epochs | Underfits | Memorises examples |
| Learning rate | Learns very slowly | Jumps past good weights and forgets |
| Validation share | No warning of overfitting | Less data to learn from |

> **Golden Rule**
> 
> Always keep some examples out of training. The held out loss is the only honest sign of whether the model learned the task.

---

## 4. Full and Light Fine Tuning

Not every weight has to change.

| Approach | What Changes | Cost |
|---|---|---|
| Full fine tuning | All weights | High memory and storage |
| LoRA adapters | Small low rank matrices added beside frozen weights | Low and easy to swap |
| Last layer only | The final layer | Very low |

LoRA is the light method most teams reach for first. It keeps every original weight frozen. Beside a chosen weight matrix it adds two thin matrices whose product is the update. The **rank** sets how thin they are. A small rank such as 8 or 16 is common. The short script below builds a tiny GPT 2 style model from a config with random weights so nothing is downloaded. It then counts how many weights each approach would train.

```python
from peft import LoraConfig, get_peft_model
from transformers import GPT2Config, GPT2LMHeadModel

config = GPT2Config(n_layer=4, n_embd=256, n_head=4, vocab_size=5000, bos_token_id=0, eos_token_id=0)
base = GPT2LMHeadModel(config)
full = sum(p.numel() for p in base.parameters())
print(f"Full fine tuning trains {full:,} weights")

lora = LoraConfig(r=8, lora_alpha=16, target_modules=["c_attn"], lora_dropout=0.0, fan_in_fan_out=True)
model = get_peft_model(base, lora)
trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
print(f"LoRA with rank 8 trains {trainable:,} weights")
print(f"That is {trainable / full:.2%} of the model")

```

Running it prints the following.

```text
Full fine tuning trains 4,701,696 weights
LoRA with rank 8 trains 32,768 weights
That is 0.70% of the model
```

Each attention block gets an 8 by 256 matrix and a 768 by 8 matrix. That is 8,192 new weights per block and 32,768 across four blocks. On a real 7 billion weight model the share is similar. This is why a LoRA run fits on one GPU and the saved adapter is only a few megabytes. Many adapters can share one base model and be swapped per task.

---

## 5. Signs of Trouble

Watch training numbers closely.

- **Overfitting:** Training loss keeps falling toward zero while held out loss stops improving or rises.
- **Underfitting:** Both losses stay high.
- **Forgetting:** The model gets worse at things it did well before.
- **Data leaks:** Held out examples that also appear in training.
- **Label noise:** Wrong labels teach wrong habits.

---

## 6. Fine Tuning in Python

This example builds a tiny word based classifier with three labels. A base model is first trained on 3000 general shop messages. On cooperative messages full of trade words it gets only half right. A copy is then fine tuned on 24 labelled cooperative messages. Held out messages include the trained phrasings and also new phrasings never seen in training. A second copy uses a learning rate that is far too high. Both are tested again on general messages to check for forgetting.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real fine tuning uses large models and libraries such as Hugging Face transformers with peft or a hosted fine tuning API. The ideas are the same.

```python
import math
import random

LABELS = ["price", "shipping", "quality"]

GENERAL = {
    "price": ["what is the price", "any discount", "cost per kg", "price list please"],
    "shipping": ["when will delivery come", "track my parcel", "delivery date", "courier status"],
    "quality": ["item is damaged", "bad quality", "product is broken", "not fresh"],
}
DOMAIN = {
    "price": ["rate for bada elaichi lot", "mandi rate today", "lot rate per maund", "elaichi rate bhai"],
    "shipping": ["truck to siliguri kab", "challan for lot 14", "gaadi left gangtok", "lot dispatch status"],
    "quality": ["capsules too small", "moisture high in lot", "grade b not grade a", "pods smell smoky"],
}


def sample(table, n, rng):
    data = []
    for _ in range(n):
        label = rng.choice(LABELS)
        words = rng.choice(table[label]).split()
        extra = rng.choice(["", "pls", "sir", "today", "ji"])
        data.append(((words + [extra]) if extra else words, label))
    return data


def probs(w, words):
    scores = [sum(w[c].get(t, 0.0) for t in words) + w[c].get("<bias>", 0.0) for c in range(3)]
    top = max(scores)
    ex = [math.exp(s - top) for s in scores]
    total = sum(ex)
    return [e / total for e in ex]


def loss(w, data):
    return sum(-math.log(probs(w, x)[LABELS.index(y)] + 1e-9) for x, y in data) / len(data)


def accuracy(w, data):
    hits = 0
    for x, y in data:
        p = probs(w, x)
        hits += LABELS[p.index(max(p))] == y
    return hits / len(data)


def train(w, data, epochs, lr, val=None, label=""):
    for epoch in range(1, epochs + 1):
        for x, y in data:
            p = probs(w, x)
            for c in range(3):
                g = (1 if LABELS[c] == y else 0) - p[c]
                for t in x + ["<bias>"]:
                    w[c][t] = w[c].get(t, 0.0) + lr * g
        if val is not None and epoch in (1, 2, 5, 10, 40):
            print(f"  {label} epoch {epoch:>2}  train loss {loss(w, data):.3f}  val loss {loss(w, val):.3f}  val acc {accuracy(w, val):.0%}")
    return w


def copy(w):
    return [dict(c) for c in w]


def main():
    rng = random.Random(4)
    general = sample(GENERAL, 3000, rng)
    domain_train = sample({k: v[:2] for k, v in DOMAIN.items()}, 24, rng)
    domain_val = sample(DOMAIN, 200, rng)
    base = train([{} for _ in LABELS], general, 3, 0.1)
    print(f"Base model on cooperative messages  acc {accuracy(base, domain_val):.0%}  loss {loss(base, domain_val):.3f}")
    print()
    print("Fine tune a copy of the base on 24 labelled cooperative messages")
    tuned = train(copy(base), domain_train, 40, 0.1, val=domain_val, label="lr 0.1")
    print()
    print("Same data with a learning rate that is too high")
    hot = train(copy(base), domain_train, 40, 3.0, val=domain_val, label="lr 3.0")
    print()
    check = sample(GENERAL, 300, random.Random(9))
    print("Old general messages after tuning")
    for name, w in (("base", base), ("lr 0.1", tuned), ("lr 3.0", hot)):
        print(f"  {name:<7} acc {accuracy(w, check):.0%}")


main()
```

### 6.2 What You Will See

Save the file as fine_tuning_basics.py and run `python fine_tuning_basics.py`.

```text
Base model on cooperative messages  acc 50%  loss 0.890

Fine tune a copy of the base on 24 labelled cooperative messages
  lr 0.1 epoch  1  train loss 0.468  val loss 0.534  val acc 94%
  lr 0.1 epoch  2  train loss 0.269  val loss 0.400  val acc 94%
  lr 0.1 epoch  5  train loss 0.109  val loss 0.279  val acc 92%
  lr 0.1 epoch 10  train loss 0.053  val loss 0.230  val acc 92%
  lr 0.1 epoch 40  train loss 0.013  val loss 0.189  val acc 92%

Same data with a learning rate that is too high
  lr 3.0 epoch  1  train loss 0.001  val loss 0.584  val acc 80%
  lr 3.0 epoch  2  train loss 0.001  val loss 0.568  val acc 87%
  lr 3.0 epoch  5  train loss 0.000  val loss 0.543  val acc 87%
  lr 3.0 epoch 10  train loss 0.000  val loss 0.523  val acc 87%
  lr 3.0 epoch 40  train loss 0.000  val loss 0.481  val acc 87%

Old general messages after tuning
  base    acc 100%
  lr 0.1  acc 100%
  lr 3.0  acc 94%
```

### 6.3 How the Code Works

1. **probs.** Turns word weights into a chance for each label.
2. **train.** Nudges weights toward the right label for every example in each epoch.
3. **copy.** Starts fine tuning from the base weights instead of zero.
4. **loss and accuracy.** Measure how wrong and how often right the model is.
5. **main.** Trains the base and two tuned copies and compares them.

Look at the base model. It scored 50 percent on cooperative messages. After one epoch of fine tuning at a learning rate of 0.1 it scored 94 percent on held out messages and stayed above 90. At 3.0 the training loss fell to zero at once but held out accuracy was worse. That copy also dropped to 94 percent on general messages it used to get all right. This is overfitting and forgetting together.

### 6.4 Try These Changes Yourself

1. Fine tune on only 6 messages and compare the results.
2. Train from zero weights instead of the base and compare.
3. Mix 24 general messages into the tuning data and check forgetting.

---

## 7. Common Mistakes

These mistakes waste a fine tuning run.

### 7.1 Mistakes Teams Make

- No held out examples.
- Training until training loss is zero.
- A learning rate that is too high.
- Not checking old skills after tuning.
- Noisy or inconsistent labels.
- Held out examples copied into training.

> **Golden Rule**
> 
> Test old skills after fine tuning. A model tuned hard on one task can quietly get worse at the tasks it handled before.

---

## 8. Interview Questions

These questions check whether you understand fine tuning.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is fine tuning? | Further training a pretrained model on your examples. |
| What is an epoch? | One full pass over the training data. |
| What does the learning rate control? | How big each weight update is. |
| What shows overfitting? | Training loss falls while held out loss stays high. |
| What is forgetting? | Losing skills the model had before tuning. |
| What is LoRA? | A light method that freezes the base weights and trains small low rank update matrices. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Fine tuning stores a skill in the weights.
- Start from a pretrained model.
- Keep held out examples and watch their loss.
- Use a modest learning rate and few epochs.
- Check old skills after tuning.

### 9.2 What Comes Next

The most common kind uses input and output pairs. The next lesson **Supervised Fine-Tuning** covers how to prepare those pairs and train on them.

