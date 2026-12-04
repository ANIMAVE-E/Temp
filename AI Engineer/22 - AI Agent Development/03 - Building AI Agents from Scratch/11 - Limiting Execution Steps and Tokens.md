# Limiting Execution Steps and Tokens

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-limiting-execution-steps-and-tokens

Every model call costs money and time. An agent makes many calls in one run and each call carries the whole history so far. Without limits a single run can quietly use as many tokens as hundreds of normal runs. Budgets for steps and tokens and money keep each run under control and protect both the user and the business.

![Before each model call the runtime checks whether the run is still within its budget for steps and tokens and rupees. If yes it calls the model and adds the usage. If no it stops with the partial answer](../images/aad-limiting-execution-steps-and-tokens/overview.png)

*The budget is checked before every call. The run stops cleanly when the next call would cross a limit.*

In this lesson you will see why costs grow so fast and build a budget that checks every call before it is made.

---

## 1. Understanding Steps and Tokens

Two numbers decide the cost of a run. How many model calls it makes and how many tokens each call carries.

### 1.1 What a Token Is

A token is a small piece of text. In English it is often a short word or part of a longer word. A rough rule for English is about four characters per token. Hindi and other Indian scripts often need more tokens for the same meaning. Model providers charge separately for input tokens that are sent to the model and output tokens that it writes back. Output tokens usually cost several times more than input tokens.

### 1.2 Why Costs Grow Faster Than Steps

Each call sends the full history. The history gets longer after every step because it now holds the last reply and the last tool result. So call 10 is far bigger than call 1. When every step adds about the same amount the total grows roughly with the square of the number of steps. Ten steps then cost about four times what five steps cost and not just twice.

![Four model calls in a row. Call 1 carries only the question. Call 2 carries the question and step 1. Call 3 carries the question and steps 1 and 2. Call 4 carries the question and steps 1 to 3 and is shown in red as the largest](../images/aad-limiting-execution-steps-and-tokens/growth.png)

*Every call carries everything before it. Later calls are always the most expensive.*

> 💡 **Think of It Like This**
> 
> Think of a family in Raipur sharing a mobile data pack with 2 GB a day. If someone streams videos in full HD all evening the data runs out by eight o'clock. The pack has a daily limit so the bill does not explode but nobody can use the phone either.
> 
> A sensible family sets the video quality lower and downloads only what they need. They still watch everything they wanted and the data lasts the whole day.
> 
> **The daily data limit is the run budget. Lower video quality is sending a smaller context. The limit stops the damage and the smaller context lets the work finish inside it.**

---

## 2. A Real Story: The Chapter That Cost ₹135

Students often paste a whole chapter and ask for help with everything at once.

### 2.1 The Setup

Aditi works at an edtech startup in Raipur that runs a homework help app for class 9 and 10 students. The agent explains topics section by section and checks the student's notes as it goes.

### 2.2 What Went Wrong

One night a student pasted a full science chapter of about 30,000 tokens and asked the agent to explain all 12 sections. Every call carried the whole chapter plus every earlier explanation. That one chat used 523,200 tokens. At the example prices used in this lesson it cost about ₹135. A few such chats in one night doubled the daily bill.

### 2.3 Budgets and a Smaller Context

Aditi added a run budget for steps and tokens and rupees that is checked before every call. That stopped runaway chats but also cut good chats short. So she also changed what each call carries. The agent now sends only the two pages the student asked about and keeps earlier sections as short notes.

![Comparison of a chat with no limits that pasted a whole chapter and used 523200 tokens against a chat with a run budget that sent only two relevant pages and short notes and finished all 12 sections for about 20 rupees](../images/aad-limiting-execution-steps-and-tokens/budget-compare.png)

*Limits stop runaway chats. A smaller context lets good chats finish inside the limits.*

> 💡 **Step by Step**
> 
> - Before each call the runtime works out the size of the next request.
> - It adds that to the tokens and rupees already used in this run.
> - If the total would cross any limit the run stops and the student gets the sections done so far.
> - With the whole chapter pasted the budget stops the run after four sections.
> - With only two pages and short notes each call is small.
> - All 12 sections fit inside the same budget and the chat costs about ₹20.

---

## 3. The Limits to Set

Different limits protect against different problems. Most production agents use several of them together.

| Limit | Scope | Example Value |
|---|---|---|
| Model calls | Per run | 15 |
| Total tokens | Per run | 150,000 |
| Money | Per run | ₹40 |
| Time | Per run | 2 minutes |
| Output tokens | Per call | 1,000 |
| Total tokens | Per user per day | 500,000 |

> **Golden Rule**
> 
> Check the budget before each model call using the size of the next request. Checking after the call is too late because the money is already spent.

---

## 4. Staying Inside the Budget

A budget that stops most chats halfway is not a good budget. Pair the limits with ways to use fewer tokens.

- **Send only what is needed:** Pick the relevant pages or rows instead of pasting everything.
- **Shorten older history:** Keep earlier steps as brief notes once their details are no longer needed.
- **Cap each reply:** Set a sensible maximum for output tokens so one answer cannot run on and on.
- **Reuse a fixed prefix:** Many providers offer prompt caching that bills a repeated start of the prompt at a lower rate. Keep the system prompt and tool list first and unchanged so later calls can reuse it.
- **Stop with partial work:** When a limit is reached hand back what is done and offer to carry on later.
- **Use a smaller model for easy steps:** **Scaling and Cost Optimization** later in the course covers model choice in detail.

---

## 5. Build a Run Budget in Python

Here is Aditi's budget class and a small simulation of the chapter chat. The prices are example values chosen for this lesson and are not any provider's real prices.

### 5.1 The Full Code

```python
INPUT_RUPEES_PER_1K = 0.25
OUTPUT_RUPEES_PER_1K = 1.25
SECTIONS = 12
REPLY_TOKENS = 400
NOTES_TOKENS = 2000


class Budget:
    def __init__(self, max_steps=None, max_tokens=None, max_rupees=None):
        self.max_steps = max_steps
        self.max_tokens = max_tokens
        self.max_rupees = max_rupees
        self.steps = 0
        self.tokens = 0
        self.rupees = 0.0

    def cost(self, input_tokens, output_tokens):
        return input_tokens / 1000 * INPUT_RUPEES_PER_1K + output_tokens / 1000 * OUTPUT_RUPEES_PER_1K

    def allows(self, input_tokens, output_tokens):
        if self.max_steps is not None and self.steps + 1 > self.max_steps:
            return "step limit"
        if self.max_tokens is not None and self.tokens + input_tokens + output_tokens > self.max_tokens:
            return "token budget"
        if self.max_rupees is not None and self.rupees + self.cost(input_tokens, output_tokens) > self.max_rupees:
            return "rupee budget"
        return None

    def add(self, input_tokens, output_tokens):
        self.steps += 1
        self.tokens += input_tokens + output_tokens
        self.rupees += self.cost(input_tokens, output_tokens)


def explain_chapter(label, starting_context, budget, carry_per_section=REPLY_TOKENS + NOTES_TOKENS):
    context = starting_context
    done = 0
    stop = "finished"
    for section in range(1, SECTIONS + 1):
        reason = budget.allows(context, REPLY_TOKENS)
        if reason:
            stop = reason
            break
        budget.add(context, REPLY_TOKENS)
        context += carry_per_section
        done = section
    print(f"{label}")
    print(f"  sections explained {done} of {SECTIONS}   stop: {stop}")
    print(f"  model calls {budget.steps}   tokens {budget.tokens:,}   cost ₹{budget.rupees:.2f}")
    print()


if __name__ == "__main__":
    whole_chapter = 30000
    two_pages = 3000
    explain_chapter("No limits and the whole chapter pasted:", whole_chapter, Budget())
    explain_chapter("A run budget and the whole chapter:", whole_chapter,
                    Budget(max_steps=15, max_tokens=150000, max_rupees=40))
    explain_chapter("A run budget and the two pages asked about and short notes:", two_pages,
                    Budget(max_steps=15, max_tokens=150000, max_rupees=40), carry_per_section=300)
```

### 5.2 What You Will See

Save the file as `chapter_budget.py` and run `python chapter_budget.py`.

```text
No limits and the whole chapter pasted:
  sections explained 12 of 12   stop: finished
  model calls 12   tokens 523,200   cost ₹135.60

A run budget and the whole chapter:
  sections explained 4 of 12   stop: token budget
  model calls 4   tokens 136,000   cost ₹35.60

A run budget and the two pages asked about and short notes:
  sections explained 12 of 12   stop: finished
  model calls 12   tokens 60,600   cost ₹19.95
```

### 5.3 How the Code Works

1. **Budget.** Tracks steps and tokens and rupees for one run. Any limit left as None is not enforced.
2. **Budget.allows.** Checks the next call before it happens and returns the name of the limit it would cross.
3. **The add method.** Records the usage of a call that was made.
4. **explain_chapter.** Simulates one call per section. The context grows after each call by whatever is carried forward.
5. **carry_per_section.** Is 2,400 tokens when full notes are kept and 300 when earlier sections are kept as short notes.

### 5.4 Counting Real Tokens

The simulation uses fixed token counts. A real runtime has to measure them. Before a call you estimate the input size with a tokenizer. After the call you replace the estimate with the exact numbers the provider returns in the response.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")
PER_MESSAGE_OVERHEAD = 4


def estimate_tokens(messages):
    total = 0
    for message in messages:
        total += len(enc.encode(message["content"])) + PER_MESSAGE_OVERHEAD
    return total


messages = [
    {"role": "system", "content": "You are a patient science tutor for class 9 students."},
    {"role": "user", "content": "Explain photosynthesis in simple words."},
]
print("estimated input tokens:", estimate_tokens(messages))

chapter = "Plants make food from sunlight water and carbon dioxide. " * 500
messages.append({"role": "user", "content": chapter})
print("after pasting the chapter:", estimate_tokens(messages))
```

```text
estimated input tokens: 27
after pasting the chapter: 5032
```

The `o200k_base` encoding is the one used by recent OpenAI models. Other providers use their own tokenizers so treat this as a close estimate and keep a small safety margin. The extra 4 tokens per message is a rough allowance for the role and formatting that the provider adds.

| What You Need | OpenAI Responses API | Anthropic Messages API |
|---|---|---|
| Cap the reply length | max_output_tokens | max_tokens |
| Input tokens used | response.usage.input_tokens | response.usage.input_tokens |
| Output tokens used | response.usage.output_tokens | response.usage.output_tokens |

Call `budget.add` with these real numbers after every call. The estimate decides whether to make the call and the real usage keeps the running total honest.

### 5.5 Try These Changes Yourself

1. Lower the rupee limit to ₹15 and see which limit stops the third run.
2. Keep the whole chapter but carry only 300 tokens per section. How far does the second run get now?
3. Add a `max_seconds` limit. Pretend each call takes 25 seconds and check before each call that the next one would still finish inside 2 minutes. The third run should now stop after four calls with the stop reason time limit.

---

## 6. Common Mistakes

Budget mistakes usually show up first on the monthly bill.

### 6.1 Mistakes Teams Make

- Setting only a step limit and ignoring how big each step is.
- Checking usage after the call instead of before it.
- Cutting a run off with no partial answer and no explanation.
- Resending long tool results in every call long after they stopped being useful.
- Having no daily limit per user so one person can use the whole budget.

> **Golden Rule**
> 
> Give every run a budget and every user a daily limit. One runaway chat should never be able to hurt all the other users.

---

## 7. Interview Questions

Cost questions are common for agent roles because agents can be expensive to run.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why do agent costs grow faster than the number of steps? | Each call resends the whole history which gets longer after every step. |
| What limits should a run have? | Model calls and total tokens and money and time with a cap on output per call. |
| When should the budget be checked? | Ahead of every call using the size of the next request. |
| How do you know the size of a request before sending it? | Count it with a tokenizer such as tiktoken and then record the real usage the provider returns. |
| What should happen when a limit is reached? | Stop cleanly and hand back the partial work with an offer to continue. |
| How can a run use fewer tokens? | Send only relevant content and shorten older history and cap reply length. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Each model call resends the whole history.
- Later calls in a run are the most expensive.
- Set limits on calls and tokens and money and time.
- Check the budget before every call.
- Stop with partial work when a limit is reached.
- Send less context so good runs finish inside the budget.

### 8.2 What Comes Next

Budgets handle runs that use too much. Errors are the other way runs go wrong. In the next lesson **Handling Agent Errors** you will sort errors into kinds and handle each one properly.

