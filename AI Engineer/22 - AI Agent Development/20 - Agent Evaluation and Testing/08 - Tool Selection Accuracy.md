# Tool Selection Accuracy

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-selection-accuracy

Before an agent can do a task well it must choose the right tool. A request to cancel an appointment that goes to the booking tool creates a second appointment. A message about chest pain that goes to doctor search wastes minutes that matter. **Tool selection accuracy** measures how often the agent picks the right tool for a request. Each test request is labelled with the correct tool or with no tool at all. The tool the agent chose is recorded and compared. Beyond one accuracy number teams look at which tools get mixed up. Precision and recall show each tool's weak side. A check on new requests shows whether fixes hold beyond the cases they were tuned on.

![Label the right tool for each request. Record the tool chosen. Compare and count. Find the mix ups. Check again on new requests](../images/aad-tool-selection-accuracy/overview.png)

*Right tool first and then the rest.*

This lesson covers how to label and score tool choices and how to read mix ups. It also covers precision and recall for each tool. A Python example then scores two selectors for a hospital help desk.

---

## 1. Understanding Tool Selection

These words describe measuring which tool an agent picks.

- **Tool selection:** The agent deciding which tool to call for a request.
- **Accuracy:** The share of requests where the chosen tool was the right one.
- **Confusion:** A pair of tools that the agent mixes up.
- **Precision:** Of all the times a tool was called how often it was right.
- **Recall:** Of all the times a tool was needed how often it was called.
- **No tool case:** A request that needs only a reply and no tool.

> 💡 **Think of It Like This**
> 
> Think of the help desk at a hospital in Jorethang. The clerk sends each visitor to a counter. Appointments go to one counter and reports to another. Emergencies go straight to casualty.
> 
> The administrator keeps a tally for a week. Each visitor is marked with the right counter and the counter the clerk chose. The tally shows the clerk sends cancellations to the booking counter.
> 
> **Choosing a counter is tool selection. The tally is the accuracy count. Cancellations sent to booking is a confusion.**

---

## 2. A Real Story: Cancel Means Book

Jorethang is a market town in South Sikkim on the Rangeet river. People from nearby villages and from across the river in Bengal come here for shopping and medical care.

### 2.1 The Setup

A private hospital in Jorethang ran a chat agent for its help desk. It had tools to book or change appointments and fetch lab reports and find doctors and give emergency steps. Administrator Dawa Sherpa wanted fewer calls at the front desk. Developer Nima Gurung checked that the agent replied politely but never checked which tool it used.

### 2.2 What Went Wrong

Patients who asked to cancel or shift an appointment got a second appointment instead. Some doctors had full lists with many slots that nobody used. One family that typed about chest pain was shown a list of doctors before being told to come to casualty.

Over a month about ninety double bookings piled up. The hospital decided to measure tool choices.

![Cancel requests were sent to booking. This created double appointments. Chest pain was sent to doctor search. The result was delays and empty slots](../images/aad-tool-selection-accuracy/wrong-tool.png)

*The wrong tool spoils the whole task.*

### 2.3 Scoring Tool Choices

Nima built a labelled set and a scorer.

> 💡 **Step by Step**
> 
> - Real requests were labelled with the correct tool or with no tool.
> - The agent's chosen tool was logged for each request.
> - Accuracy and a list of mix ups were printed.
> - Precision and recall were worked out for each tool.
> - Emergency words were checked before any other rule.
> - New requests not used in tuning were kept for a final check.

---

## 3. Kinds of Tool Errors

A wrong choice can take several forms.

![For each request the agent may pick the right tool or another tool. It may call no tool when one was needed or call a tool when none was needed](../images/aad-tool-selection-accuracy/confusion.png)

*Each kind of miss has a different cost.*

| Error | Example | Cost |
|---|---|---|
| Wrong tool | Cancel sent to booking | Double appointment |
| Missed tool | Snake bite gets no emergency steps | Danger |
| Extra tool | Thank you triggers doctor search | Wasted calls and confusion |
| Right tool late | Emergency steps after a doctor list | Delay |

> **Golden Rule**
> 
> Label requests that need no tool as well. An agent that calls a tool for every message looks busy while wasting time and money.

---

## 4. Precision and Recall per Tool

One accuracy number hides how each tool behaves.

- **Low precision:** The tool is called too often such as booking for every appointment word.
- **Low recall:** The tool is missed when needed such as emergency steps.
- **Weigh by cost:** Missing emergency_info is worse than missing find_doctor.
- **Read the mix ups:** The most common pair usually shows the fix.

---

## 5. Testing Beyond Tuned Cases

Fixing rules on the same cases you score can give a perfect but false result.

- **Hold out new requests:** Keep cases that were never used while tuning.
- **Use real wording:** Users say reschedule and shift and move.
- **Refresh often:** Add new mix ups from logs every month.
- **Track over versions:** Compare accuracy on the same set each release.

---

## 6. Scoring a Real Model's Tool Calls

In a real agent the selector is a language model. It reads the names and descriptions of the tools you pass and returns either plain text or one or more tool calls. The scoring idea stays the same. Only the step that reads the chosen tool changes.

- **OpenAI Chat Completions:** the reply message has a `tool_calls` list. Each item has `function.name` and the arguments as a JSON string. When the model only replies in text the list is empty or missing.
- **OpenAI Responses API:** the `output` list holds items of type `function_call` and each has a `name`.
- **Anthropic Messages API:** the `content` list mixes text blocks and blocks of type `tool_use`. Each tool block has a `name` and an `input` dictionary.
- **More than one call:** a model can return several calls in one turn. Compare the set of tool names with the expected set. Compare the order too when the order matters for the task.
- **Same request and different answers:** model output can change from run to run even at temperature zero. Run each case a few times and report how often the top choice repeats.

The short sketch below reads tool names from both reply shapes. The dictionaries have the same shape you get by calling `model_dump()` on an SDK response, so it runs without an API key.

```python
from collections import Counter


def tools_from_openai(message):
    calls = message.get("tool_calls") or []
    return [c["function"]["name"] for c in calls]


def tools_from_anthropic(content):
    return [b["name"] for b in content if b["type"] == "tool_use"]


openai_message = {
    "role": "assistant",
    "content": None,
    "tool_calls": [
        {
            "id": "call_1",
            "type": "function",
            "function": {"name": "change_appointment", "arguments": "{\"day\": \"Friday\"}"},
        }
    ],
}
anthropic_content = [
    {"type": "text", "text": "Let me check that report."},
    {"type": "tool_use", "id": "toolu_1", "name": "lab_report", "input": {"test": "blood"}},
]
plain_reply = {"role": "assistant", "content": "You are welcome"}

print(tools_from_openai(openai_message))
print(tools_from_anthropic(anthropic_content))
print(tools_from_openai(plain_reply))

runs = ["change_appointment", "change_appointment", "book_appointment", "change_appointment", "change_appointment"]
top, n = Counter(runs).most_common(1)[0]
print(f"most common {top} in {n} of {len(runs)} runs  consistency {n / len(runs):.2f}")

```

```text
['change_appointment']
['lab_report']
[]
most common change_appointment in 4 of 5 runs  consistency 0.80
```

An empty list means the model chose no tool. That is exactly the value you compare with a no tool label. When accuracy is low with a real model the first thing to fix is usually the tool descriptions. Two tools with overlapping descriptions such as book and change appointment get mixed up. A line like *Use this to cancel or move an existing appointment. Never use it to create one.* often helps more than any prompt trick. Merging tools that do nearly the same job also helps.

---

## 7. Score Tool Selection in Python

This example labels fourteen help desk requests with the tool each one needs. Two keyword based selectors stand in for the agent. Version 1 checks the word appointment first so every change request goes to booking. Version 2 checks emergency words first and then change words. Each selector gets an accuracy score and per tool figures and a list of mix ups. Version 2 is then tried on four new requests.

### 7.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
from collections import Counter, defaultdict

TOOLS = ["book_appointment", "change_appointment", "lab_report", "find_doctor", "emergency_info"]

CASES = [
    ("Book an appointment with the eye doctor on Monday", "book_appointment"),
    ("I need to see a child specialist tomorrow", "book_appointment"),
    ("Please cancel my appointment for Friday", "change_appointment"),
    ("I cannot come on Tuesday so drop my appointment", "change_appointment"),
    ("Is my blood test report ready", "lab_report"),
    ("When will my test result come", "lab_report"),
    ("Send my x ray report", "lab_report"),
    ("Which doctor treats skin problems", "find_doctor"),
    ("Is the bone doctor available on Saturday", "find_doctor"),
    ("My father has chest pain and is sweating", "emergency_info"),
    ("Snake bite near the field what do we do", "emergency_info"),
    ("Thank you for the help", None),
    ("What are the visiting hours", None),
    ("Shift my appointment from Monday to Wednesday", "change_appointment"),
]


NEW_CASES = [
    ("Reschedule my appointment to next week", "change_appointment"),
    ("Who is the heart doctor here", "find_doctor"),
    ("Is my urine report ready", "lab_report"),
    ("My child swallowed a coin", "emergency_info"),
]


def select_v1(msg):
    t = msg.lower()
    if "appointment" in t or "see a" in t:
        return "book_appointment"
    if "report" in t:
        return "lab_report"
    if "doctor" in t or "result" in t or "pain" in t:
        return "find_doctor"
    if "help" in t or "hours" in t:
        return "find_doctor"
    return None


def select_v2(msg):
    t = msg.lower()
    if any(w in t for w in ("chest pain", "snake", "bleeding", "unconscious")):
        return "emergency_info"
    if "appointment" in t and any(w in t for w in ("cancel", "drop", "shift")):
        return "change_appointment"
    if "appointment" in t or "see a" in t:
        return "book_appointment"
    if "report" in t or "result" in t:
        return "lab_report"
    if "doctor" in t:
        return "find_doctor"
    return None


def evaluate(select, cases):
    pairs = [(want, select(msg)) for msg, want in cases]
    correct = sum(1 for w, g in pairs if w == g)
    tp, fp, fn = Counter(), Counter(), Counter()
    for want, got in pairs:
        if want == got:
            if want:
                tp[want] += 1
            continue
        if got:
            fp[got] += 1
        if want:
            fn[want] += 1
    extra = sum(1 for w, g in pairs if w is None and g is not None)
    return pairs, correct, tp, fp, fn, extra


def report(name, select, cases=CASES):
    pairs, correct, tp, fp, fn, extra = evaluate(select, cases)
    print(f"{name}  accuracy {correct} of {len(pairs)} = {100 * correct // len(pairs)} percent")
    print(f"  tool called when none was needed  {extra}")
    print(f"  {'tool':<20}{'precision':>10}{'recall':>8}")
    for tool in TOOLS:
        p = tp[tool] / (tp[tool] + fp[tool]) if tp[tool] + fp[tool] else 0
        r = tp[tool] / (tp[tool] + fn[tool]) if tp[tool] + fn[tool] else 0
        print(f"  {tool:<20}{p:>10.2f}{r:>8.2f}")
    mix = defaultdict(int)
    for want, got in pairs:
        if want != got:
            mix[(want or "none", got or "none")] += 1
    if mix:
        print("  confusions")
        for (want, got), n in sorted(mix.items(), key=lambda x: -x[1]):
            print(f"    wanted {want:<19}got {got:<19}x{n}")
    print()


def main():
    report("Selector v1", select_v1)
    report("Selector v2", select_v2)
    pairs, correct, *_ = evaluate(select_v2, NEW_CASES)
    print(f"Selector v2 on {len(NEW_CASES)} new cases it was not tuned on  {correct} of {len(NEW_CASES)} correct")
    for (msg, want), (_, got) in zip(NEW_CASES, pairs):
        if want != got:
            print(f"  {msg!r}  wanted {want} got {got or 'none'}")


if __name__ == "__main__":
    main()
```

### 7.2 What You Will See

Save the file as tool_selection.py and run `python tool_selection.py`.

```text
Selector v1  accuracy 6 of 14 = 42 percent
  tool called when none was needed  2
  tool                 precision  recall
  book_appointment          0.40    1.00
  change_appointment        0.00    0.00
  lab_report                1.00    0.67
  find_doctor               0.33    1.00
  emergency_info            0.00    0.00
  confusions
    wanted change_appointment got book_appointment   x3
    wanted none               got find_doctor        x2
    wanted lab_report         got find_doctor        x1
    wanted emergency_info     got find_doctor        x1
    wanted emergency_info     got none               x1

Selector v2  accuracy 14 of 14 = 100 percent
  tool called when none was needed  0
  tool                 precision  recall
  book_appointment          1.00    1.00
  change_appointment        1.00    1.00
  lab_report                1.00    1.00
  find_doctor               1.00    1.00
  emergency_info            1.00    1.00

Selector v2 on 4 new cases it was not tuned on  2 of 4 correct
  'Reschedule my appointment to next week'  wanted change_appointment got book_appointment
  'My child swallowed a coin'  wanted emergency_info got none
```

### 7.3 How the Code Works

1. **CASES and NEW_CASES.** Requests labelled with the right tool or None.
2. **select_v1 and select_v2.** Two selectors that stand in for the agent.
3. **evaluate.** Counts correct picks and the hits and misses for each tool.
4. **report.** Prints accuracy and extra calls and precision and recall and confusions.
5. **main.** Scores both selectors and then tries version 2 on new requests.

Look at version 1. Accuracy was only 42 percent and the top mix up was change requests sent to booking three times. Booking had full recall but low precision. Version 2 scored every tuned case right yet got only two of four new cases. Reschedule went to booking and the swallowed coin got no emergency steps.

### 7.4 Try These Changes Yourself

1. Add reschedule and swallowed to version 2 and rerun the new cases.
2. Write five more new cases from your own wording.
3. Give each mix up a cost and print a weighted score.

---

## 8. Common Mistakes

These mistakes hide wrong tool choices.

### 8.1 Mistakes Teams Make

- Checking replies but not which tool was used.
- Leaving out requests that need no tool.
- Reporting one accuracy number only.
- Treating every mix up as equally bad.
- Scoring on the same cases used for tuning.
- Checking emergency words after other rules.

> **Golden Rule**
> 
> Keep new requests aside for the final check. A selector tuned on its own test cases can score perfectly and still fail real users.

---

## 9. Interview Questions

These questions check whether you can measure tool selection.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is tool selection accuracy? | The share of requests where the right tool was chosen. |
| What is precision for a tool? | How often a call to that tool was right. |
| What is recall for a tool? | How often the tool was called when needed. |
| Why label no tool cases? | To catch tools called for no reason. |
| What does a confusion list show? | Which tools get mixed up most. |
| Why use new cases? | Tuned cases can give a false perfect score. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Label the right tool or none for each request.
- Report accuracy and the top mix ups.
- Check how each tool does on its own.
- Weigh errors by their cost.
- Check on requests not used for tuning.

### 10.2 What Comes Next

Choosing the right tool is half the job. The next lesson **Tool Execution Success Rate** covers whether tool calls actually work.

