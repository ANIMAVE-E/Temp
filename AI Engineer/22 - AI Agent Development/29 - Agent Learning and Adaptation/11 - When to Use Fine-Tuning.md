# When to Use Fine-Tuning

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-when-to-use-fine-tuning

Fine tuning is not the first tool to pick up. Prompts and examples and retrieval solve most problems faster and are easier to change. There are cases where fine tuning clearly pays off. The task stays the same for months. You have hundreds to thousands of good and consistent examples. Calls come in huge numbers so a long prompt costs a lot every day. Replies must follow a strict format or house style that prompts keep missing. Speed matters and a smaller tuned model answers much faster than a big general one. **Knowing when to use fine tuning** means checking these signs and working out whether the savings and gains repay the cost of training and upkeep.

![A stable task with a fixed format and thousands of good examples and high call volume where savings repay training soon is a case to fine tune a smaller model](../images/aad-when-to-use-fine-tuning/overview.png)

*The signs that point to fine tuning.*

This lesson lists the signals that point toward tuning and shows how to work out the payback. It also covers which tasks gain the most. A Python example then checks four tasks for a handloom export group.

---

## 1. Understanding the Decision

These words help weigh fine tuning against other options.

- **Payback period:** How many months of savings it takes to repay training.
- **Prompt overhead:** Tokens spent on instructions and examples in every call.
- **Distillation:** Training a small model to copy a big model on one task.
- **Upkeep:** The cost of hosting and retraining and testing a tuned model.
- **Latency:** How long a reply takes to arrive.
- **Task stability:** How rarely the task and its rules change.

> 💡 **Think of It Like This**
> 
> Think of a handloom export office in Chirala. For a few odd jobs the manager reads a long instruction sheet to whichever clerk is free. For the daily job of sorting thousands of buyer letters she trains one clerk thoroughly.
> 
> Training takes a week but after that the clerk sorts quickly with no sheet. It would be a waste to train someone for a job done once a year.
> 
> **Reading the sheet each time is prompting. Training the clerk is fine tuning. The daily sorting job is the kind of task where training pays back.**

---

## 2. A Real Story: A Lakh Every Month

Chirala is a coastal town in Bapatla district of Andhra Pradesh. It is famous for handloom weaving and many families there make fabric for export.

### 2.1 The Setup

A handloom export cooperative in Chirala received about fifty thousand buyer enquiries a day through its website and chat. An agent sorted each enquiry into one of twelve desks. Managing director Padmavathi Gupta wanted enquiries routed within seconds. Developer Ravi Teja Kanna used a large general model with a long prompt full of rules and examples.

### 2.2 What Went Wrong

Each call carried a prompt of about 3200 tokens. The model took more than two seconds per reply and the bill passed a lakh of rupees a month. The rules had not changed in a year and the team had thousands of enquiries already sorted by staff.

![Fifty thousand enquiries a day. Each call carried a 3200 token prompt. The big model was slow and costly. The bill passed a lakh a month](../images/aad-when-to-use-fine-tuning/cost.png)

*A stable task paying a prompt tax every call.*

### 2.3 Checking the Case

Ravi Teja checked the signs before training anything.

> 💡 **Step by Step**
> 
> - He confirmed the sorting rules had been stable for a year.
> - He counted six thousand enquiries already sorted correctly.
> - He worked out the monthly bill with and without the long prompt.
> - Training and hosting and upkeep costs were added in.
> - He found the training would pay back within a month.
> - Prompting stayed for the price questions whose facts change weekly.

---

## 3. Signs That Favour Fine Tuning

Several signs together make a strong argument.

![A good fit for fine tuning has the same task every day and many labelled examples and high volume or low latency needs and a strict style or format](../images/aad-when-to-use-fine-tuning/signs.png)

*Look for several signs at once.*

| Sign | Why It Helps |
|---|---|
| Stable task | The tuned model stays useful for months |
| Many good examples | Enough data to learn from |
| High volume | Savings per call add up fast |
| Strict format or style | Weights hold the pattern better than prompts |
| Low latency needed | Small tuned models answer faster |

> **Golden Rule**
> 
> Work out the payback before training. If savings do not repay training and upkeep within a few months keep prompting.

---

## 4. Tasks That Gain Most

Some kinds of work suit fine tuning well.

| Task Type | Example |
|---|---|
| Classification | Sorting enquiries to desks |
| Extraction | Turning messages into order JSON |
| House style | Replies in a brand voice |
| Tool call format | Always valid arguments for one tool |
| Distillation | A small model copying a big one on one task |

---

## 5. Doing the Sums

A simple calculation guides the choice.

- **Current cost:** Calls per month times tokens times price on the big model.
- **Tuned cost:** Calls times a short prompt on the small model plus upkeep.
- **Training cost:** Data labelling and training runs and testing.
- **Payback:** Training cost divided by monthly savings.
- **Quality check:** The tuned model must match or beat the big one on examples it never saw.

Two points often change the sum. First most large model APIs now offer **prompt caching**. When the long instruction part of the prompt is identical on every call the provider can charge a fraction of the normal input price for it and reply faster. So check the cached price before blaming prompt overhead. Second a tuned model on a hosted API can cost more per token than the same base model without tuning. Some providers also charge for hosting a tuned model even when it is idle. Use the real price sheet for the exact model you would tune and not the base price.

---

## 6. Deciding in Python

This example checks four tasks for the cooperative. For each one it works out the monthly cost of a large model with a long prompt and of a tuned small model with upkeep. It then works out how many months it takes to repay training. A short checklist counts the signs and gives a heavy minus when facts change often. A task is tuned only when the checklist is strong and payback is within six months.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All prices are made up rupee figures for the example.

```python
LARGE = {"in_price": 0.02, "out_price": 0.08, "latency_s": 2.4}
SMALL_TUNED = {"in_price": 0.003, "out_price": 0.01, "latency_s": 0.5}
TRAINING_COST = 60000
UPKEEP_PER_MONTH = 3000


def monthly_cost(model, calls, prompt_tokens, out_tokens):
    per_call = prompt_tokens / 1000 * model["in_price"] + out_tokens / 1000 * model["out_price"]
    return per_call * calls


TASKS = [
    {"name": "sort export enquiries", "stable": True, "examples": 6000, "volume": 50000,
     "format": True, "facts_change": False, "prompt_tokens": 3200},
    {"name": "answer yarn price questions", "stable": False, "examples": 300, "volume": 2000,
     "format": False, "facts_change": True, "prompt_tokens": 900},
    {"name": "write buyer replies in house style", "stable": True, "examples": 2500, "volume": 12000,
     "format": True, "facts_change": False, "prompt_tokens": 2100},
    {"name": "one off catalogue cleanup", "stable": True, "examples": 100, "volume": 400,
     "format": True, "facts_change": False, "prompt_tokens": 1500},
]


def checklist(t):
    points = []
    if t["stable"]:
        points.append("task is stable")
    if t["examples"] >= 1000:
        points.append("1000+ good examples")
    if t["volume"] * 30 >= 300000:
        points.append("high volume")
    if t["format"]:
        points.append("fixed format or style")
    if t["facts_change"]:
        points.append("facts change often (minus)")
    score = len(points) - 2 * t["facts_change"]
    return score, points


def main():
    for t in TASKS:
        calls = t["volume"] * 30
        big = monthly_cost(LARGE, calls, t["prompt_tokens"], 150)
        small = monthly_cost(SMALL_TUNED, calls, 200, 150) + UPKEEP_PER_MONTH
        saving = big - small
        months = TRAINING_COST / saving if saving > 0 else None
        score, points = checklist(t)
        verdict = "fine tune" if score >= 4 and months and months <= 6 else "keep prompting"
        print(t["name"])
        print(f"  large model with long prompt  Rs {big:>7,.0f} a month  {LARGE['latency_s']} s a reply")
        print(f"  tuned small model             Rs {small:>7,.0f} a month  {SMALL_TUNED['latency_s']} s a reply")
        print(f"  pays back training in         {f'{months:.1f} months' if months else 'never'}")
        print(f"  checklist {score}: {', '.join(points)}")
        print(f"  verdict: {verdict}")
        print()


main()
```

### 6.2 What You Will See

Save the file as when_to_fine_tune.py and run `python when_to_fine_tune.py`.

```text
sort export enquiries
  large model with long prompt  Rs 114,000 a month  2.4 s a reply
  tuned small model             Rs   6,150 a month  0.5 s a reply
  pays back training in         0.6 months
  checklist 4: task is stable, 1000+ good examples, high volume, fixed format or style
  verdict: fine tune

answer yarn price questions
  large model with long prompt  Rs   1,800 a month  2.4 s a reply
  tuned small model             Rs   3,126 a month  0.5 s a reply
  pays back training in         never
  checklist -1: facts change often (minus)
  verdict: keep prompting

write buyer replies in house style
  large model with long prompt  Rs  19,440 a month  2.4 s a reply
  tuned small model             Rs   3,756 a month  0.5 s a reply
  pays back training in         3.8 months
  checklist 4: task is stable, 1000+ good examples, high volume, fixed format or style
  verdict: fine tune

one off catalogue cleanup
  large model with long prompt  Rs     504 a month  2.4 s a reply
  tuned small model             Rs   3,025 a month  0.5 s a reply
  pays back training in         never
  checklist 2: task is stable, fixed format or style
  verdict: keep prompting
```

### 6.3 How the Code Works

1. **LARGE and SMALL_TUNED.** Prices per thousand tokens and reply time for each model.
2. **monthly_cost.** Works out the bill from calls and prompt and output tokens.
3. **checklist.** Lists the signs present and subtracts for changing facts.
4. **TASKS.** Four jobs with their volume and examples and prompt size.
5. **main.** Prints costs and payback and a verdict for each task.

Look at the enquiry sorting task. The large model cost Rs 114,000 a month and the tuned model Rs 6,150 so training paid back in under a month. Buyer replies in house style also paid back in under four months. Yarn price questions were cheaper on the large model and their facts change often. The one off catalogue cleanup would never repay training.

### 6.4 Try These Changes Yourself

1. Double the training cost and see which verdicts change.
2. Cut the enquiry prompt to 800 tokens with better wording.
3. Add a speed rule that forces tuning when replies must take under one second.
4. Apply a 90 percent discount to the repeated part of the enquiry prompt to model prompt caching and see if tuning still wins.

---

## 7. Common Mistakes

These mistakes lead to tuning at the wrong time.

### 7.1 Mistakes Teams Make

- Fine tuning before trying a better prompt.
- Ignoring upkeep and retraining costs.
- Paying for a long repeated prompt without turning on prompt caching.
- Tuning tasks whose rules change often.
- Too few examples to learn from.
- Not comparing quality with the big model.
- Tuning for a job done only a few times.

> **Golden Rule**
> 
> Try a shorter and clearer prompt first. Sometimes it removes most of the cost that made fine tuning look attractive.

---

## 8. Interview Questions

These questions check whether you know when to fine tune.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Name two reasons to fine tune. | A stable task and high call volume. |
| What is prompt overhead? | Tokens spent on instructions in every call. |
| How is payback worked out? | Training cost divided by monthly savings. |
| What is distillation? | Training a small model to copy a big one on a task. |
| Why can tuned models be faster? | They are smaller and need short prompts. |
| What must the tuned model match? | The big model on a held out check. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Prompting comes first.
- Look for stable tasks with many examples.
- High volume and strict formats favour tuning.
- Work out payback including upkeep.
- Check quality on held out data.

### 9.2 What Comes Next

The opposite question matters just as much. The next lesson **When Not to Use Fine-Tuning** covers the cases where it hurts more than it helps.

