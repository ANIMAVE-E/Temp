# Dataset Collection

*AI Engineer › Fine-Tuning › Dataset Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/dataset-collection

This module covers dataset fundamentals: the data work every fine tuning project depends on. The first topic is dataset collection. It is the process of gathering raw examples that match the task you want the model to learn.

![Internal documents public sources and user interactions all gathered into one fine-tuning dataset](../images/dataset-collection/1785846906263-423445654.png)

*This is exactly what dataset collection does: it pulls together relevant examples from wherever they genuinely exist.*

---

## 1. Introduction

### 1.1 What is it?

Dataset collection is the process of finding and gathering raw examples of the exact input and output behaviour you want a fine tuned model to learn. For a support bot that means real customer questions with good agent answers. For a classifier it means real texts with their correct labels. Each example is stored together with where it came from and whether you are allowed to use it.

### 1.2 Why does it exist?

A base LLM already knows language. Fine tuning only teaches it your task your tone and your format. The model can only learn those from examples you put in front of it so the collected data is effectively the specification of the behaviour you want. If the data is off task the model learns the wrong thing very efficiently.

### 1.3 Why should you learn it?

Research such as Meta's LIMA paper showed that about 1000 carefully chosen examples can shape an LLM's behaviour strongly. Collection decides which examples those are. Every later step in this module such as cleaning formatting annotation and deduplication works on what you collect here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef gathering ingredients for a specific dish picks them deliberately not by grabbing whatever is nearby. Dataset collection works the same way deliberately gathering examples relevant to the actual task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team that fine-tunes on whatever data happens to be lying around often ends up with a model that does not actually reflect its real task deliberate dataset collection solves this by gathering genuinely relevant examples.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The fine-tuning workflow covered in the previous module names data preparation as its first step dataset collection is exactly what that first step actually involves.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Raw dataset | Collected examples before any cleaning or formatting |
| Data source | Where an example came from such as a help centre ticket system or public dataset |
| Provenance | A record of the source and collection date kept with every example |
| Licence | The legal terms that say whether a dataset may be used for training |
| Task relevance | How closely an example matches the inputs and outputs the model will see in production |
| Coverage | How well the collected set spans the different kinds of requests the model must handle |
| PII | Personally identifiable information such as names phone numbers or Aadhaar numbers |

### 3.2 Fundamental principles

Randomly scraped data tends to be noisy and off task. Deliberately collected data stays relevant. Three principles guide collection. First match the real production inputs as closely as possible. Second cover the full range of cases including rare ones. Third only use data you have the right to use and keep a record of where each example came from.

![Randomly scraped data being noisy and unfocused compared with deliberately collected data staying relevant and task focused](../images/dataset-collection/1785846908542-514171098.png)

*This comparison is exactly why deliberate collection matters: it is the difference between data that actually helps and data that just adds noise.*

### 3.3 Important components

- Data sources: internal records such as tickets and documents public datasets with clear licences and examples written by experts.
- Selection rules: filters such as only resolved tickets or only answers rated helpful that decide which raw records become examples.
- Provenance and licence fields stored on every example.
- The raw dataset file usually JSONL with one example per line ready for cleaning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the target task with a few sample inputs and the ideal outputs.
> - List where similar examples already exist and check the licence and privacy rules for each source.
> - Pull examples from each source with clear selection rules such as only resolved tickets.
> - Attach source and licence fields to every example.
> - Save the raw dataset and count examples per source and per category to check coverage.

### 4.2 Internal processing

Start from the task and work backward to sources. Then filter records with simple rules that remove unusable ones such as unanswered tickets. Finally store every kept example in a common shape with its provenance attached.

![A target task driving identification of relevant sources gathering examples and producing a raw collected dataset](../images/dataset-collection/1785846910228-743225374.png)

*This flow is exactly the standard dataset collection pattern starting from the actual task and working backward to relevant sources.*

### 4.3 Data flow

Common data sources include existing company records such as support tickets chat logs and help centre articles. Public datasets on the Hugging Face Hub are another source but each one has its own licence. Human written examples from domain experts fill the gaps that neither source covers.

![Common data sources including existing company records public datasets and human generated examples](../images/dataset-collection/1785846911801-318674257.png)

*These are exactly the kinds of sources a real fine-tuning project typically draws from depending on what the task actually requires.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Several sources feed a collection script that applies selection rules and licence checks. The output is one raw JSONL file plus a small report of counts per source. The cleaning and formatting lessons that follow take this file as input.

![Multiple data sources feeding a collection process producing a raw dataset ready for cleaning and formatting](../images/dataset-collection/1785846913257-521034290.png)

*This end-to-end view is exactly how dataset collection fits within the broader dataset fundamentals covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers dataset cleaning which removes noise from what was collected here.
- This is the concrete first step of the fine tuning workflow covered in the Introduction to Fine-Tuning module.
- Data quality was covered in Machine Learning Fundamentals. Collection is where most quality problems are either avoided or introduced.

### 5.3 Scalability considerations

When data comes from many sources the same question often appears several times and formats differ. Keep a stable id and source field on every example so duplicates and bad sources can be traced and removed later. For large public corpora stream them with the Hugging Face datasets library instead of downloading everything at once.

### 5.4 Where it fits in production

In production teams usually collect a first set of a few hundred high quality examples then fine tune evaluate and go back to collect more of the cases where the model fails. Collection is a loop not a one time step.

---

## 6. Examples

### 6.1 Beginner example

Collecting 100 real customer questions from the help centre search log and writing the correct answer for each one.

### 6.2 Intermediate example

Pulling six months of resolved tickets from Freshdesk or Zendesk exports keeping only those the customer rated as helpful and tagging each with its category such as refund delivery or payment.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Databricks built its Dolly 15k instruction dataset in 2023 by asking its own employees to write prompt and response pairs across categories such as brainstorming classification and summarisation. Because the examples were written for the purpose and released under a permissive CC BY SA licence the dataset could be used commercially.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small collection script that pulls examples from three sources keeps provenance on each one and rejects any example without a usable licence.

```python
import json
from collections import Counter

ALLOWED_LICENCES = {"internal", "cc-by-4.0", "apache-2.0"}

def from_help_centre():
    articles = [
        {"title": "Refund policy", "body": "Refunds are allowed within 30 days of purchase."},
        {"title": "Change delivery address", "body": "Open the order and tap Edit address before it ships."},
    ]
    for a in articles:
        yield {"prompt": f"What is your {a['title'].lower()}?", "response": a["body"],
               "source": "help_centre", "licence": "internal"}

def from_support_tickets():
    tickets = [
        {"id": 101, "customer": "How do I reset my password?", "agent": "Use the Forgot password link on the login page.", "resolved": True},
        {"id": 102, "customer": "Order not received", "agent": "", "resolved": False},
        {"id": 103, "customer": "Can I pay with UPI?", "agent": "Yes. UPI is available at checkout.", "resolved": True},
    ]
    for t in tickets:
        if t["resolved"] and t["agent"]:
            yield {"prompt": t["customer"], "response": t["agent"],
                   "source": f"ticket:{t['id']}", "licence": "internal"}

def from_public_dataset():
    rows = [
        {"q": "What is a credit note?", "a": "A document issued to reduce the amount a buyer owes.", "licence": "cc-by-4.0"},
        {"q": "What is GST?", "a": "Goods and Services Tax is India's indirect tax on supply of goods and services.", "licence": "unknown"},
    ]
    for r in rows:
        yield {"prompt": r["q"], "response": r["a"], "source": "public_faq", "licence": r["licence"]}

def collect():
    kept, rejected = [], []
    for gen in (from_help_centre, from_support_tickets, from_public_dataset):
        for ex in gen():
            (kept if ex["licence"] in ALLOWED_LICENCES else rejected).append(ex)
    return kept, rejected

if __name__ == "__main__":
    kept, rejected = collect()
    print(f"Kept {len(kept)} examples, rejected {len(rejected)} for licence")
    origin = Counter(ex["source"].split(":")[0] for ex in kept)
    print("By source:", dict(origin))
    with open("raw_dataset.jsonl", "w", encoding="utf-8") as f:
        for ex in kept:
            f.write(json.dumps(ex, ensure_ascii=False) + "\n")
    print("First line:", json.dumps(kept[0]))

```

### 7.2 Code explanation

- Each from_ function is one source. It yields examples in the same prompt and response shape with source and licence fields attached.
- from_support_tickets applies a selection rule: only resolved tickets with a real agent reply become examples.
- collect keeps examples whose licence is in ALLOWED_LICENCES and puts the rest aside so you can review them.
- The Counter shows how many examples came from each source which is a quick coverage check.
- The kept examples are written to raw_dataset.jsonl with one JSON object per line ready for the cleaning lesson.

### 7.3 Best coding practices

- Store source and licence fields on every example from the very first day.
- Write selection rules as code so the collection can be rerun when new data arrives.
- Keep rejected examples in a separate file with the reason so the decision can be reviewed.
- Never commit raw data containing PII to a git repository.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face datasets: load_dataset for public datasets with streaming=True for very large ones.
- pandas: reading CSV and Excel exports from internal tools.
- requests and BeautifulSoup or Scrapy: collecting your own public web pages where the site terms allow it.
- Presidio: detecting PII such as names and phone numbers before data moves further.

### 8.2 Frameworks

Pipeline tools such as Apache Airflow or Prefect schedule collection jobs that pull new tickets or documents every day and append them to the raw dataset.

### 8.3 Tools

Dataset cards on the Hugging Face Hub record the source licence and intended use of a dataset. Writing one for your own internal dataset is a cheap way to track provenance.

### 8.4 When to use each

Use a simple script like the one above for a first dataset of a few hundred examples. Move to a scheduled pipeline once new data arrives every day or comes from many systems.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Deliberate collection produces a dataset that matches the real task.
- Provenance makes it possible to trace a bad model output back to the examples that taught it.
- Licence checks protect the project from legal problems later.

### 9.2 Drawbacks

- Data from different sources has different formats and quality so it needs cleaning.
- Enough relevant data can take weeks to gather especially for rare cases.
- Real user data carries privacy duties under laws such as India's Digital Personal Data Protection Act 2023.

### 9.3 Trade-offs

Collection trades upfront effort for a dataset that genuinely reflects the target task. A few hundred well chosen examples usually beat many thousands of loosely related ones.

### 9.4 Common mistakes

- Collecting whatever is easy to get instead of what matches the production task.
- Not tracking provenance so a bad source cannot be found and removed later.
- Ignoring licences on public datasets.
- Collecting only common cases so the model fails on rare but important ones.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to collect a small high quality seed set first then grow it based on evaluation failures. Teams record licence and consent for every source.

### 10.2 Optimization techniques

Prioritise sources closest to real production traffic. Then add examples for categories where your counts are low.

### 10.3 Performance recommendations

Save source metadata from the start. Rebuilding it later from memory is slow and usually incomplete.

---

## 11. Real Company Usage

### 11.1 Google

Google's Flan Collection combined more than 1800 existing NLP tasks into one instruction tuning dataset and showed that wide task coverage improves fine tuned models.

### 11.2 OpenAI

OpenAI's fine tuning guide says the API needs at least 10 examples and that clear gains usually start at 50 to 100 well crafted examples.

### 11.3 Meta

Meta's LIMA paper fine tuned a 65B Llama model on only 1000 carefully curated examples and got strong results. It showed that careful collection matters more than volume.

### 11.4 Databricks

Databricks collected the Dolly 15k dataset from its own employees and released it for commercial use.

### 11.5 Amazon

Amazon Bedrock fine tuning expects the collected data as a JSONL file in an S3 bucket with one prompt and completion pair per line.

### 11.6 Microsoft

Microsoft's Phi model papers describe training on carefully selected textbook quality data. Choosing the data was treated as the main lever for model quality.

### 11.7 Production architecture

A typical production setup has scheduled collectors per source a licence and PII check and a raw JSONL store with provenance fields that feeds the cleaning stage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a collector that turns help centre articles and resolved tickets into one raw JSONL dataset with provenance.

### 12.2 Step-by-step implementation

1. Write one function per source that yields prompt and response examples.
2. Add source and licence fields and a selection rule for each source.
3. Combine all sources and write raw_dataset.jsonl.
4. Print counts per source and per category and note which categories need more examples.

### 12.3 Production-ready approach

A production version runs on a schedule reads from real exports checks licences and PII and keeps a report of counts for every run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is collecting data that looks relevant but reflects a slightly different task such as agent notes written for other agents instead of replies written for customers.

### 13.2 Debugging techniques

When a fine tuned model underperforms on one category check how many collected examples that category has and read twenty of them by hand.

### 13.3 Monitoring

Track dataset size and source distribution over time as new data continues to be collected.

### 13.4 Logging

Log the source of every collected example supporting later quality investigations.

### 13.5 Security

Remove or mask PII before data leaves the source system and restrict access to the raw dataset.

### 13.6 Cost optimization

Focus collection effort on the highest quality most relevant sources avoiding wasted effort on low-value data.

---

## 14. Summary

### 14.1 Key takeaways

- Dataset collection gathers raw examples that match the real target task.
- Quality and coverage matter more than raw volume.
- Track provenance and licence for every example from the start.

### 14.2 Important points to remember

- Collect deliberately from sources genuinely representative of the task.
- Track where every example came from from the very start.
- The next lesson covers dataset cleaning removing noise from what was collected.

### 14.3 Quick revision

Dataset collection deliberately gathers examples genuinely relevant to the target task tracking their source carefully for later use. The next lesson covers dataset cleaning removing noise from what was collected.

