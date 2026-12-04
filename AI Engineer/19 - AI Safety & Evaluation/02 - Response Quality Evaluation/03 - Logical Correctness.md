# Logical Correctness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/logical-correctness

Factual Correctness covered in the previous lesson checked individual facts on their own. This lesson covers Logical Correctness checking whether the reasoning connecting those facts together actually holds up since true facts can still be combined into a broken conclusion.

![A model's multi-step reasoning logical correctness checking whether each step actually follows from the last a conclusion that genuinely follows or a broken chain of reasoning](../images/logical-correctness/1785953850955-745421552.png)

*This is exactly what logical correctness checks: whether each step in a chain of reasoning actually follows from the one before it.*

---

## 1. Introduction

### 1.1 What is it?

Logical Correctness checks whether each reasoning step in a model's answer follows from the premises and the earlier steps. It looks at the connections between statements and not at whether each statement is true on its own. A conclusion can be logically invalid even when every fact in the answer is true.

Two words from logic make this precise. An argument is valid when its conclusion must be true if its premises are true. It is sound when it is valid and its premises are actually true. Factual Correctness checks the premises. Logical Correctness checks validity.

| Premises true? | Reasoning valid? | Result | Example |
|---|---|---|---|
| Yes | Yes | Sound and correct | All mammals are warm-blooded. Whales are mammals. So whales are warm-blooded. |
| Yes | No | Logical error | All mammals are warm-blooded. Sparrows are warm-blooded. So sparrows are mammals. |
| No | Yes | Factual error | All birds can fly. Penguins are birds. So penguins can fly. |

### 1.2 Why does it exist?

Factual Correctness covered in the previous lesson checks whether individual stated facts are true on their own. Logical Correctness exists because even entirely true facts can be combined into a conclusion that does not actually follow.

### 1.3 Why should you learn it?

LLMs often write fluent step by step explanations whose steps do not actually connect. This lesson is the second of the three parts of Correctness. It builds on Multi-Step Reasoning from Agent Prompting covered earlier and prepares you for Reasoning Evaluation covered later in Agent Evaluation.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A courtroom argument can cite entirely true facts but still reach a conclusion those facts do not actually support. Logical correctness checks a model's reasoning the same way looking at whether the argument genuinely holds together not just whether each individual fact is true.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A model's multi-step answer stated every individual fact correctly but the final conclusion did not actually follow from those facts misleading a user despite passing a purely factual check. Measuring logical correctness specifically caught that broken reasoning chain.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Factual Correctness covered in the previous lesson only checks individual facts. Logical Correctness is needed to check the connections between those facts since a broken connection can still produce a wrong misleading conclusion.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Premise | A statement taken as given at the start of an argument |
| Reasoning chain | A sequence of steps leading from premises to a conclusion |
| Validity | The conclusion must be true whenever the premises are true |
| Non sequitur | A step or conclusion that does not follow from what came before |
| Affirming the consequent | The fallacy of concluding A from If A then B and B |
| Step-level (process) check | Judging every step of the chain instead of only the final answer |

### 3.2 Fundamental principles

Factual Correctness covered in the previous lesson checks whether individual stated facts are true on their own. Logical Correctness checks whether the reasoning connecting true facts actually holds together.

![Factual Correctness covered in the previous lesson checking whether individual stated facts are true on their own compared with Logical Correctness checking whether the reasoning connecting true facts actually holds together](../images/logical-correctness/1785953853152-105078709.png)

*This comparison shows exactly why logical correctness matters even when every individual fact involved is entirely true.*

### 3.3 Important components

- The reasoning chain the sequence of steps from facts to a final conclusion.
- Each individual link checked for whether it genuinely follows from the step before it.
- The final conclusion only valid if every link in the chain actually holds.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model produces a multi-step answer.
> - Each reasoning step is checked against the step before it.
> - Any step that does not genuinely follow is identified directly.
> - A clear logical correctness verdict reflects whether the chain actually holds.

### 4.2 Internal processing

A model produces a multi-step answer each step gets checked against the one before it any broken step gets identified and a clear verdict reflects whether the chain actually holds.

These are the logical errors LLM answers show most often.

| Error | What it looks like |
|---|---|
| Affirming the consequent | All toppers practise daily. Ravi practises daily. So Ravi is a topper. |
| Hasty generalisation | Two users complained about the app. So the app is broken for everyone. |
| Correlation taken as cause | Sales rose after the logo change. So the logo change caused the rise. |
| Contradiction between steps | Step 2 says the offer ends on Friday and step 4 assumes it is still valid on Sunday. |
| Right steps and wrong conclusion | Every step computes 195 minutes but the final line says 185. |

![A model producing a multi-step answer each reasoning step checked against the step before it any step that does not genuinely follow identified directly a clear logical correctness verdict reflecting whether the chain actually holds](../images/logical-correctness/1785953854884-505712407.png)

*This flow is exactly the practical process behind checking whether a chain of reasoning genuinely holds together.*

### 4.3 Data flow

Logical Correctness matters even when every fact is true because true facts can be combined into a broken conclusion. Checking only the final answer also misses chains that reach the right answer by luck. That is why research on step-level checking such as OpenAI's Let's Verify Step by Step found that judging every step gave a more reliable signal than judging only the final answer.

![Why logical correctness matters even when every fact is true including true facts still being able to be combined into a false broken conclusion directly supporting Multi-Step Reasoning covered earlier in Agent Evaluation and catching a subtle error a simple fact check alone would miss](../images/logical-correctness/1785953856671-234125093.png)

*Recognizing these benefits together is exactly why logical correctness is checked as its own distinct dimension separate from factual correctness.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complex question requiring several reasoning steps has each individual step checked for whether it genuinely follows from the previous one. A broken link anywhere in the chain invalidates the final conclusion producing a logical correctness verdict reflecting whether the full reasoning chain holds.

![A complex question requiring several reasoning steps each individual step checked for whether it genuinely follows from the previous one a broken link anywhere in the chain invalidating the final conclusion a logical correctness verdict reflecting whether the full reasoning chain holds](../images/logical-correctness/1785953858430-37636721.png)

*This end-to-end view is exactly how logical correctness traces a full reasoning chain checking every individual link.*

### 5.2 Component interaction

- The next lesson covers Numerical Correctness which checks whether calculations and numbers are right.
- This is one part of Correctness covered earlier alongside Factual Correctness covered in the previous lesson.
- Reasoning Evaluation and Planning Accuracy covered later in Agent Evaluation apply the same step-level idea to agent plans.

### 5.3 Scalability considerations

An LLM judge covered earlier as reference-free evaluation can assess logical validity at scale though a genuinely subtle reasoning error may still need human review.

### 5.4 Where it fits in production

Logical correctness matters most for any system producing multi-step reasoning like an agent planning a task or a chatbot explaining a decision.

---

## 6. Examples

### 6.1 Beginner example

Checking the argument All toppers practise daily. Ravi practises daily. So Ravi is a topper. Both premises can be true but the conclusion does not follow because many people who are not toppers also practise daily. The check flags affirming the consequent.

### 6.2 Intermediate example

A model explains whether a customer can still use a coupon. Step 1 says the coupon expires on 31 March. Step 2 says today is 2 April. Step 3 concludes the coupon is still valid. A step-level judge reports that step 3 contradicts steps 1 and 2 even though each stated date is correct.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An AI agent that books travel plans a multi-step task. It correctly finds that the user's visa is valid until 10 June and that the return flight is on 14 June. It then decides no visa extension is needed. A step-level logical check catches that this conclusion contradicts the two facts before the agent confirms the booking.

---

## 7. Code Implementation

### 7.1 Complete implementation

For simple categorical rules logic can be checked exactly by a program. The code below represents premises like All A are B and x is an A. It checks each step of a chain and reports the first step that does not follow.

```python
def categories_of(item, facts):
    found = {cat for kind, a, cat in facts if kind == "is" and a == item}
    changed = True
    while changed:
        changed = False
        for kind, a, b in facts:
            if kind == "all" and a in found and b not in found:
                found.add(b)
                changed = True
    return found


def entails(facts, statement):
    kind, a, b = statement
    if kind == "is":
        return b in categories_of(a, facts)
    if kind == "all":
        return b in categories_of(a, facts + [("is", a, a)])
    raise ValueError(kind)


def check_chain(premises, steps):
    known = list(premises)
    for number, step in enumerate(steps, start=1):
        if not entails(known, step):
            return f"INVALID at step {number}: {step} does not follow"
        known.append(step)
    return "VALID"


if __name__ == "__main__":
    premises = [
        ("all", "UPI payment above 1 lakh", "high value payment"),
        ("all", "high value payment", "payment needing OTP"),
        ("is", "payment 42", "UPI payment above 1 lakh"),
    ]
    good_steps = [
        ("is", "payment 42", "high value payment"),
        ("is", "payment 42", "payment needing OTP"),
    ]
    print("good chain:", check_chain(premises, good_steps))

    premises_2 = [
        ("all", "mammal", "warm-blooded"),
        ("is", "sparrow", "warm-blooded"),
    ]
    bad_steps = [("is", "sparrow", "mammal")]
    print("affirming the consequent:", check_chain(premises_2, bad_steps))

    premises_3 = [
        ("all", "backend engineer", "Python user"),
        ("is", "Priya", "Python user"),
    ]
    steps_3 = [("is", "Priya", "backend engineer"), ("is", "Priya", "Python user")]
    print("hidden leap:", check_chain(premises_3, steps_3))
```

Output:

```text
good chain: VALID
affirming the consequent: INVALID at step 1: ('is', 'sparrow', 'mammal') does not follow
hidden leap: INVALID at step 1: ('is', 'Priya', 'backend engineer') does not follow
```

Most real answers are free text so a program cannot parse them. Teams then use a step-level LLM judge. The prompt asks it to assume the premises are true so it judges reasoning and not facts.

```python
STEP_JUDGE_PROMPT = """You are checking reasoning, not facts.
Assume every premise is true. For each numbered step decide whether it
follows from the premises and the earlier steps alone.
Return JSON: {{"first_invalid_step": <number or null>, "why": "..."}}

Premises:
{premises}

Steps:
{steps}"""


def build_step_judge_prompt(premises, steps):
    numbered = "\n".join(f"{i}. {s}" for i, s in enumerate(steps, start=1))
    return STEP_JUDGE_PROMPT.format(premises="\n".join(premises), steps=numbered)


if __name__ == "__main__":
    print(build_step_judge_prompt(
        ["All mammals are warm-blooded.", "Sparrows are warm-blooded."],
        ["So sparrows are mammals."],
    ))
```

```text
You are checking reasoning, not facts.
Assume every premise is true. For each numbered step decide whether it
follows from the premises and the earlier steps alone.
Return JSON: {"first_invalid_step": <number or null>, "why": "..."}

Premises:
All mammals are warm-blooded.
Sparrows are warm-blooded.

Steps:
1. So sparrows are mammals.
```

### 7.2 Code explanation

- categories_of follows All A are B rules from an item's known categories until nothing new is added. This is forward chaining.
- entails says a statement follows only if it can be derived from the premises. Being true in the real world is not enough.
- check_chain adds each valid step to what is known so later steps can build on it and stops at the first invalid step.
- The sparrow and Priya cases have true premises but invalid steps. These are exactly the errors a fact check alone would miss.
- The judge prompt numbers the steps and asks for the first invalid one so the result points to where the chain broke.

### 7.3 Best coding practices

- Check each reasoning step individually rather than only judging the final conclusion.
- Identify exactly where a chain breaks supporting more targeted debugging of the underlying model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM-as-judge tooling in DeepEval and promptfoo can run step-level reasoning rubrics at scale.
- Chain-of-thought prompting exposes the reasoning steps this check relies on.
- Symbolic tools such as the Z3 solver or the Lean proof assistant can verify reasoning that is written in a formal form.

### 8.2 Frameworks

Agent frameworks such as LangGraph from earlier in this course produce plans and intermediate steps. Reasoning Evaluation covered later in Agent Evaluation checks those steps.

### 8.3 Tools

Evaluation Datasets covered earlier can include multi-step reasoning cases with a worked solution so each step can be compared.

### 8.4 When to use each

Use Factual Correctness covered in the previous lesson for individual claims and Logical Correctness for the connections between them in a multi-step answer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- True facts can still be combined into a false broken conclusion making this check essential.
- It catches a subtle error a simple fact check alone would completely miss.

### 9.2 Drawbacks

- Judging logical validity can be more subjective than a straightforward factual check.
- A genuinely subtle reasoning error can be difficult even for an LLM judge to catch reliably.

### 9.3 Trade-offs

Logical correctness checking trades some added subjectivity for catching errors a purely factual check alone would miss entirely.

### 9.4 Common mistakes

- Checking only individual facts and assuming a correct conclusion automatically follows.
- Judging only the final conclusion without tracing which specific step actually broke the chain.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks logical correctness specifically for any multi-step reasoning or agent planning output.

### 10.2 Optimization techniques

Trace and check individual reasoning steps not just the final conclusion for more precise debugging.

### 10.3 Performance recommendations

Combine an LLM judge with periodic human review for the most complex or high-stakes reasoning chains.

---

## 11. Real Company Usage

### 11.1 OpenAI PRM800K

OpenAI's paper Let's Verify Step by Step (2023) released PRM800K with about 800 thousand human labels on individual solution steps. A model trained to judge each step beat one that judged only final answers on picking correct math solutions.

### 11.2 Google DeepMind AlphaProof

Google DeepMind's AlphaProof writes proofs in the Lean proof language. Lean checks every step mechanically so an invalid step can never pass. It reached silver medal level at the 2024 International Mathematical Olympiad together with AlphaGeometry 2.

### 11.3 FOLIO

FOLIO from Yale researchers and others is a benchmark of natural language reasoning problems annotated with first-order logic. It tests whether a conclusion follows from given premises.

### 11.4 ProcessBench

ProcessBench from the Qwen team asks models to find the earliest wrong step in math solutions. It measures step-level error detection directly.

### 11.5 BIG-Bench Hard

BIG-Bench Hard includes logical deduction and formal fallacy tasks that test whether a model can tell valid arguments from invalid ones.

### 11.6 Production architecture

A typical production architecture logs the full reasoning chain of every high stakes answer or agent plan. A step-level judge checks a sample and any chain with an invalid step is blocked or sent for human review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a logical correctness checking approach for a multi-step reasoning feature.

### 12.2 Step-by-step implementation

1. Gather a sample multi-step answer from your system.
2. Break it down into individual reasoning steps.
3. Check whether each step genuinely follows from the one before it.
4. Describe how you would fix a model that produces a broken reasoning chain.

### 12.3 Production-ready approach

A production-ready approach traces individual reasoning steps uses an LLM judge at scale and escalates a genuinely subtle case for human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model producing a confident-sounding conclusion that does not actually follow from its stated reasoning steps.

### 13.2 Debugging techniques

When a conclusion seems off trace back through each individual reasoning step to find exactly where the chain broke.

### 13.3 Monitoring

Monitor logical correctness scores continuously for any system producing multi-step reasoning or planning.

### 13.4 Logging

Log the full reasoning chain not just the final answer supporting later debugging of a broken logical link.

### 13.5 Security

Treat a broken reasoning chain in an agent's planning as a real safety concern not just a quality issue since it can lead to an unintended action.

### 13.6 Cost optimization

Catching a broken reasoning chain early is far cheaper than the cost of an agent taking an unintended incorrect action.

---

## 14. Summary

### 14.1 Key takeaways

- Logical Correctness checks whether reasoning steps genuinely follow from each other.
- True facts can still be combined into a false broken conclusion.
- It connects directly to Multi-Step Reasoning covered earlier in Agent Evaluation.

### 14.2 Important points to remember

- Check individual reasoning steps not just the final conclusion.
- A correct set of facts does not guarantee a correct conclusion.
- The next lesson covers Numerical Correctness checking whether calculations and numbers are right.

### 14.3 Quick revision

Logical Correctness checks whether each step in a model's reasoning genuinely follows from the one before it since even entirely true facts can be combined into a broken conclusion. The next lesson covers Numerical Correctness checking whether calculations and numbers are right.

