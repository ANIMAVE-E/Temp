# Exact Match

*AI Engineer › Fine-Tuning › Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/exact-match

The previous lesson covered BERTScore comparing meaning using embeddings. This lesson covers exact match a much stricter metric that only counts an answer as correct if it matches the true answer identically.

![A generated answer and true answer checked for an identical match scored as fully correct or fully wrong](../images/exact-match/1785870434617-985193484.png)

*This is exactly what exact match does: it checks whether a generated answer is identical to the true answer scoring it as fully correct or fully wrong with no in-between.*

---

## 1. Introduction

### 1.1 What is it?

Exact match (EM) scores a generated answer as 1 if it is identical to a correct answer after normalisation and 0 otherwise. The score for a whole test set is the average of these 1s and 0s so it is simply the percentage of answers that matched.

Normalisation is the part that makes exact match practical. The standard version from the SQuAD question answering benchmark lowercases the text and removes punctuation and the articles a and an and the and collapses extra spaces. Without it the answer The Eiffel Tower. would not match Eiffel Tower.

### 1.2 Why does it exist?

Exact match exists because many tasks have one specific correct answer. A date or a number or a name or a multiple choice letter is either right or wrong. For these tasks a strict check is easier to trust than a similarity score and it needs no model or embeddings to compute.

### 1.3 Why should you learn it?

Exact match is one of the simplest and most interpretable evaluation metrics. You will see it in question answering benchmarks such as SQuAD and in maths benchmarks such as GSM8K where the final number is compared exactly. Knowing its normalisation rules and its blind spots helps you read these scores correctly in the benchmark evaluation lesson that comes next.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A math test question with one specific correct numeric answer leaves no room for partial credit based on close but wrong answers. Exact match evaluates a model's answer the same strict way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team builds a bot that answers questions about IFSC codes and PIN codes and account limits for a bank. Each question has one correct value. A near miss such as a wrong digit is still a wrong answer for the customer. Exact match measures exactly this kind of strict correctness.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> BERTScore covered in the previous lesson allows partial credit for close meaning. Exact match instead applies a strict standard suited to tasks with one genuinely correct answer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Exact match (EM) | A score of 1 if the normalised prediction equals a normalised correct answer and 0 otherwise |
| Normalisation | Cleanup applied to both texts before comparing such as lowercasing and removing punctuation and articles |
| Gold answers | The list of accepted correct answers for a question. A prediction counts if it matches any one of them |
| Answer extraction | Pulling the final answer such as the last number out of a longer model response before comparing |
| Token F1 | A softer companion metric that gives partial credit based on overlapping words |

### 3.2 Fundamental principles

BERTScore gives partial credit for close meaning. Exact match is all or nothing. Three principles make it fair.

- Normalise both sides the same way. Otherwise formatting differences count as errors.
- Allow several gold answers. New Delhi and Delhi may both be acceptable. The score is the best match across all of them.
- Extract before comparing. Chat models wrap the answer in a sentence so you first pull out the final answer and then compare.

![BERTScore allowing partial credit for close meaning compared with exact match being all or nothing with no partial credit](../images/exact-match/1785870436555-474326719.png)

*This comparison is exactly why exact match suits a different more narrowly defined kind of task than BERTScore or BLEU.*

### 3.3 Important components

- Normalisation is the cleanup applied before comparing answers.
- Gold answers are the list of accepted correct responses an output is checked against.
- Answer extraction pulls the final answer from a long response.
- Token F1 is often reported next to EM to show how close the wrong answers were.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model produces an answer.
> - Normalize the text like lowercasing and trimming spaces.
> - Compare it directly against the true answer.
> - Score 1 if identical 0 otherwise.

### 4.2 Internal processing

The model's answer is first reduced to its final answer if needed. The prediction and every gold answer are then normalised. The prediction is compared with each gold answer and the score is 1 if any comparison is equal. The test set score is the mean over all questions.

![A model's answer normalized compared directly against the true answer scoring 1 if identical and 0 otherwise](../images/exact-match/1785870438037-838963667.png)

*This flow is exactly the simple strict comparison process behind the exact match metric.*

### 4.3 Data flow

Data flows from the test set of questions and gold answers to the model and then through answer extraction and normalisation to a 1 or 0 per question and finally to an average score. Exact match fits best for short well defined answers.

![Exact match fitting best for short well-defined answers like facts or numbers and question answering with a single correct answer](../images/exact-match/1785870439572-252465479.png)

*This is exactly the kind of task where exact match's strict all-or-nothing standard makes the most sense.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A question answering model has generated answers compared directly to true answers computing an exact match score across the test set used for tasks with a single well-defined correct answer.

![A question answering model with generated answers compared directly to true answers exact match score computed used for well-defined correct answer tasks](../images/exact-match/1785870441424-412621260.png)

*This end-to-end view is exactly how exact match fits into evaluating tasks with a clear single correct response.*

### 5.2 Component interaction

- The next lesson covers benchmark evaluation where exact match is the scoring rule for many well known test suites.
- This connects directly to BERTScore and BLEU and ROUGE covered in earlier lessons as more lenient alternatives for tasks without a single correct answer.
- It also connects to hallucination evaluation later in this module where a wrong exact value is often a hallucinated fact.

### 5.3 Scalability considerations

Exact match computes extremely quickly since it is only a string comparison after normalisation. It needs no GPU and no extra model so it can run on millions of answers in seconds. The expensive part of the evaluation is generating the answers not scoring them.

### 5.4 Where it fits in production

Production question answering and data extraction systems use exact match for fields with one correct value such as an invoice number or a date. For free text answers teams pair it with token F1 or BERTScore or human review.

---

## 6. Examples

### 6.1 Beginner example

Score five answers by hand. The model says Paris and the gold is paris so EM is 1 after lowercasing. The model says 1947 and the gold is 15 August 1947 so EM is 0 even though the year is right. Token F1 for that pair is 0.5 which shows the partial overlap. The code in section 7 computes both.

### 6.2 Intermediate example

Maths benchmarks such as GSM8K compare only the final number. The model writes its working so the evaluator extracts the last number in the response and then applies exact match.

```python
import re

def extract_final_number(text):
    numbers = re.findall(r"-?\d[\d,]*\.?\d*", text)
    if not numbers:
        return None
    return numbers[-1].replace(",", "").rstrip(".")

outputs = [
    ("Each box has 12 pens so 5 boxes have 5 x 12 = 60 pens. The answer is 60.", "60"),
    ("Total cost is 3 x 250 = 750 rupees plus 50 delivery so 800.", "800"),
    ("Half of 1,500 is 750 so she saved 750", "750"),
    ("He walks 4 km a day for 7 days which is 24 km.", "28"),
]

correct = 0
for text, gold in outputs:
    predicted = extract_final_number(text)
    match = int(predicted == gold)
    correct += match
    print(f"predicted={predicted} gold={gold} EM={match}")
print(f"Exact match accuracy: {correct}/{len(outputs)}")

```

Running it prints:

```text
predicted=60 gold=60 EM=1
predicted=800 gold=800 EM=1
predicted=750 gold=750 EM=1
predicted=24 gold=28 EM=0
Exact match accuracy: 3/4
```

Notice that the comma in 1,500 is removed by the extractor so formatting does not cause a false error. The last answer is wrong because the model multiplied incorrectly. Exact match catches that.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team extracting fields from GST invoices with a fine-tuned model scores each field with exact match after normalising spaces and case. GSTIN and invoice number must match exactly. Seller address is scored with token F1 because small wording differences are acceptable there.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a SQuAD style implementation with standard normalisation and multiple gold answers. It also computes token F1 so you can see how the two metrics differ on the same answers.

```python
import re
import string
from collections import Counter

def normalize_answer(text):
    text = text.lower()
    text = "".join(ch for ch in text if ch not in set(string.punctuation))
    text = re.sub(r"\b(a|an|the)\b", " ", text)
    return " ".join(text.split())

def exact_match(prediction, gold_answers):
    pred = normalize_answer(prediction)
    return max(int(pred == normalize_answer(g)) for g in gold_answers)

def token_f1(prediction, gold_answers):
    best = 0.0
    pred_tokens = normalize_answer(prediction).split()
    for gold in gold_answers:
        gold_tokens = normalize_answer(gold).split()
        common = Counter(pred_tokens) & Counter(gold_tokens)
        overlap = sum(common.values())
        if overlap == 0:
            continue
        precision = overlap / len(pred_tokens)
        recall = overlap / len(gold_tokens)
        best = max(best, 2 * precision * recall / (precision + recall))
    return best

if __name__ == "__main__":
    examples = [
        ("Paris", ["paris"]),
        ("The Eiffel Tower.", ["Eiffel Tower"]),
        ("New Delhi", ["New Delhi", "Delhi"]),
        ("Delhi city", ["New Delhi", "Delhi"]),
        ("1947", ["15 August 1947"]),
    ]
    em_total = f1_total = 0
    for prediction, golds in examples:
        em = exact_match(prediction, golds)
        f1 = token_f1(prediction, golds)
        em_total += em
        f1_total += f1
        print(f"{prediction!r:<20} EM={em} F1={f1:.2f}")
    n = len(examples)
    print(f"Exact match: {em_total / n:.0%}  Token F1: {f1_total / n:.0%}")

```

Running the file prints:

```text
'Paris'              EM=1 F1=1.00
'The Eiffel Tower.'  EM=1 F1=1.00
'New Delhi'          EM=1 F1=1.00
'Delhi city'         EM=0 F1=0.67
'1947'               EM=0 F1=0.50
Exact match: 60%  Token F1: 83%
```

### 7.2 Code explanation

- normalize_answer lowercases and removes punctuation and the articles a and an and the and collapses spaces. This is why The Eiffel Tower. matches Eiffel Tower.
- exact_match compares the prediction with every gold answer and keeps the best result.
- token_f1 counts shared words and combines precision and recall. Delhi city gets 0.67 against Delhi because one of its two words matches.
- Across the five examples EM is 60 percent while token F1 is 83 percent. The gap tells you that most wrong answers were close but not exact.

### 7.3 Best coding practices

- Use one shared normalisation function for every model you compare.
- Keep a list of accepted gold answers instead of a single string.
- Report token F1 next to EM for short answers so near misses are visible.
- Log the raw output and the extracted answer so you can tell a parsing error from a model error.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official SQuAD evaluation script defines the standard normalisation and reports EM and F1.
- Hugging Face Evaluate provides an exact_match metric with options to ignore case and punctuation and numbers and custom regular expressions.
- EleutherAI lm-evaluation-harness uses exact match with task specific answer extraction for tasks such as GSM8K and TriviaQA.

### 8.2 Frameworks

Most question answering evaluation frameworks include exact match as a standard built-in metric. Check which normalisation each one applies because two tools can give different EM on the same outputs.

### 8.3 Tools

Benchmark papers commonly report EM for reading comprehension and open domain question answering datasets such as SQuAD and Natural Questions and TriviaQA.

### 8.4 When to use each

Use exact match for short answers with one correct form such as numbers and dates and names and option letters. Use token F1 when partial overlap matters. Use BERTScore or an LLM judge when the same answer can be worded in many ways.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Exact match is simple to compute and easy to interpret.
- It provides a clear unambiguous measure of correctness for well-defined tasks.

### 9.2 Drawbacks

- Exact match can unfairly penalize a correct answer phrased slightly differently.
- It is not suitable for open-ended generation tasks with many valid answers.

### 9.3 Trade-offs

Exact match trades flexibility for a clear strict unambiguous correctness standard suited to well-defined tasks.

### 9.4 Common mistakes

- Using exact match for open ended generation where many valid answers exist.
- Skipping normalisation so trivial formatting differences count as wrong answers.
- Comparing the whole chat response with the gold answer instead of first extracting the final answer.
- Keeping only one gold answer when several are acceptable.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies exact match specifically to tasks with a single well-defined correct answer using more lenient metrics elsewhere.

### 10.2 Optimization techniques

Apply consistent well-considered normalization rules to avoid penalizing genuinely correct answers over minor formatting differences.

### 10.3 Performance recommendations

Pair exact match with a more lenient metric when a task might have multiple valid correct answer phrasings.

---

## 11. Real Company Usage

### 11.1 Stanford

The SQuAD reading comprehension benchmark from Stanford made EM and token F1 the standard pair of metrics for extractive question answering.

### 11.2 OpenAI

OpenAI introduced the GSM8K maths dataset where answers are scored by comparing the final number with the reference answer.

### 11.3 Google

Google's Natural Questions dataset built from real search queries is usually reported with exact match on the short answer.

### 11.4 Hugging Face

Hugging Face Evaluate ships exact match as a ready metric so teams can use the same implementation across projects.

### 11.5 EleutherAI

EleutherAI's lm-evaluation-harness reports exact match for many generation tasks after applying each task's answer extraction rules.

### 11.6 Microsoft

Microsoft's open Phi model reports list GSM8K results which are computed with final answer exact match.

### 11.7 Production architecture

A typical production extraction or factual question answering system tracks EM per field or per question type. Fields with low EM are reviewed first because each mismatch is a concrete wrong value.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool computing exact match scores across a set of generated and true answer pairs.

### 12.2 Step-by-step implementation

1. Implement the normalization and exact match functions.
2. Test with several answer pairs including exact matches and near matches.
3. Compare results with and without normalization applied.
4. Consider when exact match would and would not be an appropriate metric.

### 12.3 Production-ready approach

A production-ready approach applies consistent normalization uses exact match only for well-defined tasks and pairs it with a more lenient metric when appropriate.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is inconsistent normalisation causing correct answers to score as wrong. Another is an extraction regex that grabs the first number in a response when the final answer is the last number.

### 13.2 Debugging techniques

When exact match scores seem unexpectedly low review normalization rules and sample mismatches for formatting-related false negatives.

### 13.3 Monitoring

Track exact match scores over time for factual question answering systems to monitor accuracy trends.

### 13.4 Logging

Log the exact normalization rules and true answer set used for every exact match evaluation.

### 13.5 Security

Ensure true answer datasets used for exact match evaluation are properly sourced and reviewed for accuracy.

### 13.6 Cost optimization

Exact match's extremely fast computation makes it a low-cost metric to run continuously across large evaluation sets.

---

## 14. Summary

### 14.1 Key takeaways

- Exact match scores an answer as correct only if it identically matches the true answer.
- It suits tasks with a single well-defined correct answer like factual question answering.
- It is simple fast and unambiguous but overly strict for open-ended generation.

### 14.2 Important points to remember

- Apply consistent normalization before comparison.
- Reserve exact match for tasks with genuinely well-defined correct answers.
- The next lesson covers benchmark evaluation testing a model against standardized test suites.

### 14.3 Quick revision

Exact match scores an answer as correct only if it identically matches the true answer making it well suited to tasks with a single well-defined correct response. The next lesson covers benchmark evaluation testing a model against standardized test suites.

