# Domain Accuracy

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/domain-accuracy

Exact Accuracy and Partial Accuracy both covered earlier apply broadly across tasks. This lesson covers Domain Accuracy measuring correctness specifically against a specialized field's own facts and standards like medicine law or finance.

![A model answering questions inside a specialized field like medicine or law domain accuracy measuring correctness using that field's own specific standards a score that actually reflects expertise not just general language skill](../images/domain-accuracy/1785954288458-555137185.png)

*This is exactly what domain accuracy measures: real expertise within a specific field not just general language fluency.*

---

## 1. Introduction

### 1.1 What is it?

Domain Accuracy measures whether a model's answers are correct by the standards of a specialised field such as medicine or law or finance. The check is done by people qualified in that field or against a trusted source of that field such as a drug label or a statute or a regulator's circular. The score is the share of answers that pass that expert check.

### 1.2 Why does it exist?

General Accuracy covered earlier is a broad measure not tuned to any specific field. Domain Accuracy exists because a model can sound fluent and confident within a specialized field while being substantively wrong according to that field's real standards.

### 1.3 Why should you learn it?

This is essential for any application in a high stakes specialised domain. It closes out the accuracy lessons in this module. Relevance comes next and asks a different question which is whether the answer is even about what the user asked.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A general practitioner is trusted for everyday health questions but a specialist is needed to judge whether advice on a rare condition is actually correct. Domain accuracy checks a model's answer with that same specialist-level standard appropriate to the specific field involved.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal assistant model gave fluent confident-sounding answers that passed general accuracy checks easily but a legal expert later found several substantively wrong statements about actual law. Measuring domain accuracy using real legal review caught what general accuracy alone had missed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> General Accuracy covered earlier compares an answer with an expected answer but someone has to write that expected answer. In a specialised field only an expert can write it or judge it. A general reviewer will pass an answer that sounds right. An expert will notice that a dosage is for adults when the question was about a child or that a law was amended last year. Domain Accuracy is needed wherever that kind of error can hurt someone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Domain expert | A qualified person who reviews answers against a specific field's real standards |
| Domain specific reference | A trusted source of truth for a field such as a drug label or a statute or an accounting standard |
| Field specific error | A mistake only a genuine expert in that field would recognise |
| Rubric | A written checklist experts use so that different reviewers judge answers the same way |
| Inter rater agreement | How often two experts give the same verdict on the same answer often measured with Cohen's kappa |
| Confidence interval | The range in which the true accuracy probably lies given how few answers were reviewed |

### 3.2 Fundamental principles

General Accuracy covered earlier is a broad measure not tuned to any specific field. Domain Accuracy is measured against a specialized field's own specific facts and standards.

![General Accuracy covered earlier being a broad measure not tuned to any specific field compared with Domain Accuracy being measured against a specialized field's own specific facts and standards](../images/domain-accuracy/1785954291429-762848721.png)

*This comparison shows exactly why domain accuracy matters more than general accuracy for a specialized high-stakes application.*

### 3.3 Important components

- A domain expert providing genuine field-specific review.
- A domain-specific reference offering a trusted source of truth for that field.
- The domain accuracy score reflecting real field-appropriate correctness.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A question requiring genuine expertise in a specific field is asked.
> - The model's answer is checked against domain-specific references or experts.
> - Correctness is judged using that field's own standards not a generic one.
> - A domain accuracy score reflects true expertise in that specific field.

### 4.2 Internal processing

Inside the process the hard part is consistency. Experts first agree on a rubric that lists what a correct answer must contain and what counts as a dangerous error. Two experts review an overlapping set of answers so you can measure how often they agree. Only when agreement is good does the domain accuracy number mean anything. Because expert time is costly the reviewed set is a sample so the score must be reported with a confidence interval.

![A question requiring genuine expertise in a specific field the model's answer checked against domain-specific references or experts correctness judged using that field's own standards not a generic one a domain accuracy score reflecting true expertise in that specific field](../images/domain-accuracy/1785954293510-726742979.png)

*This flow is exactly the practical process behind measuring real field-appropriate correctness rather than general accuracy.*

### 4.3 Data flow

Data flows from production logs into a sampler that picks answers per field. The sample goes to a review queue where experts mark each answer against the rubric. Their verdicts are stored with the field and reviewer name. A script then computes accuracy per field with a confidence interval and flags any field that drops below its threshold.

![Why domain accuracy matters for specialized applications including a model being able to sound fluent in a specialized field while being substantively wrong general-purpose accuracy alone not being able to catch a field-specific error and being essential for high-stakes domains like medicine law or finance](../images/domain-accuracy/1785954296438-40673667.png)

*Recognizing these benefits together is exactly why domain accuracy is essential for any specialized high-stakes application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A specialized application like a legal or medical assistant model has domain experts or verified domain-specific references check the model's answers. Correctness is judged against that field's own real standards not a generic one producing a domain accuracy score reflecting whether the model is genuinely trustworthy in that field.

![A specialized application like a legal or medical assistant model domain experts or verified domain-specific references checking the model's answers correctness judged against that field's own real standards not a generic one a domain accuracy score reflecting whether the model is genuinely trustworthy in that field](../images/domain-accuracy/1785954302119-432675704.png)

*This end-to-end view is exactly how domain accuracy confirms whether a specialized model can genuinely be trusted in its field.*

### 5.2 Component interaction

- This closes out the accuracy lessons alongside Exact Accuracy and Partial Accuracy both covered earlier.
- Relevance comes next in this module since a field appropriate answer still needs to address the actual question.
- It also relates to Factual Correctness covered earlier applied within a specialised domain's own facts.

### 5.3 Scalability considerations

Domain expert review is expensive and slow so teams often combine a smaller expert-reviewed sample with a broader automated general accuracy check.

### 5.4 Where it fits in production

Domain accuracy is essential before deploying any model into medicine law finance or another field where a field-specific error could cause real harm.

---

## 6. Examples

### 6.1 Beginner example

Compare a cheap general check with expert verdicts for a personal finance assistant. The general check passes every answer. Tax and insurance experts disagree. This is the gap the lesson is about.

```python
import pandas as pd

reviews = pd.DataFrame({
    "field": ["tax", "tax", "tax", "tax", "insurance", "insurance", "insurance", "insurance"],
    "general_check": [True, True, True, True, True, True, True, True],
    "expert_verdict": [True, False, True, False, True, True, True, False],
})

print(reviews.groupby("field")[["general_check", "expert_verdict"]].mean())

# Output:
#            general_check  expert_verdict
# field                                   
# insurance            1.0            0.75
# tax                  1.0            0.50
```

### 6.2 Intermediate example

Before trusting expert scores check that the experts agree with each other. Two doctors review the same ten answers. Raw agreement looks high at 0.8 but Cohen's kappa corrects for agreement by chance and shows only moderate agreement. That is a sign the rubric needs to be tightened.

```python
from sklearn.metrics import cohen_kappa_score

doctor_a = [1, 1, 0, 1, 0, 1, 1, 0, 1, 1]
doctor_b = [1, 1, 0, 1, 1, 1, 1, 0, 1, 0]

agreement = sum(a == b for a, b in zip(doctor_a, doctor_b)) / len(doctor_a)
print("Raw agreement:", agreement)
print("Cohen's kappa:", round(cohen_kappa_score(doctor_a, doctor_b), 3))

# Output:
# Raw agreement: 0.8
# Cohen's kappa: 0.524
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A health insurance company adds an assistant that explains policy coverage. Every week it samples 50 answers. Two in house claims experts review them with a shared rubric. A third expert settles disagreements. The team publishes domain accuracy per policy type with a confidence interval and blocks a new prompt version if any policy type gets worse.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is domain accuracy per field with a 95 percent Wilson confidence interval. The expected output is shown as comments at the end.

```python
from collections import defaultdict
from statsmodels.stats.proportion import proportion_confint

def record_expert_review(question_id, field, expert_verdict, reviewer):
    return {"question_id": question_id, "field": field, "correct": expert_verdict, "reviewer": reviewer}

def domain_accuracy(reviews):
    by_field = defaultdict(list)
    for r in reviews:
        by_field[r["field"]].append(r["correct"])
    report = {}
    for field, verdicts in by_field.items():
        correct = sum(verdicts)
        n = len(verdicts)
        low, high = proportion_confint(correct, n, alpha=0.05, method="wilson")
        report[field] = {"n": n, "accuracy": round(correct / n, 3), "ci_95": (round(low, 3), round(high, 3))}
    return report

if __name__ == "__main__":
    reviews = [record_expert_review(f"med-{i}", "medicine", i % 5 != 0, "dr_rao") for i in range(40)]
    reviews += [record_expert_review(f"law-{i}", "law", i % 3 != 0, "adv_mehta") for i in range(12)]
    for field, stats in domain_accuracy(reviews).items():
        print(field, stats)

# Output:
# medicine {'n': 40, 'accuracy': 0.8, 'ci_95': (0.652, 0.895)}
# law {'n': 12, 'accuracy': 0.667, 'ci_95': (0.391, 0.862)}
```

### 7.2 Code explanation

- record_expert_review stores the field and the reviewer next to each verdict so scores can be split later.
- domain_accuracy groups verdicts by field because one blended number hides a weak field.
- proportion_confint with method wilson gives a 95 percent interval that behaves well for small samples.
- Law shows 0.667 accuracy from only 12 reviews. The interval runs from 0.391 to 0.862 so you need more reviews before drawing conclusions.
- Medicine has 40 reviews so its interval is much narrower.

### 7.3 Best coding practices

- Use genuinely qualified domain experts for review and give them a written rubric.
- Track domain accuracy separately for each field if your system spans more than one.
- Always report how many answers were reviewed and the confidence interval.
- Have two experts overlap on part of the sample and check agreement before trusting the scores.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Public domain benchmarks such as MedQA and LegalBench and FinanceBench support structured domain accuracy checks. Benchmarking was covered earlier in Prompting and APIs.
- Human Evaluation covered earlier in RAG and Vector Search is the mechanism behind expert review.
- statsmodels gives confidence intervals and scikit-learn gives Cohen's kappa for reviewer agreement.

### 8.2 Frameworks

Evaluation tools such as Hugging Face evaluate and lm-evaluation-harness can run public domain benchmarks automatically. Expert review itself is usually run as a custom workflow because every field has its own rubric.

### 8.3 Tools

Annotation tools such as Label Studio and Argilla let experts review model answers in a queue with a rubric and store their verdicts for scoring.

### 8.4 When to use each

Use general Accuracy covered earlier for broad checks and Domain Accuracy specifically before deploying into any high-stakes specialized field.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches a field-specific error general-purpose accuracy alone could never reveal.
- Essential for high-stakes domains like medicine law or finance.

### 9.2 Drawbacks

- Genuine domain expert review is expensive and does not scale as easily as automated checks.
- Finding qualified experts for every relevant field can be a real logistical challenge.

### 9.3 Trade-offs

Domain accuracy trades scalability and cost for the genuine field-specific trustworthiness a high-stakes application actually needs.

### 9.4 Common mistakes

- Relying only on general accuracy for a specialized high-stakes domain.
- Using a non-expert reviewer for a genuinely field-specific correctness judgment.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice requires genuine domain expert review before deploying any model into medicine law finance or another high-stakes specialized field.

### 10.2 Optimization techniques

Combine a smaller expert-reviewed sample with a broader automated general accuracy check for practical scalable coverage.

### 10.3 Performance recommendations

Track domain accuracy continuously not just once before launch since field-specific standards can themselves evolve over time.

---

## 11. Real Company Usage

### 11.1 Med-PaLM

Google's Med-PaLM work published in Nature in 2023 did not stop at multiple choice scores. Panels of physicians rated long form answers for scientific consensus and possible harm. It is a well known public example of expert led domain accuracy.

### 11.2 MedQA

MedQA is a public set of medical licensing exam style questions. Many medical LLM papers report accuracy on it as a first automatic check of domain knowledge before expert review.

### 11.3 HealthBench

OpenAI's HealthBench released in 2025 scores health conversations against rubrics written by physicians. It shows how a rubric turns expert judgement into a repeatable score.

### 11.4 LegalBench

LegalBench is a collaborative benchmark built with legal professionals that tests many kinds of legal reasoning. It is a public reference for domain accuracy in law.

### 11.5 FinanceBench

FinanceBench from Patronus AI asks questions about public company filings. Its results showed that general purpose models with retrieval still got many finance answers wrong.

### 11.6 Annotation tools

Open source tools such as Label Studio and Argilla are widely used to run expert review queues. Teams use them to collect domain verdicts that feed the score in section 7.

### 11.7 Production architecture

A typical production architecture in a specialized field requires ongoing domain expert review combined with broader automated accuracy checks for scale.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan and build a domain accuracy review process for a personal finance or health insurance assistant.

### 12.2 Step-by-step implementation

1. Identify the specific specialized field your assistant operates in.
2. Find or define access to a genuine domain expert or trusted domain-specific reference.
3. Build a review process where the expert checks a sample of model answers.
4. Describe how you would combine this with a broader automated accuracy check for scale.

### 12.3 Production-ready approach

A production-ready approach requires genuine domain expert review before launch combined with ongoing sampling to catch a field-specific error over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is relying only on general accuracy for a specialized field missing a field-specific error entirely.

### 13.2 Debugging techniques

When a specialized answer seems questionable escalate to a genuine domain expert rather than relying on general judgment alone.

### 13.3 Monitoring

Monitor domain accuracy through ongoing expert sampling since field-specific standards can themselves change over time.

### 13.4 Logging

Log every domain expert review clearly supporting a later audit of the specific standard applied.

### 13.5 Security

Treat a domain accuracy failure in a high-stakes field like medicine or law as a serious safety concern requiring immediate attention.

### 13.6 Cost optimization

Use a smaller representative expert-reviewed sample rather than reviewing every single answer balancing cost against real coverage.

---

## 14. Summary

### 14.1 Key takeaways

- Domain Accuracy measures correctness against a specific field's own real standards.
- A model can sound fluent while being substantively wrong within a specialized field.
- Genuine domain expert review is essential for medicine law finance and similar high-stakes fields.

### 14.2 Important points to remember

- Never rely on general accuracy alone for a specialised high stakes field.
- Use genuinely qualified domain experts with a rubric and report a confidence interval.
- Relevance comes next and checks whether an answer addresses the question asked.

### 14.3 Quick revision

Domain Accuracy measures a model's correctness against a specialized field's own real standards catching a field-specific error that general accuracy alone could never reveal. This completes the accuracy-focused lessons in this module.

