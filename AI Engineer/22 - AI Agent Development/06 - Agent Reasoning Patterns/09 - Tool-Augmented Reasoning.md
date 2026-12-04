# Tool-Augmented Reasoning

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-augmented-reasoning

Language models are good at deciding what needs to be worked out. They are much less reliable at doing the working out themselves. Multiplying a few large numbers in their head or counting days across months or recalling this year's interest rate all go wrong surprisingly often. The answer still sounds confident. Tool-Augmented Reasoning keeps the thinking with the model and hands every exact calculation and fresh fact to a tool.

![A question goes to the model which decides what is needed. A fact goes to a lookup tool. A sum or a date goes to a calculator or date tool. The model then writes the answer using only numbers from the tools](../images/aad-tool-augmented-reasoning/overview.png)

*The model decides what to compute. Tools compute it. Only tool numbers reach the answer.*

This lesson explains which kinds of work a model should never do in its head and how to split reasoning between the model and its tools. You will also see a simple check that catches any number the model made up. The Python example works out a crop loan repayment exactly with a safe calculator tool.

---

## 1. Understanding Tool-Augmented Reasoning

The idea is simple. The model reasons and tools supply anything that must be exact.

- **Reasoning step:** A decision the model makes such as which rate applies or what to compute next.
- **Calculator tool:** Does arithmetic exactly. It takes an expression and returns the result.
- **Date tool:** Counts days between dates and handles month lengths and leap years.
- **Lookup tool:** Fetches a current fact such as a rate or a price or a rule from a trusted source.
- **Grounded number:** A number in the answer that came from a tool result or from the user.
- **Number audit:** A check that every number in the final answer is grounded.

> 💡 **Think of It Like This**
> 
> Think of a cotton trader in Amravati buying from farmers at the market yard. The trader knows exactly what to work out. Weight times rate minus the moisture cut.
> 
> Still they never do it in their head. The rate comes from the board updated that morning. The sum is punched into a calculator and the slip is printed. A farmer who doubts the figure can see each number.
> 
> **The trader knowing what to multiply is the reasoning. The rate board is the lookup tool and the calculator is the calculator tool. The printed slip where every number can be traced is a grounded answer.**

---

## 2. A Real Story: The Interest Figure Nobody Could Trust

The Vidarbha region around Amravati grows much of India's cotton. Farmers take crop loans before sowing and repay after the harvest is sold.

### 2.1 The Setup

A district cooperative bank in Amravati runs a phone and WhatsApp helpline for crop loan questions. Gajanan Wankhade took Rs 1,60,000 on 12 June 2026. He wants to repay on 15 March 2027 after selling his cotton and asks how much he owes.

### 2.2 What Went Wrong

The first agent answered from the model alone. It said about nine months at 7 percent gives interest of Rs 9,600. Both parts were wrong. Nine months at 7 percent would be Rs 8,400 so the sum itself was off. It also ignored the 3 percent prompt repayment incentive that applies when the loan is repaid within a year. Farmers arrived at the branch with the wrong amount and the bank logged forty complaints in one week.

### 2.3 Tools for Every Number

The team kept the same model for the reasoning. It now calls a date tool for the days and a lookup tool for the current scheme terms. A calculator does every sum. A final check makes sure the reply contains no number that a tool did not produce.

![A tool augmented run for the crop loan. Round one counts 276 days with the date tool. Round two looks up the scheme rate of 7 percent with 3 percent off if repaid within a year. Round three confirms the incentive applies and the calculator gives 4 percent and interest of Rs 4,839.45 and a total of Rs 1,64,839.45](../images/aad-tool-augmented-reasoning/loan-run.png)

*The model chose every step. Each number came from a tool.*

> 💡 **Step by Step**
> 
> - The model reads the question and decides it first needs the exact number of days.
> - The date tool returns 276 days between 12 June 2026 and 15 March 2027.
> - Next it needs the current terms for this loan scheme and calls the lookup tool.
> - The terms are 7 percent a year with 3 percent off when repaid within 365 days.
> - The model reasons that 276 days is within a year so the incentive applies.
> - The calculator works out 7 minus 3 and then the interest of Rs 4,839.45 and the total of Rs 1,64,839.45.
> - The number check confirms every figure in the reply came from a tool or from Gajanan.

---

## 3. What Models Get Wrong in Their Heads

Some kinds of work look easy and still trip models up regularly. Each one has a simple tool that does it exactly.

| Kind of Work | What Goes Wrong | Tool to Use |
|---|---|---|
| Arithmetic | Wrong products and totals on larger numbers | A calculator or code runner |
| Dates | Wrong day counts across months and leap years | A date library |
| Current facts | Old rates and prices remembered from training | A lookup on a trusted source |
| Counting | Miscounts items in long lists or text | Code that counts |
| Units | Mixes quintals and kilograms or lakhs and millions | A conversion tool with fixed factors |

These errors are hard to spot because the reply still reads well. A wrong interest figure looks exactly like a right one. Only the tool makes it trustworthy.

> **Golden Rule**
> 
> Never let a model write an exact number it did not get from a tool or from the user.

---

## 4. Splitting the Work

Tool-augmented reasoning does not mean the model stops thinking. It means the model thinks about the right things.

- **The model chooses what to compute:** Which rate applies and whether the incentive counts. These are judgement steps.
- **Tools do the computing:** Days and interest and totals. These are exact steps.
- **Lookups replace memory:** Scheme terms change. A lookup gives today's terms and memory gives last year's.
- **Use a safe calculator:** Never pass model text to Python's eval. Allow only numbers and the four basic operations.
- **Use a code runner for bigger maths:** Loan schedules or statistics are easier as a short program run in a sandbox.

Even tiny sums like 7 minus 3 go to the calculator in the example. That keeps the rule simple. Every number has a source and there are no exceptions to remember.

---

## 5. Checking the Numbers in the Answer

A model with tools can still slip an invented number into its final reply. A number audit catches this before the reply is sent.

![A draft answer has every number pulled out. Each one is checked against the tool results and the question. If all are found the answer is sent. If not it goes back to the model with the unknown numbers](../images/aad-tool-augmented-reasoning/number-audit.png)

*Any number without a source goes back to the model before the user sees it.*

The audit is cheap because it is plain code. It compares numbers as whole values so a 4 is not found just because 4,839.45 starts with a 4. It also strips the commas first so Rs 1,64,839.45 in Indian style and 164839.45 from the calculator count as the same number. The model-only reply in the story fails it at once because 9,600 and 1,69,600 appear in no tool result.

The audit has limits you should know. It cannot tell whether a grounded number is used in the right place. A reply that swaps the interest and the total passes it. It also flags harmless numbers such as a step number in a list. Keep a short allow list for those and use the audit as a fast first filter rather than the only check.

> **Golden Rule**
> 
> Run a number audit on every reply that quotes money or dates or quantities.

---

## 6. Build Tool-Augmented Reasoning in Python

This example answers Gajanan's question twice. The first reply comes from the model alone. The second uses a date tool and a lookup and a safe calculator. Both replies go through the same number audit. The THINK lines are scripted here so the example runs without an API key. In a real agent each THINK and TOOL pair is one tool call that the model chooses in the loop you built in Module 4.

### 6.1 The Full Code

```python
import ast
import operator
import re
from datetime import date

QUESTION = "I took a Rs 160000 KCC crop loan on 12 June 2026. How much do I repay on 15 March 2027?"

RATES = {"kcc crop loan": {"rate": 7, "prompt_incentive": 3, "within_days": 365}}

OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv}


def days_between(start, end):
    return (date.fromisoformat(end) - date.fromisoformat(start)).days


def lookup_rate(scheme):
    return RATES[scheme]


def calculator(expression):
    def ev(node):
        if isinstance(node, ast.Expression):
            return ev(node.body)
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](ev(node.left), ev(node.right))
        raise ValueError("only numbers and + - * / are allowed")
    return round(ev(ast.parse(expression, mode="eval")), 2)


def head_only_answer(question):
    return "About 9 months at 7 percent gives interest of Rs 9600. Please repay Rs 169600."


NUMBER = r"\d[\d,]*(?:\.\d+)?"


def numbers(text):
    return [n.replace(",", "") for n in re.findall(NUMBER, text)]


def audit(answer, sources):
    known = set(numbers(" ".join(sources)))
    return [n for n in numbers(answer) if n not in known]


def tool_augmented(question):
    sources = [question]
    tools = {"days_between": days_between, "lookup_rate": lookup_rate, "calculator": calculator}

    def use(thought, name, *args):
        out = tools[name](*args)
        sources.append(str(out))
        if thought:
            print(f"  THINK {thought}")
        print(f"  TOOL  {name}({', '.join(repr(a) for a in args)}) -> {out}")
        return out

    days = use("I need the exact number of days", "days_between", "2026-06-12", "2027-03-15")
    r = use("I need today's rate for this scheme", "lookup_rate", "kcc crop loan")
    on_time = days <= r["within_days"]
    print(f"  THINK {days} days is {'within' if on_time else 'beyond'} {r['within_days']} so the incentive {'applies' if on_time else 'is lost'}")
    rate = use("", "calculator", f"{r['rate']} - {r['prompt_incentive']}") if on_time else r["rate"]
    interest = use("", "calculator", f"160000 * {rate} / 100 * {days} / 365")
    total = use("", "calculator", f"160000 + {interest}")
    answer = f"Repay Rs {total} on 15 March 2027. Interest is Rs {interest} for {days} days at {rate} percent after the prompt repayment incentive."
    return answer, sources


print(f"Farmer: {QUESTION}\n")
print("Model working in its head")
a1 = head_only_answer(QUESTION)
print(f"  {a1}")
print(f"  Numbers not found in any tool result or the question: {audit(a1, [QUESTION])}\n")
print("Tool augmented reasoning")
a2, sources = tool_augmented(QUESTION)
print(f"\n  {a2}")
print(f"  Numbers not found in any tool result or the question: {audit(a2, sources)}")
```

### 6.2 What You Will See

Save the file as `crop_loan.py` and run `python crop_loan.py`.

```text
Farmer: I took a Rs 160000 KCC crop loan on 12 June 2026. How much do I repay on 15 March 2027?

Model working in its head
  About 9 months at 7 percent gives interest of Rs 9600. Please repay Rs 169600.
  Numbers not found in any tool result or the question: ['9', '7', '9600', '169600']

Tool augmented reasoning
  THINK I need the exact number of days
  TOOL  days_between('2026-06-12', '2027-03-15') -> 276
  THINK I need today's rate for this scheme
  TOOL  lookup_rate('kcc crop loan') -> {'rate': 7, 'prompt_incentive': 3, 'within_days': 365}
  THINK 276 days is within 365 so the incentive applies
  TOOL  calculator('7 - 3') -> 4
  TOOL  calculator('160000 * 4 / 100 * 276 / 365') -> 4839.45
  TOOL  calculator('160000 + 4839.45') -> 164839.45

  Repay Rs 164839.45 on 15 March 2027. Interest is Rs 4839.45 for 276 days at 4 percent after the prompt repayment incentive.
  Numbers not found in any tool result or the question: []
```

### 6.3 How the Code Works

1. **days_between.** Uses Python's date library so month lengths and leap years are handled exactly.
2. **lookup_rate.** Returns the current terms of the loan scheme from a table that stands in for the bank's rate system.
3. **calculator.** Parses the expression and allows only numbers and four operations. Anything else raises an error.
4. **numbers and audit.** Pull every number out of a text and drop the commas. The audit then checks each number in the answer against the question and the tool results.
5. **tool_augmented.** Records every tool result as a source. It applies the incentive only when the days are within the limit.

### 6.4 Try These Changes Yourself

1. Change the repay date in the `days_between` call to 2027-07-20. The day count becomes 403 so the incentive is lost and the rate stays at 7 percent.
2. Pass `__import__('os')` to the calculator and see it refuse.
3. Add a made up number to the final answer and watch the audit flag it.

---

## 7. Common Mistakes

Teams often add tools and then let the model keep doing the risky parts anyway.

### 7.1 Mistakes Teams Make

- Giving the model a calculator but letting it do small sums in its head.
- Running model written expressions through eval with no limits.
- Trusting the model's memory for rates and rules that change every year.
- Counting days by assuming every month has thirty days.
- Sending replies with money figures and no number audit.
- Rounding in the middle of a calculation instead of only at the end.

> **Golden Rule**
> 
> A calculator tool must reject anything that is not plain arithmetic. Model text is never safe to run directly.

---

## 8. Interview Questions

These questions check whether you know where model reasoning ends and tools begin.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is tool-augmented reasoning? | The model reasons and decides while tools do exact maths and fetch fresh facts. |
| Why not let the model do arithmetic? | It often gets larger sums wrong and the wrong answer still sounds sure. |
| Why use a lookup instead of memory? | Rates and rules change. Memory holds old values. |
| How do you build a safe calculator? | Parse the expression and allow only numbers and basic operators. Never use eval on model text. |
| What is a number audit? | A check that every number in the reply came from a tool or the user. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The model decides what to compute and tools compute it.
- Dates and arithmetic and counting and units all go to tools.
- Current facts come from lookups and never from memory.
- A safe calculator allows only plain arithmetic.
- A number audit stops invented figures from reaching users.

### 9.2 What Comes Next

Some decisions involve choosing between several options against many criteria. The next lesson **Structured Decision-Making** shows how to make those choices the same way every time and record why.

