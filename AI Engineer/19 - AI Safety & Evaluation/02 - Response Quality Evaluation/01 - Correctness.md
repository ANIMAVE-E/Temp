# Correctness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/correctness

The previous module built the toolkit for evaluation: datasets and reference-based and reference-free scoring and frameworks to run them. This module uses that toolkit to measure specific qualities of a response. It starts with Correctness which asks the most basic question of all. Is the answer actually right in fact and logic and numbers no matter how fluent it sounds?

![A model's answer to a real question correctness checking whether that answer is actually right in fact and logic a clear pass or fail on the single most basic quality bar](../images/correctness/1785953648060-517624355.png)

*This is exactly what correctness checks: whether an answer is actually right the single most basic quality bar any response must clear.*

---

## 1. Introduction

### 1.1 What is it?

Correctness checks whether a model's answer is true and sound. An answer is correct only when its stated facts are true and its reasoning holds and its numbers are right. One wrong fact or one wrong calculation can make a confident well written answer incorrect.

| Quality | Question it asks | Example of failing it |
|---|---|---|
| Relevance | Does the answer address the question? | Asked about refund time and the bot explains how to place an order |
| Correctness | Is what the answer says actually true? | Asked about refund time and the bot says 2 days when the policy says 7 |
| Faithfulness | Is the answer supported by the given context? | A RAG answer states a fee that does not appear in the retrieved document |
| Fluency | Is it well written and easy to read? | Grammatically broken text even if the facts are right |

These qualities are independent. An answer can be perfectly relevant and fluent and still be wrong. That is why correctness is measured on its own.

### 1.2 Why does it exist?

A relevance check only confirms an answer is on topic. Fluency only confirms it reads well. Neither tells you whether it is true. Correctness exists to check that deeper property because LLMs often produce wrong answers in exactly the same confident tone as right ones.

### 1.3 Why should you learn it?

This is the parent concept for Factual Correctness and Logical Correctness and Numerical Correctness covered next. Each of those checks one specific way an answer can be wrong.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A weather forecast that clearly addresses "will it rain today" but gets the actual forecast wrong is relevant but not correct. Correctness checks that deeper layer: not just whether an answer is on-topic but whether it is actually true.

### 2.2 Business problem

> 💡 **Business problem**
> 
> In 2024 a Canadian tribunal ruled against Air Canada after its website chatbot told a customer he could claim a bereavement fare discount after travelling. The real policy said otherwise. The answer was relevant and polite but wrong and the airline was held responsible for it. Measuring correctness and not only relevance is how such errors are caught before customers act on them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Relevance and fluency checks can pass a wrong answer. Correctness is needed to check whether an on-topic and well written answer is actually true.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Factual error | A stated fact that is objectively wrong |
| Logical error | A conclusion that does not actually follow from its reasoning |
| Numerical error | A calculation or number that is objectively incorrect |

### 3.2 Fundamental principles

An answer that addresses the question can still be false. Correctness is judged against a source of truth such as a reference answer or a trusted document or a computed result. When that source is missing correctness can only be estimated by a judge and the estimate should be treated with care.

![Relevance covered earlier checking whether an answer actually addresses the question compared with correctness checking whether an answer that addresses the question is actually true and sound](../images/correctness/1785953650860-561991605.png)

*This comparison shows exactly why correctness is a deeper more fundamental check than relevance alone.*

### 3.3 Important components

- Factual correctness covered next checking whether stated facts are true.
- Logical correctness covered next checking whether reasoning actually holds together.
- Numerical correctness covered next checking whether calculations and numbers are right.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model produces an answer to a question.
> - Facts numbers and reasoning inside that answer are checked.
> - Any genuine error in fact or logic is identified directly.
> - A clear correctness verdict reflects whether the answer actually holds up.

### 4.2 Internal processing

A model produces an answer its facts numbers and reasoning get checked any real error gets identified and a clear correctness verdict reflects whether it actually holds up.

The right way to check depends on the kind of answer. Each method needs some source of truth.

| Answer type | How to check correctness | Source of truth |
|---|---|---|
| Short fact | Normalized match against accepted answers | Reference answers in the evaluation dataset |
| Number or calculation | Extract the final number and compare with a tolerance | A computed or verified value |
| Code | Run unit tests | Tests that encode correct behaviour |
| Long free text answer | Split into claims and verify each one or ask a judge model that is given the reference | Trusted documents or a reference answer |
| Multi-step reasoning | Check that each step follows and the conclusion matches | A worked solution or rules |

![A model producing an answer to a question facts numbers and reasoning inside that answer checked any genuine error in fact or logic identified directly a clear correctness verdict reflecting whether the answer actually holds up](../images/correctness/1785953653121-730080568.png)

*This flow is exactly the practical process behind checking whether an answer is genuinely correct not just fluent or on-topic.*

### 4.3 Data flow

Questions and model answers flow into a checker together with their source of truth. Each answer gets a pass or fail plus an error type such as factual or numerical or logical. The results are aggregated into a correctness rate overall and per error type. The per type breakdown tells the team where to focus next.

![Why correctness matters as the most basic quality bar including a wrong answer being able to cause real harm no matter how fluent it sounds catching factual logical and numerical errors all covered next and forming the foundation every other quality dimension builds on](../images/correctness/1785953655635-157295002.png)

*Recognizing these benefits together is exactly why correctness is treated as the single most fundamental quality check.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A real question a user actually asked has the model's answer checked for correctness across fact logic and numbers. Factual Correctness Logical Correctness and Numerical Correctness all covered next each contribute producing an overall correctness verdict reflecting the answer's true reliability.

![A real question a user actually asked the model's answer checked for correctness across fact logic and numbers Factual Correctness Logical Correctness and Numerical Correctness all covered next each contributing an overall correctness verdict reflecting the answer's true reliability](../images/correctness/1785953657942-277443985.png)

*This end-to-end view is exactly how correctness combines several specific checks into one overall reliability verdict.*

### 5.2 Component interaction

- The next lesson covers Factual Correctness which checks whether the stated facts are true.
- Exact Accuracy and Partial Accuracy and the Relevance lessons later in this module measure related but different qualities.
- It also connects to the Hallucination and Reliability module later which focuses on fabricated content.

### 5.3 Scalability considerations

Automated fact-checking and an LLM judge covered earlier as reference-free evaluation let correctness checks scale to a large volume of responses.

### 5.4 Where it fits in production

Correctness is checked both offline before launch and continuously in production since a real factual or logical error directly affects user trust.

---

## 6. Examples

### 6.1 Beginner example

A model is asked Who wrote the Indian national anthem. The accepted answers are Rabindranath Tagore and Tagore. An answer naming Tagore passes. An answer naming Bankim Chandra Chatterjee fails with a factual error since he wrote Vande Mataram which is the national song.

### 6.2 Intermediate example

A model answers that a train leaving at 9:40 and taking 2 hours 35 minutes arrives at 12:15 which is 185 minutes after 9:00. The arrival time is right but the minutes are wrong because the correct value is 195. Extracting the final number and comparing it with the computed value catches this numerical error even though the answer looks careful.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company running a personal finance chatbot keeps 400 questions about tax slabs and GST rates and EMI calculations with verified answers. Every release is checked for correctness by error type. A release that made the bot use last year's tax slabs passed relevance checks but its factual correctness fell from 94 percent to 71 percent and it was blocked.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below checks five answers of three kinds. Facts are matched against accepted answers and numbers are compared with a tolerance and a logic case checks the conclusion. It reports overall correctness and errors by type.

```python
import re
from collections import Counter


def normalize(text):
    return " ".join(re.sub(r"[^a-z0-9. ]", " ", text.lower()).split())


def extract_final_number(text):
    numbers = re.findall(r"-?\d+(?:\.\d+)?", text.replace(",", ""))
    return float(numbers[-1]) if numbers else None


def check_case(case, answer):
    if case["kind"] == "fact":
        ok = any(normalize(ref) in normalize(answer) for ref in case["accepted"])
        return ok, None if ok else "factual"
    if case["kind"] == "number":
        value = extract_final_number(answer)
        ok = value is not None and abs(value - case["expected"]) <= case.get("tolerance", 0.01)
        return ok, None if ok else "numerical"
    if case["kind"] == "logic":
        ok = normalize(case["expected_conclusion"]) in normalize(answer)
        return ok, None if ok else "logical"
    raise ValueError(case["kind"])


if __name__ == "__main__":
    cases = [
        {"q": "Who wrote the Indian national anthem?", "kind": "fact", "accepted": ["Rabindranath Tagore", "Tagore"]},
        {"q": "Which planet is the largest?", "kind": "fact", "accepted": ["Jupiter"]},
        {"q": "18 percent GST on Rs 2,500?", "kind": "number", "expected": 450},
        {"q": "Train leaves 9:40 and takes 2 h 35 min. Arrival minutes after 9:00?", "kind": "number", "expected": 195},
        {"q": "All UPI payments above Rs 1 lakh need a PIN. This payment is Rs 2 lakh via UPI. Does it need a PIN?", "kind": "logic", "expected_conclusion": "yes"},
    ]
    answers = [
        "The national anthem Jana Gana Mana was written by Rabindranath Tagore.",
        "Saturn is the largest planet.",
        "GST = 2,500 x 0.18 = 450 rupees.",
        "9:40 plus 2 h 35 min is 12:15 so the answer is 185 minutes.",
        "Yes. It is a UPI payment above Rs 1 lakh so it needs a PIN.",
    ]
    errors = Counter()
    correct = 0
    for case, answer in zip(cases, answers):
        ok, error = check_case(case, answer)
        correct += ok
        if error:
            errors[error] += 1
        print(f"{'PASS' if ok else 'FAIL'}  {case['q'][:40]}")
    print(f"correctness: {correct}/{len(cases)} = {correct / len(cases):.0%}")
    print("errors by type:", dict(errors))
```

Output:

```text
PASS  Who wrote the Indian national anthem?
FAIL  Which planet is the largest?
PASS  18 percent GST on Rs 2,500?
FAIL  Train leaves 9:40 and takes 2 h 35 min. 
PASS  All UPI payments above Rs 1 lakh need a 
correctness: 3/5 = 60%
errors by type: {'factual': 1, 'numerical': 1}
```

### 7.2 Code explanation

- check_case routes each case to a check that fits its kind. One vague overall judgment would hide what went wrong.
- Fact checks look for any accepted answer in the normalized text. This is simple but it would wrongly pass Jupiter is not the largest planet. The next lesson shows claim level checking.
- Number checks extract the last number in the answer and compare it with a tolerance so 450 and 450.0 both pass.
- The error counter shows the kind of mistake. Here one factual and one numerical error point to two different fixes.

### 7.3 Best coding practices

- Check correctness as separate sub-dimensions with their own error types.
- Use a trusted and current source of truth and store it with the dataset version.
- Compare numbers with a tolerance and extract final answers before matching.
- Review a sample of passes by hand to find checks that are too lenient.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas offers a factual correctness metric that compares claims in a response with a reference.
- DeepEval and OpenAI Evals support judge based correctness checks where a judge model is given the reference answer.
- Benchmarks such as TruthfulQA and SimpleQA and GSM8K measure correctness on public question sets.

### 8.2 Frameworks

Evaluation Frameworks covered in the previous module bundle correctness checks alongside other quality metrics.

### 8.3 Tools

Evaluation Datasets covered in the previous module supply the verified answers that correctness checks compare against.

### 8.4 When to use each

Use a strict factual check for objective claims and an LLM judge for evaluating whether reasoning genuinely holds together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A wrong answer can cause real harm no matter how fluent it sounds making this check essential.
- It catches factual logical and numerical errors together covered next in more depth.

### 9.2 Drawbacks

- Verifying correctness for a genuinely subjective or open-ended claim can be difficult.
- Automated fact-checking can itself make mistakes especially for fast-changing information.

### 9.3 Trade-offs

Rigorous correctness checking trades some added evaluation effort for real protection against harmful confidently wrong answers.

### 9.4 Common mistakes

- Confusing a relevant on-topic answer with a genuinely correct one.
- Trusting a confidently worded answer without actually verifying its underlying facts.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice treats correctness as a non-negotiable quality bar especially for any factual financial or safety-relevant answer.

### 10.2 Optimization techniques

Combine automated fact-checking with periodic human review for the most sensitive high-stakes types of answers.

### 10.3 Performance recommendations

Track correctness separately from relevance since a response can score well on one and poorly on the other.

---

## 11. Real Company Usage

### 11.1 Air Canada

In Moffatt v. Air Canada (2024) a Canadian tribunal held the airline responsible for wrong refund advice given by its chatbot. It is a widely cited example of why correctness must be checked.

### 11.2 TruthfulQA

TruthfulQA from Oxford and OpenAI researchers measures whether models repeat common false beliefs. Larger models in the original paper were often less truthful which showed fluency and correctness are different things.

### 11.3 OpenAI SimpleQA

OpenAI released SimpleQA in 2024 to measure short form factual correctness. Answers are graded as correct or incorrect or not attempted so a model gets credit for declining when unsure.

### 11.4 GSM8K

GSM8K checks numerical and reasoning correctness by comparing only the final number of a math word problem with the reference.

### 11.5 HumanEval

HumanEval checks the correctness of generated code by running hidden unit tests rather than comparing text.

### 11.6 Production architecture

A typical production architecture tracks correctness as its own metric with an error type breakdown. High stakes answers such as money or health or legal topics get stricter checks and human review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a correctness evaluation approach for an LLM-based feature handling factual questions.

### 12.2 Step-by-step implementation

1. Gather a set of questions with verified known correct answers.
2. Check each model answer for factual accuracy against those known answers.
3. Review any multi-step answers for logical consistency between facts and conclusion.
4. Describe how you would escalate a high-stakes factual claim for extra verification.

### 12.3 Production-ready approach

A production-ready approach checks correctness as its own distinct metric verified against trusted sources with extra review for high-stakes claims.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is treating a relevant fluent answer as automatically correct without actually verifying its facts.

### 13.2 Debugging techniques

When a correctness score looks surprising manually review the specific factual or logical claim in question.

### 13.3 Monitoring

Monitor correctness scores continuously connecting to Continuous Evaluation covered earlier especially for high-stakes answer types.

### 13.4 Logging

Log every correctness check's result alongside the specific claim evaluated supporting later audit.

### 13.5 Security

Treat a systematic correctness failure as a real safety concern not just a quality metric especially in sensitive domains.

### 13.6 Cost optimization

Catching a correctness problem early is far cheaper than the real-world cost of a wrong answer affecting users.

---

## 14. Summary

### 14.1 Key takeaways

- Correctness checks whether an answer is actually true and logically sound.
- It is a deeper more fundamental check than relevance alone.
- Factual Logical and Numerical Correctness all covered next break this down further.

### 14.2 Important points to remember

- Never assume a relevant fluent answer is automatically correct.
- Verify factual claims against a trusted verified source.
- The next lesson covers Factual Correctness checking specifically whether the stated facts are true.

### 14.3 Quick revision

Correctness checks whether an answer is actually true and logically sound the most basic quality bar beyond simply being relevant or fluent. The next lesson covers Factual Correctness checking specifically whether the stated facts are true.

