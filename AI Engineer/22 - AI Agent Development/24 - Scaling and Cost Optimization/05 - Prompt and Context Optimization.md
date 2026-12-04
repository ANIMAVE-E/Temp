# Prompt and Context Optimization

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-prompt-and-context-optimization

Every call to a model sends a prompt. In an agent that prompt holds instructions and tool descriptions and facts and the chat so far. Each part grows quietly over time. Someone adds a rule to the instructions. Someone adds ten new tools. The whole policy book goes in to be safe. The chat history keeps every turn. Soon each call carries thousands of tokens and most of them have nothing to do with the question. You pay for every token and the model takes longer to read them. Long prompts can even hurt quality because the important fact gets lost in the middle. **Prompt and context optimization** means sending only what the current step needs.

![Use short clear instructions. Send only the tools this task needs and only the facts that answer it. Keep a summary plus recent turns. The result is fewer tokens and the same answer](../images/aad-prompt-and-context-optimization/overview.png)

*Send what the step needs and nothing more.*

This lesson goes through each part of a prompt and how to trim it. It also covers how to check that trimming did not hurt answers. A Python example then builds a dairy union prompt two ways and compares tokens and cost and coverage.

---

## 1. Understanding Context Optimization

These words describe what goes into a prompt.

- **Context:** Everything the model reads in one call.
- **Context window:** The most tokens a model can read at once.
- **Prompt bloat:** Text in the prompt that does not help the current step.
- **Retrieval:** Finding only the relevant facts for a question.
- **History summary:** A short note that replaces old chat turns.
- **Tool selection:** Describing only the tools a step may use.

> 💡 **Think of It Like This**
> 
> Think of a member walking into the dairy union office in Baramati with a question about his payment. The clerk does not read him the full rule book and every form the office has ever printed.
> 
> She opens his payment page and the fat bonus rule and answers. If he visited last month she checks a one line note about that visit.
> 
> **The rule book is prompt bloat. His payment page and the bonus rule are retrieved facts. A one line note is the history summary.**

---

## 2. A Real Story: The Whole Rule Book

Baramati is a town in Pune district of Maharashtra. It is known for sugar factories and a large milk cooperative and farm research.

### 2.1 The Setup

A dairy union in Baramati ran an agent that answered members about payments and rates and cattle feed and loans. Manager Dattatray Jagtap wanted members to get answers on chat. Developer Shraddha Kale started with a short prompt. Over a year the prompt grew with every request from staff.

### 2.2 What Went Wrong

By the second year each call sent the full policy book and forty tool descriptions and every past chat turn. A simple payment question carried thousands of tokens. Replies were slow and the bill had grown many times over.

Worse the agent sometimes missed the fat bonus rule that explained a lower payment. That rule sat deep in the middle of a huge prompt.

![Every rule and tool and chat turn was sent. The prompt grew to thousands of tokens. Replies were slow and the bill was big. Answers missed the one fact that mattered](../images/aad-prompt-and-context-optimization/bloat.png)

*More context made answers worse.*

### 2.3 Trimming Each Part

Shraddha cut the prompt part by part.

> 💡 **Step by Step**
> 
> - Instructions were rewritten in three short sentences.
> - Only tools for the question type were described.
> - Only the policy sections matching the question were included.
> - Old chat turns became a one line summary.
> - Only the last two turns were kept in full.
> - Answers on a test set were checked before and after.

---

## 3. The Parts of a Prompt

Each part can be trimmed in its own way.

![One prompt is built from instructions and tool descriptions and retrieved facts and chat history](../images/aad-prompt-and-context-optimization/parts.png)

*Trim each part separately.*

| Part | Common Bloat | Fix |
|---|---|---|
| Instructions | Repeated and polite filler | Short direct rules |
| Tools | Every tool every time | Tools for this step only |
| Facts | Whole documents | Top few relevant chunks |
| History | Every past turn | Summary plus last few turns |
| Examples | Many long examples | One or two short ones |

> **Golden Rule**
> 
> Put the most important facts near the start or the end of the prompt. Models often pay less attention to text buried in the middle of a long context. Researchers named this the lost in the middle effect in a 2023 paper.

---

## 4. Writing Lean Instructions

Short instructions often work better than long ones.

- **Say each rule once:** Repeating a rule does not make it stronger.
- **Drop filler:** Words like helpful and friendly add little.
- **Be specific:** Use only the given facts is better than be accurate.
- **Give the fallback:** What to do when unsure.
- **Keep stable text first:** Put the instructions and tool list that never change before the parts that change on every call. The Prompt Caching lesson later in this module shows why this saves money.

---

## 5. Checking That Trimming Is Safe

Cutting context can remove something the model needed.

- **Use a test set:** Real questions with known good answers.
- **Compare before and after:** Quality must not drop.
- **Check coverage:** The facts needed for each answer must be in the prompt.
- **Watch new failures:** Count replies like "I do not know" before and after trimming. A rise means a needed fact was cut.
- **Measure tokens:** Track average tokens per call over time.

---

## 6. Context Optimization in Python

This example builds a prompt for one question about a lower October payment. The naive prompt holds a long repeated instruction and all 40 policy sections and 42 tool descriptions and 30 past turns. The optimized prompt holds three short instructions and two tools and the matching policy sections. It also keeps a one line summary and the last two turns. The code counts tokens and cost for 3000 calls a day. It also checks that the facts needed for the answer are still present.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Tokens are estimated as 1.3 per word. The price is a made up figure per million tokens.

```python
SYSTEM_LONG = " ".join(["You are a helpful polite friendly assistant for the dairy union and you must always be helpful."] * 25)
SYSTEM_SHORT = "You answer members of the dairy union. Use only the given facts. If unsure say so and offer the office number."

POLICY = {
    f"section {i}": f"Rule {i} about {topic} for members of the union with details and dates and exceptions."
    for i, topic in enumerate(
        ["milk rates", "fat bonus", "cattle feed", "vet visits", "loans", "insurance", "payments", "holidays"] * 5, 1
    )
}

TOOLS = {f"tool_{i}": f"tool_{i}(member_id, date, amount, note) does task number {i} for the union office staff" for i in range(1, 41)}
TOOLS["get_payment"] = "get_payment(member_id, month) returns milk payment for a month"
TOOLS["get_rate"] = "get_rate(fat, snf) returns price per litre"

HISTORY = [f"turn {i}: member asked about something and the agent replied with a long answer about it" for i in range(1, 31)]

QUESTION = "Why is my October payment lower than September?"
NEEDED = {"payments", "fat bonus"}


def tokens(text):
    return int(len(text.split()) * 1.3)


def naive():
    parts = [SYSTEM_LONG, *POLICY.values(), *TOOLS.values(), *HISTORY, QUESTION]
    return "\n".join(parts)


def relevant_sections(question, k=4):
    words = {"payment": "payments", "lower": "fat bonus", "rate": "milk rates"}
    topics = {t for w, t in words.items() if w in question.lower()}
    hits = [text for text in POLICY.values() if any(t in text for t in topics)]
    return hits[:k]


def optimized():
    summary = "Summary of earlier chat: member asked about loans and a vet visit. Both resolved."
    tools = [TOOLS["get_payment"], TOOLS["get_rate"]]
    parts = [SYSTEM_SHORT, *tools, *relevant_sections(QUESTION), summary, *HISTORY[-2:], QUESTION]
    return "\n".join(parts)


def covers(prompt):
    return {t for t in NEEDED if t in prompt}


def main():
    price_per_million = 250
    calls_per_day = 3000
    for name, build in (("Naive prompt", naive), ("Optimized prompt", optimized)):
        p = build()
        t = tokens(p)
        cost = t * calls_per_day * price_per_million / 1_000_000
        seconds = 0.4 + t / 4000
        print(f"{name}")
        print(f"  tokens per call   {t}")
        print(f"  cost per day      Rs {cost:,.0f}")
        print(f"  time to read      {seconds:.1f} s")
        print(f"  needed facts in   {sorted(covers(p))}")
        print(f"  policy sections   {sum(1 for s in POLICY.values() if s in p)} of {len(POLICY)}")
        print(f"  tools described   {sum(1 for s in TOOLS.values() if s in p)} of {len(TOOLS)}")
        print()


main()
```

### 6.2 What You Will See

Save the file as context_optimization.py and run `python context_optimization.py`.

```text
Naive prompt
  tokens per call   2687
  cost per day      Rs 2,015
  time to read      1.1 s
  needed facts in   ['fat bonus', 'payments']
  policy sections   40 of 40
  tools described   42 of 42

Optimized prompt
  tokens per call   196
  cost per day      Rs 147
  time to read      0.4 s
  needed facts in   ['fat bonus', 'payments']
  policy sections   4 of 40
  tools described   2 of 42
```

### 6.3 How the Code Works

1. **naive.** Joins every part of the prompt without choosing.
2. **relevant_sections.** Picks policy sections whose topic matches words in the question.
3. **optimized.** Uses short instructions and two tools and the relevant sections and a summary.
4. **tokens.** Estimates tokens from the word count.
5. **covers.** Checks that the needed topics are still in the prompt.

Look at the numbers. Tokens per call fell from 2687 to 196 and the daily cost from about Rs 2015 to Rs 147. Both prompts still held the payment and fat bonus rules. The trimmed prompt only had 4 of 40 sections and 2 of 42 tools. With so little text around them the right rules are also much easier for the model to find.

The 1.3 tokens per word rule is only a rough guess. In a real agent count tokens with the tokenizer of the model you call. For OpenAI models the `tiktoken` library does this on your own machine without any API call. Other providers offer a token counting endpoint or return the exact count in the usage field of every response.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")
question = "Why is my October payment lower than September?"
print("words ", len(question.split()))
print("tokens", len(enc.encode(question)))
```

```text
words  8
tokens 9
```

### 6.4 Try These Changes Yourself

1. Ask about cattle feed and update the word map so the right sections are picked.
2. Keep the last five turns and see the token count.
3. Remove the fat bonus word and see the coverage check fail.

---

## 7. Common Mistakes

These mistakes make prompts grow without anyone noticing.

### 7.1 Mistakes Teams Make

- Adding rules and tools and never removing any.
- Sending whole documents instead of relevant parts.
- Keeping every chat turn forever.
- Describing every tool on every call.
- Trimming without testing answers.
- Not tracking tokens per call.

> **Golden Rule**
> 
> Track average tokens per call on a dashboard. Prompt growth is slow and only a chart over months makes it visible.

---

## 8. Interview Questions

These questions check whether you can optimize prompts and context.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is prompt bloat? | Text in the prompt that does not help the current step. |
| Why can long prompts hurt quality? | Key facts get lost in the middle. |
| How do you trim chat history? | Summarize old turns and keep the last few. |
| How do you trim tools? | Describe only those the step may use. |
| How do you know trimming is safe? | Compare answers on a test set before and after. |
| Where should key facts go? | Near the start or end of the prompt. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Send only what the step needs.
- Short instructions and few tools.
- Retrieve facts instead of whole documents.
- Summarize old history.
- Test answers after every trim.

### 9.2 What Comes Next

Prompts are only one place tokens go. The next lesson **Token Usage Reduction** covers saving tokens across the whole agent run.

