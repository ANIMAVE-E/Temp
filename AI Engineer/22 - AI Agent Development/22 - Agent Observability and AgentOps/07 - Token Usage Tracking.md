# Token Usage Tracking

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-token-usage-tracking

Models charge and limit by tokens. Each call has input tokens for everything sent to the model and output tokens for the reply. In an agent the input is far larger than the question. It holds the system prompt and tool descriptions and chat history and tool results. These parts grow quietly. One change can double the tokens per call without anyone noticing until a limit is hit or a bill arrives. **Token usage tracking** records the input and output tokens of every model call with the user and feature and step that made it. Teams can then see where tokens go and how usage grows over a chat. They also learn which users and features use the most.

![Every model call records tokens sent and received. Usage is grouped by user and feature and turn. Growth and heavy users are spotted. The agent stays inside the daily limit](../images/aad-token-usage-tracking/overview.png)

*Know where every token goes.*

This lesson covers what to record about tokens and which views help most. It also covers the usual causes of token growth. A Python example then tracks a school tutoring agent whose chat history grows without limit.

---

## 1. Understanding Token Usage

These words describe how model usage is counted.

- **Token:** A small piece of text that models read and write and bill by.
- **Input tokens:** Everything sent to the model in one call.
- **Output tokens:** The tokens the model writes in its reply.
- **Cached tokens:** Input tokens served from a prompt cache at a lower price.
- **Context window:** The largest number of tokens a model can take in one call.
- **Rate limit:** A cap on tokens or calls per minute or per day.

> 💡 **Think of It Like This**
> 
> Think of a photocopy shop near a school in Teliamura that charges per page. A student brings notes to copy and the shop adds every earlier page of the notebook each time.
> 
> By the end of term each visit costs ten times more and the student has no idea why. A clear bill listing pages per visit shows the problem at once.
> 
> **Pages are tokens. Copying the whole notebook each time is an untrimmed chat history. That itemised bill is token usage tracking.**

---

## 2. A Real Story: Out of Tokens by Afternoon

Teliamura is a town in Khowai district of Tripura on the highway between Agartala and Assam. Many students from nearby villages study in its schools.

### 2.1 The Setup

An education trust in Teliamura ran a tutoring agent for class ten students. It answered questions in maths and science through a chat app. Trust secretary Anjali Debbarma wanted students to get help after school hours. Developer Pritam Saha bought a plan with a daily token limit and sent the whole chat as history on every turn.

### 2.2 What Went Wrong

Students had long chats during exam weeks. Every new turn carried every earlier turn so input tokens kept growing. The daily limit ran out by mid afternoon. Students who studied in the evening got an error.

Pritam only knew the total for the day. He could not see which part of each call was growing.

![The chat history was never trimmed. Each turn sent more tokens. The daily limit was hit by afternoon. Evening students got no help](../images/aad-token-usage-tracking/quota.png)

*Usage grew one turn at a time.*

### 2.3 Counting Every Call

Pritam began to record tokens for every call.

> 💡 **Step by Step**
> 
> - Each call saved its token counts with the student and turn number.
> - A report showed the mean prompt size at each turn.
> - Input tokens grew in a straight line with each turn.
> - The history was cut to the last four exchanges.
> - Input tokens stopped growing after turn five.
> - A warning was set at eighty percent of the daily limit.

---

## 3. Where Input Tokens Come From

Input tokens are made of several parts and each can grow.

![Tokens in one call come from the system prompt and chat history and the user question and the model reply](../images/aad-token-usage-tracking/parts.png)

*History is the part most likely to grow.*

| Part | Typical Cause of Growth |
|---|---|
| System prompt | New rules added over time |
| Tool descriptions | More tools registered |
| Chat history | No trimming or summary |
| Tool results | Whole documents pasted in |
| Retrieved text | Too many chunks per question |

> **Golden Rule**
> 
> Record both token counts on every call with the user and feature and step. A daily total tells you that usage grew but not where.

### 3.1 Reading Exact Counts From the Provider

Do not count tokens yourself in production. Every model response carries a usage object with the exact numbers the provider bills. The field names differ between providers and that causes real bugs. In the OpenAI Responses API `input_tokens` already includes cached tokens and `output_tokens` already includes hidden reasoning tokens. The breakdown sits in `input_tokens_details.cached_tokens` and `output_tokens_details.reasoning_tokens`. The older Chat Completions API calls them `prompt_tokens` and `completion_tokens`. In the Anthropic Messages API `input_tokens` counts only the uncached part. Cache reads and cache writes come separately as `cache_read_input_tokens` and `cache_creation_input_tokens`.

A small function can turn both shapes into one record so your reports compare like with like. Here simple stand in objects replace real responses so the code runs offline.

```python
from types import SimpleNamespace as NS


def usage_record(provider, usage):
    if provider == "openai":
        cached = getattr(usage.input_tokens_details, "cached_tokens", 0) or 0
        reasoning = getattr(usage.output_tokens_details, "reasoning_tokens", 0) or 0
        return {"input": usage.input_tokens, "cached": cached,
                "output": usage.output_tokens, "reasoning": reasoning}
    cached = getattr(usage, "cache_read_input_tokens", 0) or 0
    written = getattr(usage, "cache_creation_input_tokens", 0) or 0
    return {"input": usage.input_tokens + cached + written, "cached": cached,
            "output": usage.output_tokens, "reasoning": None}


openai_usage = NS(input_tokens=2400, output_tokens=350,
                  input_tokens_details=NS(cached_tokens=1800),
                  output_tokens_details=NS(reasoning_tokens=120))
anthropic_usage = NS(input_tokens=600, cache_read_input_tokens=1800,
                     cache_creation_input_tokens=0, output_tokens=350)

print("openai   ", usage_record("openai", openai_usage))
print("anthropic", usage_record("anthropic", anthropic_usage))
```

```text
openai    {'input': 2400, 'cached': 1800, 'output': 350, 'reasoning': 120}
anthropic {'input': 2400, 'cached': 1800, 'output': 350, 'reasoning': None}
```

Both calls sent 2,400 input tokens of which 1,800 came from the cache. If you had stored the raw Anthropic `input_tokens` value of 600 your dashboard would show a quarter of the real prompt size. Reasoning tokens matter too. They never appear in the reply text yet they are billed as output and count towards rate limits.

---

## 4. Useful Views of Token Data

The same records answer different questions when grouped in different ways.

- **By turn:** Shows growth within a chat.
- **By feature:** Shows which part of the product uses most.
- **By user:** Finds heavy users and abuse.
- **By prompt version:** Shows the effect of a prompt change.
- **By day:** Shows trends against the limit.

---

## 5. Keeping Usage in Check

Tracking points to the fixes.

| Problem Found | Common Fix |
|---|---|
| History grows each turn | Keep the last few turns or a summary |
| Large tool results | Send only the needed fields |
| One user uses far more | Per user daily caps |
| Same long prompt every call | Prompt caching |
| Near the daily limit | Warn early and slow down extras |

---

## 6. Track Tokens in Python

This example simulates one day of a tutoring agent with sixty students. Each chat has six to twenty turns. In the first day every turn sends the whole chat history. In the second only the four most recent exchanges are sent. Both days use the same seed so the questions and replies match. The script prints totals and limit use and prompt size per turn and the top students.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Tokens are estimated from word counts at about 1.3 tokens per English word so the example runs without any API. In production use the exact counts from each response as shown in section 3.1.

```python
import random
from collections import defaultdict

RNG = random.Random(8)
SYSTEM = 900
DAILY_LIMIT = 1_500_000


def words_to_tokens(n_words):
    return round(n_words * 1.3)


def chat(student, turns, bug, usage):
    history = []
    for turn in range(1, turns + 1):
        question = words_to_tokens(RNG.randint(15, 40))
        if bug:
            context = sum(history)
        else:
            context = sum(history[-4:])
        input_tokens = SYSTEM + context + question
        output_tokens = words_to_tokens(RNG.randint(80, 160))
        usage.append({"student": student, "turn": turn,
                      "input": input_tokens, "output": output_tokens})
        history.append(question + output_tokens)


def run_day(bug):
    RNG.seed(8)
    usage = []
    for i in range(60):
        chat(f"S{i:02d}", RNG.randint(6, 20), bug, usage)
    return usage


def summarise(usage, title):
    total_in = sum(u["input"] for u in usage)
    total_out = sum(u["output"] for u in usage)
    print(title)
    print(f"  calls {len(usage)}  input {total_in:,}  output {total_out:,}  total {total_in + total_out:,}")
    print(f"  daily limit used {(total_in + total_out) / DAILY_LIMIT:.0%}")
    by_turn = defaultdict(list)
    for u in usage:
        by_turn[u["turn"]].append(u["input"])
    line = "  ".join(f"t{t}:{sum(v) // len(v):,}" for t, v in sorted(by_turn.items()) if t in (1, 5, 10, 15, 20))
    print(f"  average input tokens by turn  {line}")
    per_student = defaultdict(int)
    for u in usage:
        per_student[u["student"]] += u["input"] + u["output"]
    top = sorted(per_student.items(), key=lambda kv: -kv[1])[:3]
    print("  top students", ", ".join(f"{s} {t:,}" for s, t in top))


def main():
    summarise(run_day(bug=True), "History bug: every turn resends the whole chat")
    print()
    summarise(run_day(bug=False), "Fixed: only the last four exchanges are sent")


main()
```

### 6.2 What You Will See

Save the file as token_tracking.py and run `python token_tracking.py`.

```text
History bug: every turn resends the whole chat
  calls 766  input 1,695,346  output 118,707  total 1,814,053
  daily limit used 121%
  average input tokens by turn  t1:935  t5:1,693  t10:2,643  t15:3,606  t20:4,614
  top students S29 61,699, S19 58,541, S07 58,511

Fixed: only the last four exchanges are sent
  calls 766  input 1,186,510  output 118,707  total 1,305,217
  daily limit used 87%
  average input tokens by turn  t1:935  t5:1,693  t10:1,699  t15:1,710  t20:1,708
  top students S29 36,507, S19 35,402, S07 35,363
```

### 6.3 How the Code Works

1. **chat.** Runs one chat and records both counts for each turn.
2. **bug.** Decides whether the full history or a short tail of it is sent.
3. **run_day.** Runs sixty chats with the same seed each time.
4. **summarise.** Prints totals and limit use and tokens by turn and top students.
5. **DAILY_LIMIT.** The plan limit used to work out the share used.

Look at average input tokens by turn. With the bug they rise from 935 at turn one to 4,614 at turn twenty. With trimming they settle near 1,700 after turn five. The day with the bug used 121 percent of the limit. The fixed day used 87 percent with the same questions and replies.

### 6.4 Try These Changes Yourself

1. Keep only the last two exchanges and compare.
2. Add a per student cap and count students who hit it.
3. Print a warning the moment usage passes eighty percent.

---

## 7. Common Mistakes

These mistakes let token use grow unseen.

### 7.1 Mistakes Teams Make

- Looking only at the monthly bill.
- Not splitting tokens sent from tokens received.
- Sending the full chat every turn.
- Pasting whole tool results into the prompt.
- No link between tokens and users or features.
- No warning before the limit.

> **Golden Rule**
> 
> Watch input tokens by turn in long chats. Steady growth per turn is the clearest sign of a history that is never trimmed.

---

## 8. Interview Questions

These questions check whether you understand token tracking.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are input tokens? | Everything sent to the model in a call. |
| Why record tokens per call? | To see where usage comes from. |
| What makes input grow in chats? | History that is never trimmed. |
| How do you find heavy users? | Group token records by user. |
| What lowers the cost of a repeated prompt? | Prompt caching. |
| Why warn before the limit? | To act before users see errors. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Record input and output tokens on every call.
- Tag each record with user and feature and step.
- Watch growth by turn.
- Trim history and tool results.
- Warn before limits.

### 9.2 What Comes Next

Tokens turn into money. The next lesson **Cost Monitoring** covers tracking what an agent costs to run.

