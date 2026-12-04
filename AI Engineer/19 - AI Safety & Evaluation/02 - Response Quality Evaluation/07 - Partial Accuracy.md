# Partial Accuracy

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/partial-accuracy

Exact Accuracy covered in the previous lesson gives no credit for a close but imperfect answer. This lesson covers Partial Accuracy scoring how close a model's answer actually came recognizing real value in an answer that is genuinely useful even if not perfect.

![A model's answer that is close but not a perfect match to the expected one partial accuracy giving real credit based on how close it actually came a fairer score that recognizes a genuinely useful almost-right answer](../images/partial-accuracy/1785954176991-710494797.png)

*This is exactly what partial accuracy provides: fair credit for an answer that is close even when it falls short of a perfect match.*

---

## 1. Introduction

### 1.1 What is it?

Partial Accuracy gives a score between 0 and 1 based on how much of the expected answer the model got right. For a structured answer it is the share of fields that match. For a short text answer it is usually the word overlap with the reference measured as token F1. A fully right answer scores 1 and a fully wrong one scores 0 while an almost right one lands in between.

### 1.2 Why does it exist?

Exact Accuracy covered in the previous lesson is all or nothing with no credit for being close. Partial Accuracy exists for tasks where a close mostly correct answer still has real meaningful value.

### 1.3 Why should you learn it?

This is the more forgiving counterpart to Exact Accuracy covered in the previous lesson and fits many real-world tasks better than a strict all-or-nothing standard.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who gets most of a multi-part exam question right deserves partial credit not a zero simply because one part was wrong. Partial accuracy gives a model's answer that same fair proportional credit.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team extracting multiple fields from a document found their model usually got most fields right but occasionally missed one and exact accuracy scored every one of those cases as a complete failure. Partial accuracy revealed the model was actually performing quite well overall.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Exact Accuracy covered in the previous lesson treats a close mostly correct answer the same as a completely wrong one. Partial Accuracy is needed to recognize the real meaningful difference between those two very different outcomes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Overlap score | A measure of how much of the correct answer was captured |
| Field level scoring | Checking individual fields separately in a multi part answer |
| Token F1 | Word overlap score that balances precision and recall between answer and reference as used by SQuAD |
| Weighted score | A partial score where important fields count for more than minor ones |
| Critical field | A field that must be correct no matter how high the rest of the score is |
| Partial credit | A score reflecting how close an answer came instead of pass or fail |

### 3.2 Fundamental principles

Exact Accuracy covered in the previous lesson is all or nothing with no credit for being close. Partial Accuracy scales credit with how close the answer came. The key design choice is the unit of credit. It can be a field or a word or a list item. Pick the unit that matches what your users actually need to be correct.

![Exact Accuracy covered in the previous lesson being all or nothing with no credit for being close compared with Partial Accuracy scaling credit with how close the answer actually came](../images/partial-accuracy/1785954184523-443316753.png)

*This comparison shows exactly why partial accuracy fits many real tasks better than a strict all-or-nothing standard.*

### 3.3 Important components

- The overlap or similarity measure quantifying how close an answer actually came.
- Field-level scoring useful for a multi-part answer with several individually checkable pieces.
- The resulting partial credit score reflecting real proportional performance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model's answer differs somewhat from the expected one.
> - The degree of overlap or similarity is measured directly.
> - A partial credit score reflects how close the answer actually came.
> - A genuinely useful almost-right answer scores meaningfully above zero.

### 4.2 Internal processing

Inside the scorer the answer is split into units. Each unit is compared with its expected value using the strictest rule that still makes sense. Exact match works for IDs and dates. Token overlap works for names and short phrases. The unit scores are then averaged with weights so that a wrong amount hurts more than a wrong city name.

![A model's answer differing somewhat from the expected one the degree of overlap or similarity measured directly a partial credit score reflecting how close the answer actually came a genuinely useful almost-right answer scoring meaningfully above zero](../images/partial-accuracy/1785954188055-983381778.png)

*This flow is exactly the practical process behind fairly scoring an answer that is close but not perfect.*

### 4.3 Data flow

Data flows from the expected record and the model output into a per unit comparator. The comparator returns one score per unit plus a list of failed units. These roll up into a weighted partial accuracy for the answer and then into an average for the whole dataset. Keeping the failed units lets you see which field is weak.

![Why partial accuracy matters for tasks with room to be close but not exact including recognizing real meaningful value in an almost-right answer fitting tasks like multi-field extraction where getting most fields right still counts and giving more useful feedback for debugging than a blunt pass-fail verdict](../images/partial-accuracy/1785954190761-135841567.png)

*Recognizing these benefits together is exactly why partial accuracy fits many real-world tasks better than a strict pass-fail standard.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A multi-field extraction task with several correct values expected has each field checked individually against its expected value. A partial credit score reflects the proportion of fields extracted correctly producing a fairer more informative score than a simple all-or-nothing verdict.

![A multi-field extraction task with several correct values expected each field checked individually against its expected value a partial credit score reflecting the proportion of fields extracted correctly a fairer more informative score emerging than a simple all-or-nothing verdict](../images/partial-accuracy/1785954192671-25004014.png)

*This end-to-end view is exactly how partial accuracy turns a multi-part task into a fair proportional score.*

### 5.2 Component interaction

- The next lesson covers Domain Accuracy measuring accuracy specifically within a specialized field.
- This is the more forgiving counterpart to Exact Accuracy covered in the previous lesson.
- It also relates to Completeness covered later that checks whether an answer captured everything expected.

### 5.3 Scalability considerations

Partial accuracy scoring like field-level comparison can be automated at scale similarly to exact accuracy just with a more nuanced comparison step.

### 5.4 Where it fits in production

Partial accuracy fits multi-field extraction summarization or any task where a close but imperfect answer still has real usable value.

---

## 6. Examples

### 6.1 Beginner example

Score a KYC extraction with five fields where the model got four right. Exact accuracy gives 0 for this record while partial accuracy gives 0.8. Notice that the one wrong field is the amount. That is the problem weighting solves in section 7.

```python
expected = {"name": "Priya Sharma", "pan": "ABCDE1234F", "city": "Pune", "amount": "25000", "date": "2026-04-01"}
extracted = {"name": "Priya Sharma", "pan": "ABCDE1234F", "city": "Pune", "amount": "2500", "date": "2026-04-01"}

correct = [k for k in expected if extracted.get(k) == expected[k]]
print("Correct fields:", correct)
print("Partial accuracy:", len(correct) / len(expected))
print("Exact accuracy:", float(extracted == expected))

# Output:
# Correct fields: ['name', 'pan', 'city', 'date']
# Partial accuracy: 0.8
# Exact accuracy: 0.0
```

### 6.2 Intermediate example

Measure word overlap between a short answer and the reference with token F1. This is the same idea SQuAD uses next to Exact Match. An answer of New Delhi for the reference Delhi earns partial credit instead of zero.

```python
from collections import Counter

def token_f1(prediction, reference):
    pred = prediction.lower().split()
    ref = reference.lower().split()
    common = sum((Counter(pred) & Counter(ref)).values())
    if common == 0:
        return 0.0
    precision = common / len(pred)
    recall = common / len(ref)
    return round(2 * precision * recall / (precision + recall), 3)

print(token_f1("New Delhi", "Delhi"))
print(token_f1("the capital is Delhi", "Delhi"))
print(token_f1("Mumbai", "Delhi"))

# Output:
# 0.667
# 0.4
# 0.0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team extracting clauses from rental agreements scores each clause such as rent and deposit and lock in period separately. Rent and deposit are marked critical. A record with a wrong rent fails review even if every other clause is right. The dashboard shows partial accuracy per clause so the team knows the model struggles with lock in periods written in words.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is weighted partial accuracy with a critical field check for multi field extraction. The expected output is shown as comments at the end.

```python
def partial_accuracy(extracted, expected, weights=None, critical=()):
    weights = weights or {}
    total = sum(weights.get(k, 1.0) for k in expected)
    earned = 0.0
    failed = []
    for key, value in expected.items():
        if extracted.get(key) == value:
            earned += weights.get(key, 1.0)
        else:
            failed.append(key)
    score = earned / total
    critical_ok = not any(k in failed for k in critical)
    return {"score": round(score, 3), "failed": failed, "critical_ok": critical_ok}

if __name__ == "__main__":
    expected = {"name": "Alice", "amount": "500", "date": "2026-01-01"}
    extracted = {"name": "Alice", "amount": "500", "date": "2026-02-01"}
    print(partial_accuracy(extracted, expected))

    weights = {"name": 1.0, "amount": 3.0, "date": 1.0}
    wrong_amount = {"name": "Alice", "amount": "5000", "date": "2026-01-01"}
    print(partial_accuracy(wrong_amount, expected))
    print(partial_accuracy(wrong_amount, expected, weights, critical=("amount",)))

# Output:
# {'score': 0.667, 'failed': ['date'], 'critical_ok': True}
# {'score': 0.667, 'failed': ['amount'], 'critical_ok': True}
# {'score': 0.4, 'failed': ['amount'], 'critical_ok': False}
```

### 7.2 Code explanation

- partial_accuracy checks each field and adds its weight to the earned total when it matches.
- With equal weights a wrong date and a wrong amount both score 0.667. That hides how much worse a wrong amount is.
- Giving amount a weight of 3 drops the score to 0.4 for the wrong amount case.
- critical_ok becomes False when a critical field fails so the record can be blocked whatever the score.
- The failed list tells you exactly which field to debug.

### 7.3 Best coding practices

- Score individual pieces of a multi part answer separately rather than the whole answer as one unit.
- Choose a comparison rule per field such as exact match for IDs and token F1 for names.
- Weight important fields and mark the ones that must never be wrong as critical.
- Report exact accuracy next to partial accuracy so a rising partial score does not hide a flat exact score.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ROUGE covered later in Generation Metrics is a common partial credit measure based on word overlap.
- The evaluate library covered earlier in the Hugging Face Ecosystem includes the squad metric which reports both exact match and token F1.
- rapidfuzz and Python's difflib give character level similarity for names and addresses with small typos.

### 8.2 Frameworks

Evaluation Frameworks covered earlier commonly support partial accuracy alongside exact accuracy for a fuller picture.

### 8.3 Tools

Evaluation Datasets covered earlier need clearly structured expected answers to support field-level partial scoring.

### 8.4 When to use each

Use Exact Accuracy covered in the previous lesson when a perfect match is genuinely required and Partial Accuracy when a close answer still has real value.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Recognizes real meaningful value in an almost-right answer.
- Gives more useful feedback for debugging than a blunt pass-fail verdict.

### 9.2 Drawbacks

- Choosing a fair meaningful similarity measure can be more subjective than a strict exact match.
- A high partial score can sometimes mask one critical field being completely wrong.

### 9.3 Trade-offs

Partial accuracy trades some strictness for a fairer more nuanced picture of real proportional performance.

### 9.4 Common mistakes

- Treating every field as equally important when one specific field might actually be far more critical.
- Using partial accuracy for a task that genuinely needs a strict all-or-nothing standard.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice weights critical fields more heavily when computing partial accuracy for a multi-field task.

### 10.2 Optimization techniques

Combine partial accuracy with exact accuracy for a fuller more complete picture of real performance.

### 10.3 Performance recommendations

Choose a similarity measure genuinely appropriate to the task rather than defaulting to a generic overlap score.

---

## 11. Real Company Usage

### 11.1 SQuAD token F1

The SQuAD benchmark reports token F1 alongside Exact Match. F1 gives partial credit when the predicted answer span overlaps the correct span. Most extractive question answering papers still report both numbers.

### 11.2 ROUGE for summaries

Summarisation benchmarks such as CNN DailyMail report ROUGE scores. ROUGE counts overlapping words and word sequences with a reference summary so a summary that captures most points scores partly.

### 11.3 Named entity recognition

The seqeval library used for CoNLL style entity tagging reports precision and recall and F1 per entity type. Teams read the per type scores to see which entity type the model misses.

### 11.4 Document AI benchmarks

Form understanding datasets such as FUNSD and receipt datasets such as SROIE and CORD are scored field by field. This is exactly the field level partial accuracy from this lesson applied to scanned documents.

### 11.5 Code generation

Code benchmarks such as HumanEval report pass@k which is all or nothing per problem. Some teams also track the share of unit tests passed per problem as a partial signal while debugging.

### 11.6 Open source eval tools

Tools such as the Hugging Face evaluate library and promptfoo let you plug in custom per field scorers. They make it easy to report partial and exact accuracy side by side.

### 11.7 Production architecture

A typical production architecture uses partial accuracy for multi-field extraction tasks weighting critical fields more heavily in the final score.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan and build a weighted partial accuracy scorer for a KYC or invoice extraction feature.

### 12.2 Step-by-step implementation

1. Define the individual fields your extraction task expects.
2. Score each field individually against its expected value.
3. Compute an overall partial accuracy score across all fields.
4. Describe how you would weight a more critical field more heavily than a minor one.

### 12.3 Production-ready approach

A production-ready approach scores individual fields separately weights critical fields appropriately and combines partial and exact accuracy for a full picture.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is treating every field as equally weighted hiding a critical field failure behind a high overall partial score.

### 13.2 Debugging techniques

When partial accuracy looks high but real-world results seem off check whether a specific critical field is disproportionately failing.

### 13.3 Monitoring

Monitor partial accuracy per field individually not just as one aggregated score to spot a specific recurring weak spot.

### 13.4 Logging

Log per-field results supporting a detailed breakdown of exactly where a model tends to fall short.

### 13.5 Security

Ensure a critical safety-relevant field is checked strictly even if other fields tolerate a more forgiving partial score.

### 13.6 Cost optimization

Partial accuracy scoring is generally cheap to compute similar in cost to exact accuracy.

---

## 14. Summary

### 14.1 Key takeaways

- Partial Accuracy gives credit proportional to how close an answer actually came.
- It fits multi-field extraction and other tasks where a close answer still has real value.
- Weighting critical fields more heavily avoids hiding an important failure behind a high overall score.

### 14.2 Important points to remember

- Score individual fields or pieces separately for a more informative result.
- Weight critical fields more heavily than minor ones.
- The next lesson covers Domain Accuracy measuring accuracy specifically within a specialized field.

### 14.3 Quick revision

Partial Accuracy gives fair proportional credit for how close an answer actually came recognizing real value in an almost-right result rather than a strict all-or-nothing verdict. The next lesson covers Domain Accuracy measuring accuracy specifically within a specialized field.

