# Numerical Correctness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/numerical-correctness

Logical Correctness covered in the previous lesson checked whether reasoning steps genuinely connect. This lesson covers Numerical Correctness the more specific check of whether the actual numbers and calculations inside a model's answer are objectively right.

![A calculation or number stated inside a model's answer numerical correctness checking whether that number is actually computed right a clear right or wrong verdict on the underlying math](../images/numerical-correctness/1785953952416-966076581.png)

*This is exactly what numerical correctness checks: whether a stated number or calculation is objectively verifiably right.*

---

## 1. Introduction

### 1.1 What is it?

Numerical Correctness checks whether the numbers inside a model's answer are actually right. You pull out the number the model stated. You compute the true value yourself with code or take it from a trusted source. Then you compare the two within an agreed tolerance and record a pass or a fail.

### 1.2 Why does it exist?

Logical Correctness covered in the previous lesson checks whether reasoning steps genuinely connect. Numerical Correctness exists because a model can reason correctly in structure while still making a real arithmetic mistake. A model may correctly say that GST is 18 percent of the price and then write that 18 percent of Rs 2,500 is Rs 500. The method is right but the number is wrong because the correct answer is Rs 450.

### 1.3 Why should you learn it?

This is the third specific check under Correctness after Factual Correctness and Logical Correctness. It also prepares you for Accuracy which comes next in this module. Any AI feature that quotes prices or taxes or EMIs or statistics depends on this check because users copy those numbers straight into real decisions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An accountant double-checks every calculation on a financial statement since a single wrong number can undermine the whole document's trustworthiness. Numerical correctness gives a model's answer that same rigorous double-check on its underlying math.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A model's financial estimate walked through sound reasoning but made a real arithmetic error in the final calculation producing a wrong number despite otherwise correct logic. Checking numerical correctness specifically caught that error before it reached a real user.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Logical Correctness covered in the previous lesson checks the structure of reasoning. Numerical Correctness is needed because large language models do not run a calculator inside. They predict the next token. Numbers are split into tokens in uneven chunks so a model often treats 1,299 as pieces of text rather than as one quantity. This is why long multiplication and many digit numbers and multi step sums are exactly where models slip.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Independent verification | Recomputing a result separately with code or a trusted source to confirm it matches |
| Arithmetic error | A mistake in basic calculation like addition or multiplication |
| Final answer extraction | Pulling the one number that is the model's final answer out of free text |
| Normalisation | Converting text like Rs 1,25,000 or 18% or 2.5 lakh into a plain number before comparing |
| Absolute tolerance | A fixed allowed gap such as 0.01 rupees |
| Relative tolerance | An allowed gap as a fraction of the true value such as 0.1 percent |

### 3.2 Fundamental principles

Logical Correctness covered in the previous lesson checks whether reasoning steps genuinely connect. Numerical Correctness checks whether the actual numbers and calculations involved are right.

![Logical Correctness covered in the previous lesson checking whether reasoning steps genuinely connect compared with Numerical Correctness checking whether the actual numbers and calculations involved are right](../images/numerical-correctness/1785953955826-419717876.png)

*This comparison shows exactly how numerical correctness targets the specific arithmetic inside an answer separate from its reasoning structure.*

### 3.3 Important components

- Number extraction finds the number the model actually committed to in its answer.
- Normalisation turns commas and currency symbols and percent signs and lakh or crore into plain numbers.
- Independent verification recomputes the true value with code or takes it from a gold dataset.
- Tolerance decides how close is close enough for a rounded or estimated number.
- The comparison itself gives a clear match or mismatch that you can count across many answers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model performs a calculation as part of its answer.
> - The calculation is recomputed or verified independently.
> - The model's stated number is compared against that verified result.
> - A clear numerical correctness verdict reflects whether the math actually holds.

### 4.2 Internal processing

Inside the checker there are three small jobs. First a regular expression or a structured output field gives you the stated number. Second the same inputs go through a trusted function such as a Python formula or a database query to produce the true value. Third math.isclose compares the two using a relative tolerance for large values and an absolute tolerance for values near zero. Never compare floats with == because 0.1 + 0.2 is not exactly 0.3 in floating point.

![A model performing a calculation as part of its answer the calculation recomputed or verified independently the model's stated number compared against that verified result a clear numerical correctness verdict reflecting whether the math actually holds](../images/numerical-correctness/1785953957969-719726460.png)

*This flow is exactly the practical process behind independently verifying a stated calculation for numerical correctness.*

### 4.3 Data flow

Data flows in one direction. The model answer goes into the extractor. The extracted number and the trusted value go into the comparator. The comparator writes one record per answer with the stated value and the true value and the verdict. Those records roll up into a numerical correctness rate for the feature. This check is objective and cheap which makes it one of the few quality dimensions you can run on every answer.

![Why numerical correctness matters for any task involving math including a single wrong number being able to undermine an otherwise well-reasoned answer large language models being known to make real arithmetic mistakes and being able to be checked automatically and objectively unlike many other quality dimensions](../images/numerical-correctness/1785953965188-566738636.png)

*Recognizing these benefits together is exactly why numerical correctness is checked as its own distinct objective dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A task involving a real calculation like a financial estimate or statistical result has the model's stated number independently recomputed or verified directly. A match or mismatch against the verified result determines the verdict producing a numerical correctness score reflecting the real reliability of the model's math.

![A task involving a real calculation like a financial estimate or statistical result the model's stated number independently recomputed or verified directly a match or mismatch against the verified result determining the verdict a numerical correctness score reflecting the real reliability of the model's math](../images/numerical-correctness/1785953967238-108407998.png)

*This end-to-end view is exactly how numerical correctness independently verifies a model's math for real reliability.*

### 5.2 Component interaction

- This is the third specific piece of Correctness alongside Factual and Logical Correctness.
- It leads into Accuracy which comes next in this module as the broader measure of matching an expected answer.
- It also relates to Tool Usage Evaluation later in Agent Evaluation when a calculation happens through a calling tool.

### 5.3 Scalability considerations

Because a calculation can be recomputed in code numerical correctness checking scales to millions of answers for very little cost. The hard part at scale is extraction. Ask the model to return its final number in a structured field such as JSON so you do not have to guess which number in a long paragraph is the answer. When there is no formula to recompute use a dataset of questions with gold numeric answers instead.

### 5.4 Where it fits in production

Numerical correctness matters most for financial statistical scientific or any other task where a model performs real checkable arithmetic.

---

## 6. Examples

### 6.1 Beginner example

Check whether a model's percentage calculation is right. A shop gave a discount of Rs 450 on Rs 2,500 and the model says the discount is 18 percent.

```python
import math

def check_percentage(stated, part, whole, abs_tol=0.05):
    correct = part / whole * 100
    return {"stated": stated, "correct": round(correct, 2), "matches": math.isclose(stated, correct, abs_tol=abs_tol)}

print(check_percentage(stated=18.0, part=450, whole=2500))
print(check_percentage(stated=20.0, part=450, whole=2500))

# Output:
# {'stated': 18.0, 'correct': 18.0, 'matches': True}
# {'stated': 20.0, 'correct': 18.0, 'matches': False}
```

### 6.2 Intermediate example

Recompute a multi step loan EMI independently and compare it with the model's stated result. The standard EMI formula is P x r x (1 + r)^n divided by ((1 + r)^n minus 1) where r is the monthly rate and n is the number of months. A relative tolerance of 0.1 percent lets a correctly rounded rupee figure pass.

```python
import math

def emi(principal, annual_rate_pct, months):
    r = annual_rate_pct / 12 / 100
    return principal * r * (1 + r) ** months / ((1 + r) ** months - 1)

correct = emi(500000, 10.5, 60)
print(round(correct, 2))
print(math.isclose(10747, correct, rel_tol=0.001))
print(math.isclose(11500, correct, rel_tol=0.001))

# Output:
# 10746.95
# True
# False
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lending app adds an assistant that explains EMIs to customers. Every EMI or interest figure the model writes is recomputed with the bank's own formula before the reply is shown. If the numbers differ by more than one rupee the reply is blocked and the assistant falls back to the value from the formula. The mismatch is logged so the team can see how often the model's own arithmetic fails.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small checker that extracts the final number from an answer and compares it with the true value. The expected output is shown as comments at the end.

```python
import math
import re

NUMBER = re.compile(r"-?\d[\d,]*(?:\.\d+)?")

def extract_numbers(text):
    return [float(m.replace(",", "")) for m in NUMBER.findall(text)]

def verify_calculation(answer_text, correct_value, rel_tol=0.001, abs_tol=0.01):
    numbers = extract_numbers(answer_text)
    if not numbers:
        return {"stated": None, "correct": correct_value, "matches": False, "reason": "no number found"}
    stated = numbers[-1]
    ok = math.isclose(stated, correct_value, rel_tol=rel_tol, abs_tol=abs_tol)
    return {"stated": stated, "correct": correct_value, "matches": ok, "reason": "within tolerance" if ok else "outside tolerance"}

if __name__ == "__main__":
    cases = [
        ("GST at 18% on Rs 2,500 is Rs 450.", 2500 * 0.18),
        ("Total for 3 items at Rs 1,299 each is Rs 3,987.", 3 * 1299),
        ("The average of 12, 15 and 20 is 15.67.", (12 + 15 + 20) / 3),
        ("Your order will arrive soon.", 42.0),
    ]
    for text, truth in cases:
        print(verify_calculation(text, truth))
    print(0.1 + 0.2 == 0.3, math.isclose(0.1 + 0.2, 0.3))

# Output:
# {'stated': 450.0, 'correct': 450.0, 'matches': True, 'reason': 'within tolerance'}
# {'stated': 3987.0, 'correct': 3897, 'matches': False, 'reason': 'outside tolerance'}
# {'stated': 15.67, 'correct': 15.666666666666666, 'matches': True, 'reason': 'within tolerance'}
# {'stated': None, 'correct': 42.0, 'matches': False, 'reason': 'no number found'}
# False True
```

### 7.2 Code explanation

- extract_numbers uses a regular expression to find every number and strips Indian style digit commas before converting.
- verify_calculation treats the last number as the final answer because models usually state the result at the end.
- math.isclose passes when the gap is within either the relative tolerance or the absolute tolerance.
- The second case catches a real slip. 3 x 1,299 is 3,897 but the answer says 3,987 with two digits swapped.
- The last line shows why == is unsafe for floats and why a tolerance is needed even for exact maths.

### 7.3 Best coding practices

- Recompute a calculation programmatically wherever possible rather than relying on a subjective judgment.
- Define a sensible tolerance for rounded numbers instead of an unnecessarily strict exact match.
- Use Python's decimal module for money so rounding follows rupee and paise rules exactly.
- Ask the model for its final number in a structured field so extraction does not pick the wrong number.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's math and decimal and fractions modules and NumPy give you the trusted recomputation.
- Tool calling lets a model hand arithmetic to a calculator or code tool. You will evaluate that properly in Agent Evaluation later in this course.

### 8.2 Frameworks

Evaluation Frameworks covered in Module 1 let you plug in a numeric checker as a custom metric. EleutherAI's lm-evaluation-harness for example scores the GSM8K maths benchmark by extracting the final number from the model's answer with a regex filter and comparing it with the gold answer.

### 8.3 Tools

Evaluation Datasets covered in Module 1 can hold calculation heavy questions with gold numeric answers. Public sets such as GSM8K for school level word problems and FinQA for numbers inside financial reports are good references for how such data is built.

### 8.4 When to use each

Use numerical correctness for any task involving real arithmetic and Logical Correctness covered in the previous lesson for the reasoning structure around it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A single wrong number can undermine an otherwise well-reasoned answer making this check essential.
- It can be checked automatically and objectively unlike many other quality dimensions.

### 9.2 Drawbacks

- Extracting a specific number from free-form text can itself be technically tricky.
- A poorly chosen tolerance can either miss a real error or unfairly reject a reasonable estimate.

### 9.3 Trade-offs

Numerical correctness checking trades some extraction and tolerance-tuning effort for a genuinely objective automatable verdict.

### 9.4 Common mistakes

- Using an exact match with no tolerance and unfairly rejecting a reasonably rounded number.
- Comparing floats with == so a correct answer fails because of floating point error.
- Taking the first number in the answer instead of the final one.
- Trusting a model's stated calculation without ever independently verifying it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice independently recomputes any real calculation a model produces especially for financial or scientific tasks.

### 10.2 Optimization techniques

Let the model call a calculator or code tool for real arithmetic instead of trusting its own token by token maths. Program aided approaches such as PAL ask the model to write Python and run it so the number comes from the interpreter. You will evaluate this kind of tool use in Agent Evaluation later in the course.

### 10.3 Performance recommendations

Define a sensible tolerance based on the real precision your task actually needs.

---

## 11. Real Company Usage

### 11.1 GSM8K

GSM8K from OpenAI is a public set of about 8,500 grade school maths word problems. Each solution ends with a line starting with #### and the final number. Models are scored on whether their final number matches that gold number. It is the most common public test of numerical correctness.

### 11.2 MATH benchmark

The MATH dataset from Hendrycks and others has competition maths problems with the final answer in a boxed expression. Evaluators extract the boxed answer and normalise it before comparing. This shows that extraction and normalisation matter as much as the maths.

### 11.3 PAL and Program of Thoughts

Research methods such as PAL and Program of Thoughts make the model write code for the calculation and let a Python interpreter compute the number. Their papers report higher accuracy than plain chain of thought on maths word problems because the interpreter does not make arithmetic slips.

### 11.4 Code execution tools

Major model providers offer a code execution tool so a model can run Python during a conversation. Production assistants use it so that numbers in answers come from executed code rather than from the model's own guesses.

### 11.5 FinQA

FinQA is a public dataset of questions over real company financial reports. Answers need several arithmetic steps over table values. It is a good model for building your own finance specific numerical tests.

### 11.6 lm-evaluation-harness

EleutherAI's open source lm-evaluation-harness runs GSM8K style tasks with filters that pull out the final number and then score an exact match. You can read its task configs to see a real extraction pipeline.

### 11.7 Production architecture

A typical production architecture independently recomputes any real calculation delegating arithmetic to a reliable tool rather than trusting the model's own math.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan and build a numerical correctness checker for an assistant that answers GST and EMI questions for small shop owners.

### 12.2 Step-by-step implementation

1. Extract the specific number your model states in an answer.
2. Independently recompute the expected correct result programmatically.
3. Compare the two within a sensible tolerance.
4. Describe how you would delegate this calculation to a reliable tool instead of the model itself.

### 12.3 Production-ready approach

A production-ready approach independently verifies every real calculation uses a sensible tolerance and delegates arithmetic to a reliable tool where possible.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is trusting a model's own arithmetic without ever independently verifying it letting a real calculation error through.

### 13.2 Debugging techniques

When a numerical result looks wrong independently recompute it directly rather than trusting the model's stated number.

### 13.3 Monitoring

Monitor numerical correctness scores continuously for any feature involving real calculation.

### 13.4 Logging

Log both the model's stated number and the independently verified result supporting later audit of any mismatch.

### 13.5 Security

Treat a systematic numerical error in a financial or safety-relevant context as a serious risk not just a quality issue.

### 13.6 Cost optimization

Automated numerical verification is generally cheap to run and catching an error early avoids a far more costly downstream mistake.

---

## 14. Summary

### 14.1 Key takeaways

- Numerical Correctness checks whether a stated calculation is objectively right.
- Independent verification and a sensible tolerance together make this check reliable.
- This completes the three specific pieces of Correctness: factual logical and numerical.

### 14.2 Important points to remember

- Independently recompute any real calculation rather than trusting the model's own math.
- Use a sensible tolerance for rounded or estimated numbers and never compare floats with ==.
- Accuracy comes next in this module and widens this idea from numbers to any expected answer.

### 14.3 Quick revision

Numerical Correctness independently verifies whether a stated calculation is objectively right catching a real arithmetic mistake even within otherwise sound reasoning. This completes the three specific pieces of Correctness covered across this and the previous two lessons.

