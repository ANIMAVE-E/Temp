# Supervised Fine-Tuning

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-supervised-fine-tuning

The most common way to fine tune a model is to show it inputs together with the exact outputs you want. This is called **supervised fine tuning** or SFT. Each record is a short conversation. It has a system instruction and a user message and the answer the assistant should give. The model learns to produce that answer when it sees similar messages. Training usually counts errors only on the answer part so the model learns to reply and not to repeat questions. The hardest part is rarely the training itself. It is building clean and consistent records. Wrong labels and duplicates and personal data in the records all end up inside the model.

![Raw logs and past orders are cleaned and masked. They are formatted as chat pairs. Training counts the answer part. Exact match is checked on held out orders](../images/aad-supervised-fine-tuning/overview.png)

*Good pairs in and good answers out.*

This lesson covers how to build SFT records and clean them. It also covers how training uses them and how to measure the result. A Python example then prepares order records for a silk weavers group and compares training on raw and cleaned data.

---

## 1. Understanding Supervised Fine Tuning

These words describe training on example answers.

- **Supervised fine tuning:** Training a model on inputs paired with the wanted outputs.
- **Chat record:** One example written as system and user and assistant messages.
- **JSONL file:** A file with one JSON record on each line.
- **Loss masking:** Counting errors only on the assistant answer.
- **Label noise:** Wrong or inconsistent outputs in the records.
- **Exact match:** A score for answers that equal the expected output exactly.

> 💡 **Think of It Like This**
> 
> Think of a master weaver in Hindupur training an apprentice to write order slips. She hands over a file of old orders with the slip she wrote for each one.
> 
> Some slips in the file were written by a tired helper who wrote red for every maroon order. Some orders appear twice. If the apprentice copies the whole file he will learn those mistakes.
> 
> **The order with its slip is a training record. The wrong slips are label noise. Sorting the file first is data cleaning.**

---

## 2. A Real Story: Red Instead of Maroon

Hindupur is a town in Sri Sathya Sai district of Andhra Pradesh close to the Karnataka border. Weavers in villages around it make silk and cotton sarees.

### 2.1 The Setup

A weavers producer company in Hindupur received saree orders by chat. An agent turned each message into a JSON order with quantity and colour and weave. Director Lakshmi Devi Reddy wanted orders entered without typing mistakes. Developer Venkatesh Boya fine tuned a small model on past chats and the orders staff had entered for them.

### 2.2 What Went Wrong

One staff member had entered most maroon orders as red. Some chats were copied twice in the export and others had no order at all. Phone numbers from the chats were in the training file too. Venkatesh trained on everything as it was.

The model learned to write red for maroon. Buyers received the wrong colour and returned the sarees.

![Staff labelled maroon orders as red. Duplicates and blank labels were kept. The model learned the same mistakes. Wrong sarees were sent to buyers](../images/aad-supervised-fine-tuning/noisy.png)

*The model copies its data.*

### 2.3 Cleaning Before Training

Venkatesh rebuilt the training file.

> 💡 **Step by Step**
> 
> - Rows with no order were removed.
> - Repeated chats were kept only once.
> - Rows whose colour did not appear in the message were removed.
> - Phone numbers were masked.
> - Each row became a chat record with system and user and assistant parts.
> - A separate set of clean orders measured exact match.

---

## 3. Anatomy of a Record

Each record shows the model one complete exchange.

![One training record holds a system instruction and a user message and the wanted answer with personal data masked](../images/aad-supervised-fine-tuning/record.png)

*Short and consistent records work best.*

| Part | Example |
|---|---|
| system | Extract the order as JSON |
| user | send 8 venkatagiri green by friday call [phone] |
| assistant | qty 8 and colour green and weave venkatagiri as JSON |

> **Golden Rule**
> 
> Clean the records before you train. Every wrong label in the file becomes a habit in the model.

---

## 4. Building a Good Dataset

Quality matters more than size.

- **Consistent format:** The same output style in every record.
- **Correct labels:** Check a sample by hand and fix patterns of error.
- **No duplicates:** Repeats make the model favour some examples.
- **Masked data:** Remove phone numbers and names the model must not learn.
- **Real variety:** Include the many ways users actually write.

---

## 5. How Training Uses the Records

A few details shape what the model learns.

| Detail | Why It Matters |
|---|---|
| Loss masking | The model learns answers and not questions |
| Held out split | Shows real accuracy on new messages |
| Few epochs | Avoids memorising the file |
| Same system prompt as production | Training and use stay alike |

Loss masking is simple in code. The record is turned into one list of token ids. A copy of that list becomes the labels. Every label that belongs to the system or user part is set to `-100`. PyTorch cross entropy skips any position marked `-100` and Hugging Face models follow the same rule. Training libraries such as TRL can build these masks for you from chat records. The short script below shows the idea with made up token ids and random scores.

```python
import torch
import torch.nn.functional as F

prompt_ids = [11, 42, 7, 93]
answer_ids = [55, 21, 8]
input_ids = torch.tensor(prompt_ids + answer_ids)
labels = input_ids.clone()
labels[: len(prompt_ids)] = -100

torch.manual_seed(0)
logits = torch.randn(len(input_ids), 100)
shift_logits = logits[:-1]
everything = F.cross_entropy(shift_logits, input_ids[1:])
answer_only = F.cross_entropy(shift_logits, labels[1:], ignore_index=-100)
print("labels", labels.tolist())
print("tokens scored without masking", len(input_ids) - 1)
print("tokens scored with masking   ", int((labels[1:] != -100).sum()))
print(f"loss on every token  {everything:.3f}")
print(f"loss on answer only  {answer_only:.3f}")

```

Running it prints the following.

```text
labels [-100, -100, -100, -100, 55, 21, 8]
tokens scored without masking 6
tokens scored with masking    3
loss on every token  5.165
loss on answer only  4.996
```

A model predicts each token from the ones before it. So the logits are shifted by one place before they are compared with the labels. Without masking all six predictions are scored and the model is also pushed to predict the user message. With masking only the three answer tokens count. In a real record the prompt is often much longer than the answer. Without masking most of the training signal would go into copying buyer messages instead of writing orders.

---

## 6. Supervised Fine Tuning in Python

This example builds 240 raw order rows. Some have no label and some are duplicates. Many maroon orders are wrongly labelled red and some messages carry phone numbers. A cleaning step removes bad rows and masks phones and writes chat records. A tiny word based extractor stands in for the model. It is trained once on raw rows and once on cleaned rows and both are scored on clean held out orders.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A real run would write the cleaned records to a JSONL file and pass it to a training library or a hosted fine tuning service.

```python
import json
import random
import re
from collections import Counter, defaultdict

COLOURS = ["red", "maroon", "green", "yellow", "blue"]
WEAVES = ["pochampally", "dharmavaram", "venkatagiri"]
PHONE = re.compile(r"\b\d{10}\b")


def make_raw(n, rng):
    rows = []
    for _ in range(n):
        qty = rng.randint(1, 9)
        colour = rng.choice(COLOURS)
        weave = rng.choice(WEAVES)
        text = rng.choice([
            f"need {qty} {colour} {weave} sarees",
            f"{qty} pieces {weave} in {colour} please",
            f"send {qty} {weave} {colour} by friday call 98{rng.randint(10000000, 99999999)}",
        ])
        label = {"qty": qty, "colour": colour, "weave": weave}
        if colour == "maroon" and rng.random() < 0.6:
            label = dict(label, colour="red")
        if rng.random() < 0.1:
            label = None
        rows.append({"input": text, "output": label})
    rows += rows[:40]
    return rows


def clean(rows):
    seen = set()
    out = []
    dropped = Counter()
    for r in rows:
        if r["output"] is None:
            dropped["missing label"] += 1
            continue
        key = r["input"]
        if key in seen:
            dropped["duplicate"] += 1
            continue
        if r["output"]["colour"] not in r["input"]:
            dropped["label not in text"] += 1
            continue
        seen.add(key)
        text = PHONE.sub("[phone]", r["input"])
        if text != r["input"]:
            dropped["phone masked (kept)"] += 1
        out.append({"messages": [
            {"role": "system", "content": "Extract the order as JSON."},
            {"role": "user", "content": text},
            {"role": "assistant", "content": json.dumps(r["output"])},
        ]})
    return out, dropped


def to_pairs(rows):
    pairs = []
    for r in rows:
        if "messages" in r:
            pairs.append((r["messages"][1]["content"], json.loads(r["messages"][2]["content"])))
        elif r["output"]:
            pairs.append((r["input"], r["output"]))
    return pairs


def train(pairs):
    table = {"colour": defaultdict(Counter), "weave": defaultdict(Counter)}
    for text, out in pairs:
        for word in text.split():
            for field in table:
                table[field][word][out[field]] += 1
    return table


def predict(table, text):
    words = text.split()
    qty = next(int(w) for w in words if w.isdigit())
    result = {"qty": qty}
    for field, counts in table.items():
        best = (0.0, None)
        for w in words:
            if w in counts and sum(counts[w].values()) >= 2:
                top, n = counts[w].most_common(1)[0]
                best = max(best, (n / sum(counts[w].values()), top))
        result[field] = best[1]
    return result


def exact_match(table, test):
    return sum(predict(table, t) == o for t, o in test) / len(test)


def main():
    rng = random.Random(12)
    raw = make_raw(200, rng)
    test = to_pairs([r for r in make_raw(150, random.Random(99))[:150] if r["output"]])
    test = [(t, o) for t, o in test if o["colour"] in t]
    cleaned, dropped = clean(raw)
    print(f"raw rows {len(raw)}  cleaned rows {len(cleaned)}")
    for reason, n in dropped.items():
        print(f"  {reason:<20} {n}")
    print()
    print("one training record")
    print(" ", json.dumps(cleaned[0]))
    print()
    print(f"exact match on {len(test)} clean test orders")
    print(f"  trained on raw rows      {exact_match(train(to_pairs(raw)), test):.0%}")
    print(f"  trained on cleaned rows  {exact_match(train(to_pairs(cleaned)), test):.0%}")
    sample = "need 4 maroon venkatagiri sarees"
    print()
    print("sample:", sample)
    print("  raw model    ", predict(train(to_pairs(raw)), sample))
    print("  cleaned model", predict(train(to_pairs(cleaned)), sample))


main()
```

### 6.2 What You Will See

Save the file as sft_prep.py and run `python sft_prep.py`.

```text
raw rows 240  cleaned rows 138
  phone masked (kept)  55
  label not in text    27
  missing label        23
  duplicate            52

one training record
  {"messages": [{"role": "system", "content": "Extract the order as JSON."}, {"role": "user", "content": "send 8 venkatagiri green by friday call [phone]"}, {"role": "assistant", "content": "{\"qty\": 8, \"colour\": \"green\", \"weave\": \"venkatagiri\"}"}]}

exact match on 111 clean test orders
  trained on raw rows      92%
  trained on cleaned rows  100%

sample: need 4 maroon venkatagiri sarees
  raw model     {'qty': 4, 'colour': 'red', 'weave': 'venkatagiri'}
  cleaned model {'qty': 4, 'colour': 'maroon', 'weave': 'venkatagiri'}
```

### 6.3 How the Code Works

1. **make_raw.** Builds order rows with wrong maroon labels and blanks and duplicates.
2. **clean.** Drops bad rows and masks phones and writes chat records.
3. **train.** Counts which colour and weave go with each word.
4. **predict.** Picks the value from the word that points most clearly to one answer.
5. **exact_match.** Counts orders where every field is right.

Look at the cleaning report. Of 240 rows only 138 were kept and 55 phone numbers were masked. The extractor trained on raw rows reached 92 percent exact match. Trained on cleaned rows it reached 100 percent. The sample shows why. The raw model wrote red for a maroon order and the cleaned model wrote maroon.

### 6.4 Try These Changes Yourself

1. Remove the duplicate check and see which rows grow.
2. Lower the maroon error to 20 percent and train on raw rows again.
3. Write the cleaned records to a JSONL file in a temporary folder.

---

## 7. Common Mistakes

These mistakes put bad habits into the model.

### 7.1 Mistakes Teams Make

- Training on exports without cleaning.
- Mixed output formats across records.
- Personal data left in the records.
- Duplicates that tilt the model.
- A system prompt in training that differs from production.
- No held out orders to measure on.

> **Golden Rule**
> 
> Check a random sample of records by hand before training. Patterns of error show up quickly when you read thirty rows.

---

## 8. Interview Questions

These questions check whether you understand supervised fine tuning.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is SFT? | Training on inputs paired with wanted outputs. |
| What is a chat record? | System and user and assistant messages for one example. |
| What is loss masking? | Counting errors only on the answer part. |
| Why remove duplicates? | They make the model favour repeated examples. |
| Why mask personal data? | The model can learn and repeat it. |
| How is extraction quality measured? | Exact match on held out examples. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- SFT learns from input and answer pairs.
- Clean labels matter more than more rows.
- Mask personal data and remove repeats.
- Match the system prompt to production.
- Measure on held out examples.

### 9.2 What Comes Next

Sometimes it is easier to say which answer is better than to write the perfect one. The next lesson **Preference Optimization Concepts** covers training from such choices.

