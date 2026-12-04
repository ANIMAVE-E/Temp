# Aggregating Agent Results

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-aggregating-agent-results

When several agents work on parts of one job their results must be joined into one answer. This step looks simple and causes many quiet errors. Results arrive in different units and formats. Some arrive late and some never arrive. Two agents may report the same fact twice. A model asked to merge everything may add dollars to rupees or skip a missing part without saying so. **Aggregating agent results** well means converting results to one form and checking that every part is present. The combining is done in code and each part keeps a note of which agent supplied it.

![Five agents send results to an aggregator in code. Rs 650 comes from the workshop agent and Rs 420 from the materials agent and Rs 60 from the packing agent. USD 3.5 comes from the freight agent while the insurance agent has not replied yet. A quote with every source comes out](../images/aad-aggregating-agent-results/overview.png)

*Results come in different units and one has not arrived. The aggregator must handle both.*

This lesson covers the common ways to combine results and the checks that must come first. You will also see how to handle results that are missing or late. A Python example then builds an export quote with a naive aggregator and with one written in code.

---

## 1. Understanding Aggregation

These words describe how results are combined.

- **Aggregator:** The part of the system that joins results into one answer.
- **Normalising:** Converting results to the same unit and format before combining.
- **Partial result:** An answer built when some parts are still missing.
- **Source note:** A record of which agent supplied each part.
- **Merge:** Joining results that cover different parts of the job.
- **Vote:** Choosing the answer most agents gave when they did the same task.
- **Synthesis:** A model writing one answer in words from several results.

> 💡 **Think of It Like This**
> 
> Think of the office of a school in Bidar preparing report cards. Subject teachers send their marks. The maths teacher marks out of 50 and the science teacher marks out of 100. The art teacher has not sent anything yet.
> 
> A careful clerk converts every subject to the same scale before adding. He does not count missing art marks as zero. He calls the art teacher and writes each teacher's name beside the marks.
> 
> **The clerk is the aggregator. Converting marks to one scale is normalising. Calling the art teacher is how a missing part is handled. The names beside the marks are source notes.**

---

## 2. A Real Story: The Quote That Mixed Rupees and Dollars

Bidar is famous for Bidriware. Craftsmen inlay silver into dark metal vases and boxes that sell to buyers around the world.

### 2.1 The Setup

A Bidriware exporter in Bidar prepared quotes for overseas stores with a team of agents. Owner Shah Rasheed wanted a quote within an hour of any enquiry. Developer Anusha Patil had one agent each for making cost and silver and packing and freight and insurance. A model joined their replies into the final quote.

### 2.2 What Went Wrong

A store in the United States asked for 500 vases. The freight agent replied with USD 3.5 per piece. The joining model added 3.5 to the rupee figures as if it were rupees. Its insurance agent was slow and the model went ahead without it.

The quote went out at Rs 1,417 a piece. But the real cost with margin was Rs 1,811. The store accepted at once and Shah honoured the price. He lost about Rs 1.97 lakh on the order.

![The naive aggregator adds 3.5 dollars as 3.5 rupees and skips the missing insurance. It quotes Rs 1,417 a piece and the order is Rs 1.97 lakh short on 500 vases](../images/aad-aggregating-agent-results/naive.png)

*Every agent gave the right figure. The joining step got it wrong.*

### 2.3 Aggregating in Code

Anusha moved the joining step out of the model.

> 💡 **Step by Step**
> 
> - Every agent now returns a value and a unit and its own name.
> - The aggregator converts every value to rupees at the day's rate.
> - It checks that all five parts are present and asks again for any missing part.
> - Code adds the parts and applies the margin.
> - The model only writes the covering note to the buyer using the final figures.

---

## 3. Ways to Combine Results

The right method depends on whether agents did different parts or the same task.

| Method | When to Use It | Example |
|---|---|---|
| Merge fields | Agents did different parts | Cost lines added into one quote |
| Join sections | Agents wrote different sections | A report with one section from each agent |
| Vote | Several agents answered one question | Three agents classify a complaint |
| Pick the best | Agents gave options with scores | Choose the cheapest shipping offer |
| Synthesis by a model | The answer must read as one piece of writing | A covering note built from final figures |

Arithmetic and counting belong in code. A model is useful for the words around the numbers. Frameworks help with the collecting part. In LangGraph you can fan out to workers with `Send` and give the results key a reducer such as `operator.add`. Each worker's result is then appended to one list and the aggregator node runs once all of them have returned. The checks in the next section still belong in that aggregator node.

---

## 4. Checks Before You Combine

Most aggregation errors happen before the combining step. These checks catch them.

![Agent results are converted to one unit. The aggregator checks every part is there. Then it combines them in code and gives an answer with sources](../images/aad-aggregating-agent-results/pipeline.png)

*Convert first and check second. Only then combine.*

- **Convert units:** Turn dollars into rupees and grams into kilograms before adding.
- **Match formats:** Dates and IDs and names should look the same in every result.
- **Remove duplicates:** Two agents reporting the same fact should count once.
- **Check required parts:** Compare what arrived with the list of parts the answer needs.
- **Keep source notes:** Every part carries the name of the agent that supplied it.

---

## 5. Missing and Late Results

In any team some results will be late or missing. Decide in advance what happens.

- **Wait with a limit:** Give each agent a time limit before the aggregator moves on.
- **Ask again:** A missing part can be requested once more before giving up.
- **Answer in part:** If waiting is not possible send what you have and say clearly what is missing.
- **Hold risky answers:** A price or a promise should not go out with a missing part.

> **Golden Rule**
> 
> Never count a missing result as zero. Mark it missing and decide in code whether to wait or ask again or answer in part.

---

## 6. Aggregate a Quote in Python

This example builds a quote for 500 Bidriware vases from five agents. A naive aggregator adds every number it received. The code aggregator converts units and finds the missing insurance part. It asks again before adding the parts.

### 6.1 The Full Code

The code needs only Python 3.9 or newer. The exchange rate is a fixed figure for the example.

```python
USD_TO_INR = 84.0
MARGIN = 0.25
PIECES = 500
REQUIRED = ["making", "silver inlay", "packing", "shipping", "insurance"]

RESULTS = {
    "making": {"agent": "workshop agent", "value": 650, "unit": "INR"},
    "silver inlay": {"agent": "materials agent", "value": 420, "unit": "INR"},
    "packing": {"agent": "packing agent", "value": 60, "unit": "INR"},
    "shipping": {"agent": "freight agent", "value": 3.5, "unit": "USD"},
}
LATE = {"insurance": {"agent": "insurance agent", "value": 25, "unit": "INR"}}


def naive(results):
    total = sum(r["value"] for r in results.values())
    return total, round(total * (1 + MARGIN))


def to_inr(r):
    return r["value"] * USD_TO_INR if r["unit"] == "USD" else r["value"]


def aggregate(results):
    missing = [p for p in REQUIRED if p not in results]
    lines = [(p, to_inr(results[p]), results[p]) for p in REQUIRED if p in results]
    return lines, missing


def retry(missing):
    return {p: LATE[p] for p in missing if p in LATE}


cost, quote = naive(RESULTS)
print("== naive aggregator")
print(f"  adds every number it got: {cost:.1f} -> quote Rs {quote:,} a piece")
print()
print("== aggregator in code")
results = dict(RESULTS)
lines, missing = aggregate(results)
for part, inr, r in lines:
    shown = f"USD {r['value']} = Rs {inr:.0f}" if r["unit"] == "USD" else f"Rs {inr:.0f}"
    print(f"  {part:<13} {shown:<18} from {r['agent']}")
print(f"  missing      {', '.join(missing) or 'none'}")
if missing:
    print(f"  asking again for {', '.join(missing)}")
    results.update(retry(missing))
    lines, missing = aggregate(results)
    for part, inr, r in lines:
        if part in LATE:
            print(f"  {part:<13} Rs {inr:<15.0f} from {r['agent']}")
right_cost = sum(inr for _, inr, _ in lines)
right_quote = round(right_cost * (1 + MARGIN))
print(f"  cost Rs {right_cost:,.0f} -> quote Rs {right_quote:,} a piece")
print()
print(f"naive quote was Rs {right_quote - quote:,} a piece too low = Rs {(right_quote - quote) * PIECES:,} on {PIECES} vases")
```

### 6.2 What You Will See

Save the file as bidri_quote.py and run `python bidri_quote.py`.

```text
== naive aggregator
  adds every number it got: 1133.5 -> quote Rs 1,417 a piece

== aggregator in code
  making        Rs 650             from workshop agent
  silver inlay  Rs 420             from materials agent
  packing       Rs 60              from packing agent
  shipping      USD 3.5 = Rs 294   from freight agent
  missing      insurance
  asking again for insurance
  insurance     Rs 25              from insurance agent
  cost Rs 1,449 -> quote Rs 1,811 a piece

naive quote was Rs 394 a piece too low = Rs 197,000 on 500 vases
```

### 6.3 How the Code Works

1. **RESULTS and LATE.** Four results that arrived and one that comes only when asked again.
2. **naive.** Adds every value whatever its unit and ignores missing parts.
3. **to_inr.** Converts dollars to rupees.
4. **aggregate.** Converts each result and lists the required parts that are missing.
5. **retry.** Asks again for missing parts.

Look at the shipping line. USD 3.5 became Rs 294 and that one conversion changed the quote far more than any other part. Then look at the last line. The naive quote would have lost Rs 197,000 on the order. Python prints it in the international style and in Indian style that is Rs 1,97,000 or about Rs 1.97 lakh.

### 6.4 Try These Changes Yourself

1. Remove the insurance entry from LATE and make the aggregator hold the quote.
2. Add a duplicate packing result from another agent and make sure it counts once.
3. Change USD_TO_INR to 86 and see how the quote moves.

---

## 7. Common Mistakes

Aggregation mistakes hide behind correct inputs.

### 7.1 Mistakes Teams Make

- Letting a model add numbers from several agents.
- Combining results in different units.
- Counting an absent part as nothing or leaving it out silently.
- Counting the same fact twice when two agents report it.
- Losing track of where each part came from.
- Sending a price or promise built from partial results.

> **Golden Rule**
> 
> Convert every result to one unit before combining. A single unit mistake can outweigh every other figure.

---

## 8. Interview Questions

These questions check whether you can combine agent results safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does an aggregator do? | Joins the results of several agents into one answer. |
| What should happen before combining? | Convert units and check every required part is present. |
| How should missing results be handled? | Wait with a limit and ask again or answer in part and say so. |
| When should you vote? | When several agents did the same task. |
| Why keep source notes? | So each part of the answer can be traced to an agent. |
| What should a model do in aggregation? | Write the words around figures that code has computed. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Convert results to one unit and format first.
- Check that every required part arrived.
- Combine numbers in code and let a model write the words.
- Never treat a missing result as zero.
- Keep the source of every part.

### 9.2 What Comes Next

Sometimes agents give different answers to the same question. The next lesson **Managing Conflicting Responses** shows how to decide between them.

