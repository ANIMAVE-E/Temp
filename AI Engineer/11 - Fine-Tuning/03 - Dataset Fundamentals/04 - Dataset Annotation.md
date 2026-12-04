# Dataset Annotation

*AI Engineer › Fine-Tuning › Dataset Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/dataset-annotation

The previous lesson covered dataset formatting: shaping clean data into the right structure. This lesson covers dataset annotation. It is the process of adding the labels or ideal answers a model learns from.

![A raw example with a label or answer added by a human becoming an example the model can actually learn from](../images/dataset-annotation/1785847238288-662759527.png)

*This is exactly what dataset annotation does: it adds the correct answer or label that turns a raw example into something a model can learn from.*

---

## 1. Introduction

### 1.1 What is it?

Dataset annotation is the process of attaching the correct target to each example. For a classifier the target is a label such as refund or delivery. For LLM fine tuning it is often an ideal assistant reply written or corrected by an expert. For preference tuning methods such as DPO it is a choice between two replies marking which one is better.

### 1.2 Why does it exist?

Supervised fine tuning learns by copying targets. Raw customer questions alone teach nothing. Old agent replies are often rushed or wrong. Annotation provides a target that shows exactly the behaviour you want.

### 1.3 Why should you learn it?

Annotation is usually the most expensive part of a fine tuning project because it needs people. Knowing how to write guidelines measure agreement and use model assisted labelling decides whether that money produces a consistent dataset or a noisy one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student learning from graded homework improves because they see exactly what the correct answer was not just the question. Dataset annotation gives a model this same kind of clear correct answer to learn from.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Raw customer questions without any correct answer attached give a model nothing concrete to learn from dataset annotation solves this by adding the correct desired answer to each one.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset formatting covered in the previous lesson shapes the structure annotation is what actually fills that structure with the correct answer the model needs to learn.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Annotator | A person or model that adds labels or answers to examples |
| Label | The correct category or answer attached to an example |
| Annotation guidelines | A written document with definitions examples and edge cases so annotators label the same way |
| Inter annotator agreement | How often two annotators give the same label on the same example |
| Cohen's kappa | An agreement score for two annotators that corrects for agreement expected by chance. 1 is perfect and 0 is chance level |
| Adjudication | Resolving disagreements by majority vote or by an expert reviewer |
| Preference pair | Two replies to one prompt marked as chosen and rejected used for DPO style tuning |

### 3.2 Fundamental principles

Unlabelled data gives a model no clear signal. Labelled data does but only if the labels are consistent. If annotators disagree on 30 percent of examples the model is trained on contradictions. That is why annotation always comes with guidelines an agreement check and a way to settle disagreements.

![Unlabeled data giving no clear signal compared with annotated data providing a clear guiding signal](../images/dataset-annotation/1785847240057-56980706.png)

*This comparison is exactly why annotation matters: without it a model has nothing concrete to actually learn toward.*

### 3.3 Important components

- Guidelines: label definitions with positive and negative examples and rules for edge cases.
- Annotators: domain experts crowd workers or an LLM that pre labels for humans to check.
- An annotation tool: shows one example at a time and records the label and who gave it.
- Quality control: a double labelled sample agreement scores and adjudication of conflicts.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write guidelines with a definition and two or three examples for every label.
> - Run a pilot where two or three annotators label the same 50 to 100 examples.
> - Measure agreement and fix the guidelines wherever annotators disagree.
> - Label the full set with a sample of about 10 percent double labelled.
> - Adjudicate disagreements and store the final label with who labelled it.

### 4.2 Internal processing

An example is shown to an annotator who gives a label. A sample goes to a second annotator too. Matching labels are accepted. Conflicts go to majority vote or an expert reviewer. The agreement score on the shared sample tells you whether the guidelines are clear enough.

![A raw input shown to a human annotator providing the correct label added to the dataset as a labeled example](../images/dataset-annotation/1785847241623-25268391.png)

*This flow is exactly the standard annotation pattern turning raw input into a genuine training example with a clear target.*

### 4.3 Data flow

Quality annotation relies on clear guidelines more than one annotator on a sample spot checks and regular agreement measurement. A Cohen's kappa above about 0.8 is usually treated as strong agreement and values near 0.4 or lower mean the guidelines need work.

![Annotation quality controls including clear guidelines multiple annotators per example and spot checks for consistency](../images/dataset-annotation/1785847243152-782160372.png)

*These are exactly the controls that keep annotation quality high across a large dataset with many contributors.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A raw dataset goes to an annotation tool. Optionally an LLM pre labels each example first. Humans accept or correct the labels. The output is a labelled dataset plus an agreement report.

![A raw dataset going through annotation with human or model assisted labeling producing a labeled dataset](../images/dataset-annotation/1785847244630-700200497.png)

*This end-to-end view is exactly how dataset annotation fits within the broader dataset fundamentals covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers data deduplication which removes repeated examples from the dataset.
- This step fills the target field that dataset formatting from the previous lesson defined.
- Human evaluation in the RAG & Vector Search part of this course uses the same ideas of guidelines and agreement. Preference data for DPO comes up again later in the fine tuning course.

### 5.3 Scalability considerations

To annotate thousands of examples teams use model assisted annotation: an LLM drafts a label or answer and a human only confirms or fixes it. This is much faster than labelling from scratch but humans must still check a sample carefully because annotators tend to accept the model's suggestion.

### 5.4 Where it fits in production

Production teams keep guidelines versioned. When a guideline changes they relabel the affected examples so old and new labels do not conflict.

---

## 6. Examples

### 6.1 Beginner example

A support expert rewrites 200 old agent replies into clear polite ideal answers that follow the company tone.

### 6.2 Intermediate example

Three annotators label 8 support tickets into five categories. Two annotators score a Cohen's kappa of 0.54 and the three way majority vote settles every conflict as shown in the code below.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's InstructGPT paper describes hiring about 40 contractors who wrote demonstration answers and ranked model outputs. The team screened labellers for agreement with researchers and gave them detailed written instructions. That human data was used to fine tune GPT-3 into InstructGPT.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is code that measures agreement between annotators with raw agreement and Cohen's kappa and then settles labels by majority vote.

```python
from collections import Counter
from sklearn.metrics import cohen_kappa_score

tickets = [
    "Money debited but order not placed",
    "Want to return the shoes",
    "Delivery boy was rude",
    "Refund not received after return",
    "Change my delivery address",
    "Package arrived damaged",
    "Coupon code not working",
    "Item missing from my order",
]
annotator_a = ["payment", "return", "complaint", "refund", "delivery", "complaint", "payment", "complaint"]
annotator_b = ["payment", "return", "complaint", "return", "delivery", "return", "payment", "delivery"]
annotator_c = ["payment", "return", "complaint", "refund", "delivery", "return", "payment", "complaint"]

raw = sum(a == b for a, b in zip(annotator_a, annotator_b)) / len(tickets)
kappa = cohen_kappa_score(annotator_a, annotator_b)
print(f"A vs B raw agreement: {raw:.2f}")
print(f"A vs B Cohen's kappa: {kappa:.2f}")

final = []
for text, labels in zip(tickets, zip(annotator_a, annotator_b, annotator_c)):
    label, votes = Counter(labels).most_common(1)[0]
    status = "agreed" if votes == 3 else "majority" if votes == 2 else "needs_review"
    final.append({"text": text, "label": label, "votes": votes, "status": status})

print(Counter(row["status"] for row in final))
for row in final:
    if row["status"] != "agreed":
        print(row)

```

Running the file prints:

```text
A vs B raw agreement: 0.62
A vs B Cohen's kappa: 0.54
Counter({'agreed': 5, 'majority': 3})
{'text': 'Refund not received after return', 'label': 'refund', 'votes': 2, 'status': 'majority'}
{'text': 'Package arrived damaged', 'label': 'return', 'votes': 2, 'status': 'majority'}
{'text': 'Item missing from my order', 'label': 'complaint', 'votes': 2, 'status': 'majority'}
```

### 7.2 Code explanation

- Each annotator list holds one label per ticket in the same order.
- Raw agreement counts matching labels: A and B agree on 5 of 8 tickets.
- cohen_kappa_score from scikit-learn corrects for chance agreement. Its value of 0.54 is only moderate so the guidelines for refund versus return need clearer rules.
- The loop takes all three labels for each ticket and uses Counter to find the majority label.
- Tickets where only two of three agree are printed for an expert to confirm. With no majority at all a ticket would be marked needs_review.

### 7.3 Best coding practices

- Measure agreement on a shared sample before labelling at scale.
- Report Cohen's kappa or Krippendorff's alpha and not only raw agreement.
- Store who labelled each example and which guideline version they used.
- Treat low agreement as a guideline problem first and an annotator problem second.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Label Studio: open source annotation tool for text image and audio tasks.
- Argilla: open source tool for LLM data annotation including preference pairs integrated with the Hugging Face Hub.
- Prodigy: scriptable annotation tool from the makers of spaCy.
- scikit-learn and the krippendorff package: agreement scores such as Cohen's kappa and Krippendorff's alpha.

### 8.2 Frameworks

Managed services such as Amazon SageMaker Ground Truth Scale AI and Labelbox provide annotation workforces and tooling when you cannot staff annotators yourself.

### 8.3 Tools

Model assisted annotation uses an LLM to pre label examples. Label Studio and Argilla both support showing model suggestions that humans accept or correct.

### 8.4 When to use each

Use in house domain experts for small high stakes datasets such as medical or legal answers. Use managed workforces for large simple labelling. Use LLM pre labelling with human review to cut cost on everything in between.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Annotation gives a model the clear target it needs to learn.
- Agreement scores give a concrete measure of label quality.
- Well written guidelines make the dataset reproducible when new annotators join.

### 9.2 Drawbacks

- Human annotation is slow and costly at scale.
- Inconsistent annotators add contradictory labels.
- Model assisted labels can pass the model's own mistakes into the dataset if humans just click accept.

### 9.3 Trade-offs

Annotation trades time and money for a clean learning signal. Double labelling everything is expensive so most teams double label a sample and spend the saved budget on more examples.

### 9.4 Common mistakes

- Starting large scale labelling without a pilot round and guidelines.
- Reporting only raw agreement which looks high when one label is very common.
- Letting annotators label without seeing edge case examples.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is written guidelines a pilot round agreement measurement on a double labelled sample and adjudication of conflicts.

### 10.2 Optimization techniques

Use LLM pre labelling so humans review instead of starting from scratch and send only low confidence examples for full human labelling.

### 10.3 Performance recommendations

Double label a fresh sample every week to catch drift in annotation quality.

---

## 11. Real Company Usage

### 11.1 Google

Google's Search Quality Rater Guidelines are a public example of detailed annotation guidelines used to train thousands of human raters.

### 11.2 OpenAI

OpenAI's InstructGPT paper describes contractors who wrote demonstrations and ranked outputs under detailed instructions with agreement checks.

### 11.3 Meta

Meta's Llama 2 paper reports collecting over one million human preference comparisons to train its reward models.

### 11.4 Anthropic

Anthropic released the HH-RLHF dataset of human preference comparisons between helpful and harmless assistant replies.

### 11.5 Amazon

Amazon offers SageMaker Ground Truth as a managed annotation service with human workforces and automated labelling.

### 11.6 Microsoft

Microsoft researchers published work on using GPT models to assist human annotators and showed that model drafts with human review can cut labelling cost.

### 11.7 Production architecture

A typical production system has versioned guidelines an annotation tool with LLM suggestions a double labelled sample for agreement and an adjudication queue.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small agreement checker for a ticket classification task and use it to improve your guidelines.

### 12.2 Step-by-step implementation

1. Write short guidelines for five ticket categories.
2. Ask two friends or classmates to label the same 20 tickets.
3. Compute raw agreement and Cohen's kappa with scikit-learn.
4. Find the label pairs they confuse most often and add rules for them to the guidelines.

### 12.3 Production-ready approach

A production version uses an annotation tool tracks annotator and guideline version on every label and runs agreement checks on a sample every week.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is ambiguous annotation guidelines leading different annotators to interpret the same example differently.

### 13.2 Debugging techniques

When annotator agreement is low review whether the guidelines themselves are actually clear and unambiguous.

### 13.3 Monitoring

Track annotator agreement rates over time watching for drift as guidelines or annotators change.

### 13.4 Logging

Log which annotator and which guideline version produced each label so quality problems can be traced.

### 13.5 Security

Show annotators only the data they need. Mask PII before annotation and use access controls on annotation tools.

### 13.6 Cost optimization

LLM pre labelling with human review can significantly reduce cost but check a random sample for blind acceptance.

---

## 14. Summary

### 14.1 Key takeaways

- Annotation adds the labels or ideal answers a model learns from.
- Guidelines agreement scores and adjudication keep labels consistent.
- Model assisted labelling scales annotation but needs human checks.

### 14.2 Important points to remember

- Write clear specific annotation guidelines before annotation begins.
- Measure annotator agreement regularly to catch quality issues early.
- The next lesson covers data deduplication removing repeated examples from the dataset.

### 14.3 Quick revision

Dataset annotation adds the correct labels a model needs to learn from with clear guidelines and measured agreement keeping quality high. The next lesson covers data deduplication removing repeated examples from the dataset.

