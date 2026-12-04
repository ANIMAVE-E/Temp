# Context Window Management

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-context-window-management

Every model can read only a fixed amount of text in one call. That limit is its context window. System rules and memories and documents and tool results and chat history all compete for the same space. The reply has to fit in it too. When an agent simply joins everything and lets the overflow fall off the edge it loses whatever happens to be at the edge. Often that is the most important part. Context window management means deciding on purpose what goes in and in what order and what gets cut first.

![System rules and buyer facts and the question are never cut. Catalogue sections and lab summaries and recent messages trimmed oldest first also go into the context window. Room is kept for the reply](../images/aad-context-window-management/overview.png)

*The rules and the question are never cut. Everything else is chosen and trimmed to fit with room left for the reply.*

This lesson shows how to plan a token budget and fill it by priority. You will learn how to shrink documents and history without losing what matters. You will also see where in the context each part should sit. **Agent State and Context** introduced the idea of a context budget. Here you will apply it to a real agent with large documents. At the end you will compare a naive builder with a budgeted one in Python.

---

## 1. Understanding the Context Window

These words describe how the limited space is shared.

- **Context window:** The most tokens a model can handle in one call. Input and reply together. Many APIs also cap the reply on its own through a max tokens setting.
- **Token:** The unit models count text in. A short English word is often one token and a long one may be two or three. Numbers and codes such as DJ-121 and text in Indian scripts often take more tokens than you expect.
- **Reply reserve:** Space kept free for the answer. If the input fills the window the reply is cut short.
- **Budget:** A plan for how many tokens each part of the context may use.
- **Priority:** The order in which parts are kept when space runs short.
- **Lost in the middle:** Models tend to use the start and end of a long context better than the middle. The 2023 research paper Lost in the Middle by Liu and others measured this on question answering tasks.

> 💡 **Think of It Like This**
> 
> Think of a trekker in Darjeeling packing for a day on the Sandakphu trail with a 12 kg limit. Water and the first aid kit go in first because they are never left behind. Then the rain jacket and the snacks for today's route go in. The extra books and the second pair of shoes stay at the hotel.
> 
> A sensible trekker also leaves a little space empty. They will pick up things on the way and must have room for them.
> 
> **The 12 kg limit is the context window. Water and first aid are the must keep parts. Choosing what today's route needs is filling by priority. The empty space is the reply reserve.**

---

## 2. A Real Story: The Bid Below the Reserve

Darjeeling tea is sold in small lots with detailed catalogues and lab reports. Buyers often compare several lots before they bid.

### 2.1 The Setup

A tea estate group in Darjeeling runs a sales agent for its buyers. To keep costs low the team used a model with a window of 32,000 tokens. The agent had three full catalogues of 8,000 tokens each and three lab reports of 4,000 tokens each. It also held thirty earlier chat messages. A buyer in Kolkata asked the agent to compare three lots and suggest a bid for each.

### 2.2 What Went Wrong

The agent joined everything into one long text and cut the oldest part to fit the window. The system rules sat at the very start and were cut first. One of them said never quote below the reserve price. The buyer facts and the whole chat history went next. With the input filling all 32,000 tokens there was no room for the reply. The agent suggested Rs 1,850 a kg for a lot whose reserve was Rs 2,400 and stopped in the middle of a sentence. Sales manager Pemba Sherpa caught it before the auction.

![A sales chat. A buyer in Kolkata asks to compare three lots and suggest bids. The agent suggests Rs 1,850 a kg for DJ-121 and its reply stops mid sentence. Alerts say the reserve for DJ-121 is Rs 2,400 and the rule never quote below the reserve price had been cut from the context](../images/aad-context-window-management/bid-chat.png)

*The rule was cut because it sat at the start. The reply was cut because no room was left.*

### 2.3 A Budget With Priorities

The team replaced the naive join with a builder that plans the space before filling it.

> 💡 **Step by Step**
> 
> - Keep 2,000 tokens free for the reply. The input budget is now 30,000.
> - Add the parts that are never cut. Rules and the buyer's facts and the question come to 1,580 tokens.
> - Add only the catalogue sections for the three lots. That is 1,800 tokens instead of 24,000.
> - Add a short summary of each lab report. That is 750 tokens instead of 12,000.
> - Give chat history a share of 6,000 tokens and keep the most recent twenty messages.
> - Place the rules first and the question last. The input is about 10,000 tokens and the reply has plenty of room.

---

## 3. Planning a Budget

A budget gives each part a priority and a share and a way to shrink when space is short.

| Part | Priority | Typical Share | How It Shrinks |
|---|---|---|---|
| System rules | Never cut | Fixed | Keep rules short when you write them |
| The question | Never cut | Small | Never shrinks |
| Pinned facts and user memory | High | Small | Keep only memories tagged for this task |
| Documents | Medium | Up to a third | Send relevant sections instead of whole files |
| Tool results | Medium | Up to a fifth | Send key facts and keep the raw result outside |
| Chat history | Low | Up to a fifth | Drop the oldest messages first |
| Reply reserve | Never cut | Set by the longest expected reply | Never shrinks |

Shares are limits and not targets. A short question may use a tenth of the window and that is fine. Smaller contexts are cheaper and faster and often give better answers.

> **Golden Rule**
> 
> Reserve room for the reply before anything else goes in. A full window leaves the model no space to answer.

---

## 4. Shrinking Without Losing What Matters

Most large parts can shrink a long way before any useful detail is lost.

- **Sections instead of documents:** Search the catalogue and send only the part about the lots in the question.
- **Summaries instead of raw results:** A lab report becomes moisture and grade and taste notes. Keep the full report a tool call away.
- **Recent history with pins:** Drop old messages first but keep pinned rules as **Conversation Memory** showed.
- **Fewer memories:** Send only the top few memories for this task as **Memory Storage and Retrieval** showed.
- **Never cut blindly:** Cutting from the front or the back removes whatever sits there. Decide part by part instead.

---

## 5. Where Things Go in the Context

Position matters as well as size. Models tend to follow the start and the end of a long context most closely.

![The context starts with rules and buyer facts. The middle holds labelled documents and summaries. Recent messages come next and the question is at the end](../images/aad-context-window-management/order.png)

*Rules at the start and the question at the end. Documents sit in the middle with clear labels.*

- **Rules at the start:** They set how everything after them should be read.
- **Labels on every document:** Each section starts with its name such as catalogue for DJ-121.
- **The question at the end:** It is the last thing the model reads before it answers.
- **Repeat a vital rule near the end:** For long contexts a one line reminder such as never quote below reserve helps.
- **Stable parts first:** OpenAI and Anthropic and other providers can cache a repeated prefix. Keeping rules and fixed facts at the start in the same order makes repeat calls cheaper and faster.

> **Golden Rule**
> 
> Put the rules at the start and the question at the end. Never let the builder place either where it can be cut.

---

## 6. Measuring Tokens

You cannot manage what you do not measure. Count tokens for each part before every call.

- **Use the model's own counter:** Word counts are only a rough guide. Use `tiktoken` for OpenAI models and the `count_tokens` method in the Anthropic SDK for Claude models. For open models load the model's own tokenizer from Hugging Face.
- **Log each part's size:** Record how many tokens the rules and documents and history used in every call.
- **Alert on growth:** A part that keeps growing such as history in a long chat needs a limit before it hits the window.

Here is a quick check with `tiktoken`. Notice how the codes and prices use far more tokens than words.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")

parts = {
    "rule": "Never quote below the reserve price.",
    "fact": "DJ-121 reserve is Rs 2,400 a kg.",
    "question": "Compare DJ-114, DJ-121 and DJ-130 and suggest a bid for each.",
}

for name, text in parts.items():
    print(f"{name:9} {len(text.split()):3} words {len(enc.encode(text)):3} tokens")

```

```text
rule        6 words   7 tokens
fact        7 words  13 tokens
question   11 words  19 tokens
```

---

## 7. Build a Budgeted Context in Python

This example builds the context for the Darjeeling question twice. The first builder joins everything and cuts from the front. The second plans a budget and fills it by priority.

### 7.1 The Full Code

```python
LIMIT = 32000
REPLY_RESERVE = 2000
HISTORY_SHARE = 6000

SYSTEM = ("system rules", 1200)
BUYER_FACTS = ("buyer facts", 300)
QUESTION = ("buyer question", 80)
HISTORY = [(f"message {i}", 300) for i in range(1, 31)]
CATALOGUES = [(f"full catalogue for {lot}", 8000) for lot in ("DJ-114", "DJ-121", "DJ-130")]
SECTIONS = [(f"catalogue section for {lot}", 600) for lot in ("DJ-114", "DJ-121", "DJ-130")]
LAB_REPORTS = [(f"full lab report for {lot}", 4000) for lot in ("DJ-114", "DJ-121", "DJ-130")]
LAB_SUMMARIES = [(f"lab summary for {lot}", 250) for lot in ("DJ-114", "DJ-121", "DJ-130")]


def size(parts):
    return sum(n for _, n in parts)


def join_and_cut():
    parts = [SYSTEM, BUYER_FACTS] + HISTORY + CATALOGUES + LAB_REPORTS + [QUESTION]
    cut = []
    while size(parts) > LIMIT:
        name, n = parts[0]
        over = size(parts) - LIMIT
        if n <= over:
            cut.append(f"{name} ({n})")
            parts.pop(0)
        else:
            parts[0] = (f"end of {name}", n - over)
            cut.append(f"start of {name} ({over})")
    return parts, cut


def budgeted():
    budget = LIMIT - REPLY_RESERVE
    must = [SYSTEM, BUYER_FACTS, QUESTION]
    picked = [SYSTEM, BUYER_FACTS] + SECTIONS + LAB_SUMMARIES
    room = min(HISTORY_SHARE, budget - size(picked) - size([QUESTION]))
    recent = []
    for msg in reversed(HISTORY):
        if size(recent) + msg[1] > room:
            break
        recent.insert(0, msg)
    layout = picked + recent + [QUESTION]
    left_out = len(HISTORY) - len(recent)
    return layout, must, left_out


parts, cut = join_and_cut()
names = [p[0] for p in parts]
print(f"Builder A joins everything and cuts the oldest text to fit {LIMIT} tokens")
print(f"  input {size(parts)} tokens  room left for the reply {LIMIT - size(parts)}")
print(f"  cut from the front: {cut[0]} and {cut[1]} and all {len(cut) - 3} history messages")
print(f"  and the {cut[-1]}")
print(f"  system rules with never quote below the reserve price still in context: {'yes' if SYSTEM[0] in names else 'no'}")
print(f"  question still in context: {'yes' if QUESTION[0] in names else 'no'}")
print()
layout, must, left_out = budgeted()
print(f"Builder B plans a budget and fills it by priority")
print(f"  reply reserve {REPLY_RESERVE} tokens so input budget is {LIMIT - REPLY_RESERVE}")
print(f"  must keep: {', '.join(f'{n} ({t})' for n, t in must)}")
print(f"  relevant catalogue sections instead of full catalogues: {size(SECTIONS)} instead of {size(CATALOGUES)}")
print(f"  lab summaries instead of full reports: {size(LAB_SUMMARIES)} instead of {size(LAB_REPORTS)}")
print(f"  chat history: last {len(HISTORY) - left_out} of {len(HISTORY)} messages within a {HISTORY_SHARE} token share")
print(f"  input {size(layout)} tokens  room left for the reply {LIMIT - size(layout)}")
order = ["system rules", "buyer facts", "catalogue sections", "lab summaries", f"last {len(HISTORY) - left_out} messages", "question"]
print(f"  order: {' then '.join(order)}")
```

### 7.2 What You Will See

Save the file as `context_budget.py` and run `python context_budget.py`.

```text
Builder A joins everything and cuts the oldest text to fit 32000 tokens
  input 32000 tokens  room left for the reply 0
  cut from the front: system rules (1200) and buyer facts (300) and all 30 history messages
  and the start of full catalogue for DJ-114 (4080)
  system rules with never quote below the reserve price still in context: no
  question still in context: yes

Builder B plans a budget and fills it by priority
  reply reserve 2000 tokens so input budget is 30000
  must keep: system rules (1200), buyer facts (300), buyer question (80)
  relevant catalogue sections instead of full catalogues: 1800 instead of 24000
  lab summaries instead of full reports: 750 instead of 12000
  chat history: last 20 of 30 messages within a 6000 token share
  input 10130 tokens  room left for the reply 21870
  order: system rules then buyer facts then catalogue sections then lab summaries then last 20 messages then question
```

### 7.3 How the Code Works

1. **The parts.** Each part is a name and a token count. Rules and facts and the question and history and documents and summaries.
2. **join_and_cut.** Joins every part and removes text from the front until the total fits the window.
3. **budgeted.** Keeps the reply reserve and the must keep parts. It uses sections and summaries and adds recent messages up to a share.
4. **The prints.** Show what each builder kept and cut and how much room is left for the reply.

### 7.4 Try These Changes Yourself

1. Set `LIMIT` to 8000 and see how many messages the budgeted builder can still keep.
2. Raise `HISTORY_SHARE` to 9000 and check that the reply reserve is still respected.
3. Make the budgeted builder use full lab reports and see how close it gets to the limit.

---

## 8. Common Mistakes

Context problems are often invisible until a rule goes missing or a reply stops halfway.

### 8.1 Mistakes Teams Make

- Joining everything and letting the overflow fall off one end.
- Leaving no room for the reply.
- Sending whole documents when one section answers the question.
- Keeping raw tool results in the context in full.
- Placing the question in the middle of a long context.
- Counting words instead of tokens.

> **Golden Rule**
> 
> Test the agent with the largest documents and the longest chat it will ever see. The rules and the question must still be in the context.

---

## 9. Interview Questions

These questions check whether you can make an agent work inside a fixed context window.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a context window? | The most tokens a model can handle in one call including its reply. |
| Why keep a reply reserve? | If the input fills the window the reply is cut short. |
| Which parts must never be cut? | System rules and the question and the reply reserve. |
| How do you shrink large documents? | Send relevant sections and summaries and keep the full text a tool call away. |
| Where should the question go? | At the end. Models follow the start and end of long contexts best. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Plan the budget before filling the context.
- Reserve room for the reply first.
- Never cut the rules or the question.
- Shrink documents and tool results and history before they compete.
- Rules go at the start and the question at the end.

### 10.2 What Comes Next

Long chats eventually outgrow any history share. The next lesson **Conversation Summarization** shows how to compress older turns without losing the details that matter.

