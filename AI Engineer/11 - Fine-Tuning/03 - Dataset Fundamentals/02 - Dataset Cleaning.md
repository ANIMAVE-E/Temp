# Dataset Cleaning

*AI Engineer › Fine-Tuning › Dataset Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/dataset-cleaning

The previous lesson covered dataset collection: gathering raw examples for fine tuning. This lesson covers dataset cleaning. It is the process of fixing or removing broken noisy and unsafe examples before they reach training.

![A raw collected dataset with noise and errors removed becoming a clean dataset ready for formatting](../images/dataset-cleaning/1785847004391-635530104.png)

*This is exactly what dataset cleaning does: it removes the noise and errors that inevitably come along with raw collected data.*

---

## 1. Introduction

### 1.1 What is it?

Dataset cleaning is the process of turning a raw collected dataset into one that is safe and useful to train on. It has two kinds of work. Fixing repairs examples that are mostly fine such as stripping HTML tags or masking a phone number. Filtering removes examples that cannot be saved such as empty answers placeholder text or replies in the wrong language.

### 1.2 Why does it exist?

Raw data from tickets chats and web pages almost always contains leftovers from the systems it came from. A fine tuned model copies what it sees. If 5 percent of answers are "N/A" the model will sometimes answer "N/A". If HTML tags are left in the model will print HTML tags.

### 1.3 Why should you learn it?

Fine tuning sets are small compared with pretraining data so every bad example has a bigger effect. Cleaning is usually the cheapest way to improve a fine tuned model because it costs CPU minutes while a training run costs GPU hours.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Washing vegetables before cooking removes dirt and impurities that would otherwise end up in the final dish. Dataset cleaning does this same job for the data a model will actually learn from.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset containing broken examples or irrelevant content teaches a model bad habits it will then repeat in production dataset cleaning solves this by removing those problems before training begins.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset collection covered in the previous lesson gathers raw examples cleaning is what turns those raw examples into something actually safe and useful to train on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Noise | Content that does not show the behaviour you want such as boilerplate signatures or broken text |
| Normalisation | Fixing format without changing meaning such as removing HTML tags and extra spaces |
| Quality rule | A specific testable check such as answer has at least 3 words |
| Filtering | Dropping examples that fail a rule |
| PII masking | Replacing personal details such as phone numbers and emails with placeholders |
| Removal reason | The name of the rule that dropped an example kept for later review |
| Clean dataset | The output of cleaning ready for formatting |

### 3.2 Fundamental principles

Dirty data teaches a model noise and bad patterns while clean data lets it learn the intended signal. Good cleaning fixes what it can before it filters. It also records why every example was dropped so that an over strict rule can be spotted and relaxed.

![Dirty data teaching noise and bad patterns compared with clean data teaching the intended signal](../images/dataset-cleaning/1785847009658-703294881.png)

*This comparison is exactly why cleaning matters so much: a model cannot distinguish signal from noise on its own cleaning has to do that first.*

### 3.3 Important components

- Normalisers: functions that strip HTML unescape entities and collapse whitespace.
- Maskers: regular expressions or tools such as Presidio that replace PII with tokens like [PHONE].
- Quality rules: checks for empty fields placeholder answers and length limits.
- A removal report: counts of dropped examples per rule.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Read each raw example from the collected JSONL file.
> - Normalise its text by removing HTML tags entities and extra whitespace.
> - Mask PII such as phone numbers and email addresses.
> - Run the quality rules and record the first rule that fails.
> - Keep passing examples and write a report of how many each rule removed.

### 4.2 Internal processing

Each raw example is first repaired then checked. If it passes it goes to the clean dataset. If it fails the rule name is counted so the team can see whether one rule is removing far more data than expected.

![A raw example checked against quality rules kept if it passes removed or flagged if it fails](../images/dataset-cleaning/1785847007961-517512682.png)

*This flow is exactly the standard cleaning pattern filtering every example against defined quality standards.*

### 4.3 Data flow

Common issues cleaning catches include broken or empty examples placeholder answers such as N/A leftover HTML or email signatures personal data and examples far too short or too long for the task.

![Common issues including broken or malformed examples irrelevant or off topic content and inconsistent formatting](../images/dataset-cleaning/1785847006406-126565294.png)

*These are exactly the kinds of problems a real dataset cleaning process needs to catch and address.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A raw JSONL file goes through normalise then mask then check. The outputs are a clean JSONL file and a small report with removal counts per rule.

![A raw dataset going through a cleaning pipeline applying rules to every example producing a clean dataset](../images/dataset-cleaning/1785847011442-342095304.png)

*This end-to-end view is exactly how dataset cleaning fits within the broader dataset fundamentals covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers dataset formatting which shapes clean data into the structure a trainer expects.
- This step follows dataset collection from the previous lesson.
- Near duplicate removal gets its own lesson later in this module. Data quality checks were covered earlier in Machine Learning Fundamentals.

### 5.3 Scalability considerations

Rules should run one example at a time so they work on any size of data. For datasets with millions of rows use the Hugging Face datasets map and filter methods with num_proc to run on several CPU cores.

### 5.4 Where it fits in production

In production the cleaning script lives in the repository runs on every new data pull and fails the pipeline if a rule suddenly removes far more than usual.

---

## 6. Examples

### 6.1 Beginner example

Removing examples where the answer is empty and stripping  tags from help centre answers.

### 6.2 Intermediate example

Masking phone numbers and email addresses in support replies and dropping replies shorter than three words such as "Welcome!".

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Imagine a bank fine tuning a support model on chat logs where many agent replies end with the same signature and a ticket number. Without cleaning the model learns to sign off every answer and to invent ticket numbers. A rule that strips signatures and masks ticket ids prevents this.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a cleaning script that normalises text masks Indian phone numbers and emails and filters examples with named rules.

```python
import html
import re
from collections import Counter

PHONE = re.compile(r"(?:\+91[\s-]?)?\b[6-9]\d{9}\b")
EMAIL = re.compile(r"\b[\w.+-]+@[\w-]+\.[\w.]+\b")
TAGS = re.compile(r"<[^>]+>")
PLACEHOLDERS = {"n/a", "na", "-", "test", "ok"}

def normalise(text):
    text = html.unescape(TAGS.sub(" ", text or ""))
    return re.sub(r"\s+", " ", text).strip()

def mask_pii(text):
    text = EMAIL.sub("[EMAIL]", text)
    return PHONE.sub("[PHONE]", text)

def check(ex):
    q, a = ex["prompt"], ex["response"]
    if not q or not a:
        return "empty_field"
    if a.lower() in PLACEHOLDERS:
        return "placeholder_answer"
    if len(a.split()) < 3:
        return "too_short"
    if len(q.split()) + len(a.split()) > 300:
        return "too_long"
    return None

def clean(raw):
    kept, reasons = [], Counter()
    for ex in raw:
        ex = {**ex, "prompt": mask_pii(normalise(ex.get("prompt"))),
              "response": mask_pii(normalise(ex.get("response")))}
        reason = check(ex)
        if reason:
            reasons[reason] += 1
        else:
            kept.append(ex)
    return kept, reasons

if __name__ == "__main__":
    raw = [
        {"prompt": "What is your refund policy?", "response": "<p>Refunds are allowed within&nbsp;30 days.</p>"},
        {"prompt": "Order not received", "response": ""},
        {"prompt": "Can I pay with UPI?", "response": "N/A"},
        {"prompt": "Call me back", "response": "Sure. We will call you on 9876543210 today."},
        {"prompt": "Thanks", "response": "Welcome!"},
        {"prompt": "Update my email", "response": "Done. Your new email riya@example.com is saved."},
    ]
    kept, reasons = clean(raw)
    print(f"Kept {len(kept)} of {len(raw)}")
    print("Removed by rule:", dict(reasons))
    for ex in kept:
        print(ex["response"])

```

Running the file prints:

```text
Kept 3 of 6
Removed by rule: {'empty_field': 1, 'placeholder_answer': 1, 'too_short': 1}
Refunds are allowed within 30 days.
Sure. We will call you on [PHONE] today.
Done. Your new email [EMAIL] is saved.
```

### 7.2 Code explanation

- normalise removes HTML tags turns entities like   into normal characters and collapses repeated whitespace.
- mask_pii replaces emails and Indian mobile numbers with [EMAIL] and [PHONE] so the model never learns real personal data.
- check returns the name of the first rule an example fails or None if it passes.
- clean repairs every example first then filters it and counts removals per rule.
- The output shows three examples removed for three different reasons and the PII masked in the kept answers.

### 7.3 Best coding practices

- Fix before you filter so recoverable examples are not thrown away.
- Give every rule a name and count how many examples it removes.
- Write unit tests for each rule with a few passing and failing examples.
- Keep cleaning code in version control so the same rules run on every data refresh.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face datasets: map and filter methods for fast parallel cleaning.
- pandas: quick inspection and rule prototyping on smaller datasets.
- ftfy: fixes broken Unicode and mojibake in scraped text.
- Microsoft Presidio: detects and anonymises PII in text.
- langdetect or fastText language ID: drops examples in the wrong language.

### 8.2 Frameworks

Pipeline tools such as Apache Airflow Prefect or a simple scheduled job run the cleaning script as one stage between collection and formatting.

### 8.3 Tools

A notebook that shows a random sample of removed examples per rule is one of the most useful cleaning tools. Reading twenty removed examples tells you quickly if a rule is too strict.

### 8.4 When to use each

Use regular expressions and simple rules for format problems. Use Presidio for PII. Use a language ID model for wrong language text. Use an LLM judge only for subtle quality issues that rules cannot catch since it costs money per example.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cleaning directly improves what a fine tuned model learns.
- Rule based cleaning is cheap and runs the same way on every data refresh.
- PII masking reduces privacy and compliance risk.

### 9.2 Drawbacks

- Overly strict rules can remove useful examples along with bad ones.
- Subtle problems such as factually wrong answers are hard to catch with rules.

### 9.3 Trade-offs

Dataset cleaning trades some upfront processing effort for a training set that teaches the intended behaviour. Stricter rules give cleaner data but fewer examples so track both numbers.

### 9.4 Common mistakes

- Training directly on raw data without looking at it.
- Filtering so aggressively that a whole category such as short but correct answers disappears.
- Masking PII inconsistently so the model sees both real numbers and [PHONE] tokens.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to keep cleaning rules as tested code with a removal report on every run and a manual review of a sample of removed examples.

### 10.2 Optimization techniques

Use the datasets library with num_proc for large sets and cache cleaned outputs so unchanged data is not cleaned again.

### 10.3 Performance recommendations

Review a random sample of removed examples after any rule change.

---

## 11. Real Company Usage

### 11.1 Google

Google's C4 dataset paper documents its cleaning rules publicly: it kept only lines ending in punctuation dropped pages with a bad words list and removed pages containing code braces. It is a good real example of rule based cleaning.

### 11.2 OpenAI

OpenAI's fine tuning guide recommends reviewing training examples for quality and consistency and notes that a smaller set of high quality examples often beats a larger noisy one.

### 11.3 Meta

Meta's Llama 2 paper reports that a small set of carefully checked supervised examples gave better results than millions of lower quality third party examples.

### 11.4 Hugging Face

Hugging Face released the FineWeb dataset with its full filtering pipeline in the open source datatrove library so anyone can see each cleaning step.

### 11.5 Amazon

Amazon SageMaker Data Wrangler offers built in transforms for cleaning text and tabular data before training.

### 11.6 Microsoft

Microsoft maintains Presidio an open source library for detecting and anonymising PII in text before it is used for training.

### 11.7 Production architecture

A typical production pipeline runs tested cleaning rules after every collection job stores the removal report and blocks training if removals jump unexpectedly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a cleaning script for support chat data that repairs masks and filters examples and prints a removal report.

### 12.2 Step-by-step implementation

1. Write a normalise function for HTML tags entities and whitespace.
2. Write a mask_pii function for phone numbers and emails.
3. Write named quality rules for empty fields placeholders and length.
4. Run it on a raw JSONL file and print removal counts and a few kept examples.

### 12.3 Production-ready approach

A production version adds unit tests for each rule runs in the data pipeline and saves removed examples with their reason for review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a rule that is too strict and silently removes a large share of useful data. Another is a regex that masks things that are not PII such as order ids that look like phone numbers.

### 13.2 Debugging techniques

When the dataset is smaller than expected look at the removal report to find which rule removed the most. Then read a sample of what it removed.

### 13.3 Monitoring

Track how many examples each cleaning rule removes over time watching for unexpected spikes.

### 13.4 Logging

Log which specific rule caused each example to be removed supporting later review and rule tuning.

### 13.5 Security

Mask PII during cleaning and check a sample by hand. Regex based masking misses some formats so add a tool such as Presidio for sensitive datasets.

### 13.6 Cost optimization

Catching bad data during cleaning is far cheaper than finding it after a GPU training run.

---

## 14. Summary

### 14.1 Key takeaways

- Dataset cleaning repairs and filters raw data before training.
- Fix first then filter and record a reason for every removal.
- Mask PII and review removed examples regularly.

### 14.2 Important points to remember

- Never train on raw data you have not looked at.
- Balance strictness against the risk of losing useful data.
- The next lesson covers dataset formatting which shapes clean data into the right structure.

### 14.3 Quick revision

Dataset cleaning removes noise errors and irrelevant content from raw data letting a fine-tuned model learn the actual intended signal. The next lesson covers dataset formatting shaping clean data into the right structure.

