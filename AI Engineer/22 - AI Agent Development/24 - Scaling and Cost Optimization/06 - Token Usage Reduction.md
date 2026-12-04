# Token Usage Reduction

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-token-usage-reduction

An agent task is not one model call. It is a loop of calls and each call reads everything that came before. A big tool result in step two is read again in step three and four and five. A long plan written by the model becomes input to every later step. One extra retry adds a whole new call on top of a long context. Tokens snowball through the run. **Token usage reduction** means finding where tokens go in a full task and cutting them at the source. You trim tool results to the fields the agent needs. The model gets a limit on how much it writes. Steps and retries get limits too. Then you measure tokens per task again.

![Measure tokens per step. Trim tool results to needed fields. Cap output length. Cap steps and retries. The result is the same booking for a fraction of the tokens](../images/aad-token-usage-reduction/overview.png)

*Cut tokens at their source.*

This lesson shows where tokens go in an agent run and why they grow step by step. It also covers the main ways to cut them. A Python example then counts tokens in a darshan booking agent before and after these changes.

---

## 1. Understanding Token Usage

These words describe how tokens add up in an agent.

- **Input tokens:** Tokens the model reads in a call.
- **Output tokens:** Tokens the model writes. They usually cost several times more.
- **Tokens per task:** The sum over every call in one full task.
- **Context growth:** Each step adding its results to what later steps read.
- **Max output tokens:** A limit on how much the model may write.
- **Step cap:** A limit on how many loop steps one task may take.

> 💡 **Think of It Like This**
> 
> Think of a volunteer at a booking desk in Pandharpur during the wari. A pilgrim asks for four places on Thursday morning. One volunteer reads out every slot of the day for both gates and then reads it all again after each question.
> 
> A better volunteer checks only morning slots with four places left. She reads out the best three and books one.
> 
> **Reading every slot is a full tool result. Reading it again is context growth. The best three is a trimmed result.**

---

## 2. A Real Story: The Wari Week Bill

Pandharpur is a pilgrim town in Solapur district of Maharashtra on the banks of the Chandrabhaga river. Lakhs of pilgrims walk there for Ashadhi Ekadashi.

### 2.1 The Setup

A temple trust committee in Pandharpur ran an agent that booked darshan slots for pilgrim groups. Trust officer Balasaheb Pawar set a budget for the model bill of the wari week. Developer Rutuja Gaikwad built the agent with a slot search tool and let the model plan and choose freely.

### 2.2 What Went Wrong

The slot tool returned every slot of the day for both gates with long notes. The model wrote long plans and often checked its choice three times. Each later step read the whole slot list and the plans again. A booking that needed a few hundred tokens used over seven thousand.

Halfway through the wari week the bill had crossed the full budget.

![The tool returned every slot for the day. Each later step re-read all of it. Extra retries added more steps. The wari week bill went far over budget](../images/aad-token-usage-reduction/snowball.png)

*Tokens snowball through the loop.*

### 2.3 Cutting at the Source

Rutuja measured tokens per step and cut them.

> 💡 **Step by Step**
> 
> - Tokens were logged for every step of a booking.
> - The slot tool returned only the best three slots that fit the group.
> - Long notes were dropped from tool results.
> - Plans and replies got a maximum output length.
> - The agent chose a slot once instead of checking three times.
> - The system prompt was cut to one line.

---

## 3. Where Tokens Go

Most tokens in an agent task come from a few places.

![Tokens in one task come from the system prompt and tool results and model output and extra loop steps](../images/aad-token-usage-reduction/where.png)

*Measure each source before cutting.*

| Source | Why It Grows | Fix |
|---|---|---|
| System prompt | Read on every call | Keep it short |
| Tool results | Raw data read by every later step | Return only needed fields |
| Model output | Long plans and replies | Set a maximum output length |
| Loop steps | Retries and checks | Set a step limit |
| Chat history | Every turn kept | Summarize old turns |

You do not have to guess these numbers. Every model response carries a usage field with the exact input and output tokens of that call. Log it with the task id and the step name. Adding the rows for one task id gives tokens per task and shows which step is the heavy one.

> **Golden Rule**
> 
> Trim tool results before they enter the context. A result added in step two is paid for again in every step that follows.

---

## 4. Cutting Output Tokens

Output tokens cost the most so small cuts save a lot.

- **Set max output tokens:** On every call. In the OpenAI Responses API the field is `max_output_tokens` and in Chat Completions it is `max_completion_tokens`. The Anthropic Messages API needs `max_tokens` on every request.
- **Ask for short formats:** A slot id instead of a paragraph.
- **Use structured output:** JSON fields instead of free prose for internal steps.
- **Limit hidden reasoning:** Reasoning models bill their thinking as output tokens even when you never see it. Use a low reasoning effort or a small thinking budget for simple steps like picking a slot.
- **Short final replies:** A pilgrim needs the slot time and the gate. Three paragraphs about the queue add tokens and nothing else.

A cap is a safety net and not a style guide. When the model hits the limit it simply stops in the middle of a sentence or a JSON object. The response then says it stopped because of length. Ask for short answers in the prompt as well and treat a length stop as an error to handle.

---

## 5. Cutting Steps

Every extra step re-reads the whole context.

- **Cap steps per task:** Stop and hand over after a set number.
- **Cap retries:** One check is usually enough.
- **Do simple work in code:** Filtering and sorting need no model.
- **Combine steps:** Plan and choose in one call when the task is simple.
- **Stop early:** End the loop as soon as the goal is met.

---

## 6. Token Reduction in Python

This example books darshan for four pilgrims on 16 July. The first version uses a long system prompt and a tool that returns every slot with notes. It writes long plans and checks its choice three times. The second version uses one line of instructions and a tool that returns the best three slots. Outputs are short and the agent chooses once. The code prints input and output tokens for each step and the cost per booking.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Tokens are estimated from words. Prices are made up figures in dollars per million tokens turned into rupees.

```python
import json

SLOTS = [
    {"slot": f"2026-07-{d:02d} {h:02d}:00", "gate": g, "left": (d * 7 + h * 3) % 40, "notes": "queue near the east gate with water and shade for elderly pilgrims"}
    for d in range(14, 18) for h in range(5, 22) for g in ("east", "north")
]


def tok(text):
    return max(1, int(len(text.split()) * 1.3))


def find_slots_full(day):
    return json.dumps([s for s in SLOTS if s["slot"].startswith(day)])


def find_slots_lean(day, want=4):
    rows = [s for s in SLOTS if s["slot"].startswith(day) and s["left"] >= want]
    rows = sorted(rows, key=lambda s: s["slot"])[:3]
    return "; ".join(f"{s['slot'][11:]} {s['gate']} {s['left']} left" for s in rows)


def run(name, lean):
    system = "Help pilgrims book darshan slots. " * (1 if lean else 12)
    question = "Book darshan for 4 people on 16 July in the morning"
    context = [system, question]
    steps = []
    plan_out = 40 if lean else 220
    steps.append(("plan", sum(tok(c) for c in context), plan_out))
    context.append("plan " * plan_out)
    result = find_slots_lean("2026-07-16") if lean else find_slots_full("2026-07-16")
    context.append(result)
    tries = 1 if lean else 3
    for i in range(tries):
        out = 30 if lean else 180
        steps.append((f"choose slot {i + 1}", sum(tok(c) for c in context), out))
        context.append("thinking " * out)
    out = 50 if lean else 350
    steps.append(("write reply", sum(tok(c) for c in context), out))
    print(name)
    print("  step             input  output")
    for label, i, o in steps:
        print(f"  {label:<15} {i:>6}  {o:>6}")
    total_in = sum(i for _, i, _ in steps)
    total_out = sum(o for _, _, o in steps)
    cost = (total_in * 3 + total_out * 15) / 1_000_000 * 85
    print(f"  total input {total_in}  output {total_out}  cost per booking Rs {cost:.2f}")
    print(f"  tool result sent  {tok(result)} tokens")
    print()
    return cost


def main():
    a = run("Before", lean=False)
    b = run("After", lean=True)
    bookings = 50_000
    print(f"For {bookings:,} bookings in the wari week: Rs {a * bookings:,.0f} before and Rs {b * bookings:,.0f} after")


main()
```

### 6.2 What You Will See

Save the file as token_reduction.py and run `python token_reduction.py`.

```text
Before
  step             input  output
  plan                92     220
  choose slot 1     1262     180
  choose slot 2     1496     180
  choose slot 3     1730     180
  write reply       1964     350
  total input 6544  output 1110  cost per booking Rs 3.08
  tool result sent  884 tokens

After
  step             input  output
  plan                20      40
  choose slot 1       87      30
  write reply        126      50
  total input 233  output 120  cost per booking Rs 0.21
  tool result sent  15 tokens

For 50,000 bookings in the wari week: Rs 154,199 before and Rs 10,621 after
```

### 6.3 How the Code Works

1. **SLOTS.** Every darshan slot for four days at two gates with notes.
2. **find_slots_full.** Returns every slot of the day as JSON.
3. **find_slots_lean.** Filters by places left and returns the best three in one line.
4. **run.** Adds each step's output and results to the context and counts tokens.
5. **main.** Compares cost per booking and for a whole wari week.

Look at the before run. Input grew from 92 tokens at the plan to almost 2000 at the reply because every step re-read the slot list. The tool result alone was 884 tokens. After the changes the same booking used 233 input tokens and 120 output tokens. Over fifty thousand bookings the cost fell from about Rs 1.5 lakh to about Rs 10600.

### 6.4 Try These Changes Yourself

1. Keep the full tool result but cut the retries and see how much is saved.
2. Keep three retries with the lean tool and compare.
3. Print the share of tokens that came from the tool result.

---

## 7. Common Mistakes

These mistakes make tokens grow without anyone seeing.

### 7.1 Mistakes Teams Make

- Returning raw API responses to the model.
- No limit on output length.
- No limit on steps or retries.
- Using the model to filter data that code could filter.
- Measuring tokens per call but not per task.
- Cutting prompt words while ignoring tool results.

> **Golden Rule**
> 
> Measure tokens per finished task and not per call. Loops and retries hide inside per call numbers.

---

## 8. Interview Questions

These questions check whether you can reduce token usage.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why do tokens grow in agent loops? | Each step re-reads earlier results. |
| Which tokens usually cost more? | Output tokens. |
| How do you trim tool results? | Return only the fields and rows needed. |
| Why cap steps? | Each extra step re-reads the whole context. |
| What should code do instead of the model? | Filtering and sorting and counting. |
| What should you measure? | Tokens per finished task. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Tokens snowball through agent loops.
- Trim tool results first.
- Cap output and steps and retries.
- Let code do simple data work.
- Measure tokens per task.

### 9.2 What Comes Next

The cheapest call is one you never make. The next lesson **Response Caching** covers reusing answers to repeated questions.

