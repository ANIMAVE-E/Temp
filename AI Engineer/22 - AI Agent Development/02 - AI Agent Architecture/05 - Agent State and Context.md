# Agent State and Context

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-state-and-context

An agent working on a task collects a lot of information. Messages and tool results and decisions pile up quickly. The model cannot see all of it every time and it should not. This lesson is about two ideas that solve the problem. State is where the agent keeps everything it knows. Context is the small slice of that state the model actually reads at each step.

![A state store holding the full truth feeding a context builder that picks and trims information into a context window that the LLM reads to make a decision and then code updates the state](../images/aad-agent-state-and-context/overview.png)

*State holds everything. The context builder picks what matters now. The model reads only the context. Code writes the result back to the state.*

Getting these two right makes an agent faster and cheaper and much less likely to mix up old and new facts.

---

## 1. Understanding State and Context

These two words are often used as if they mean the same thing. They do not and the difference matters a lot.

### 1.1 What Is State?

State is everything the agent knows about the current task. The goal and the plan and the results of tools and the facts about the user all live in it. State is kept in your code or a database and it is the source of truth.

### 1.2 What Is Context?

Context is the text sent to the model for one call. It is built from the state at that moment. Every model has a limit on how much text it can read in one call. This limit is called the **context window** and it is measured in tokens.

### 1.3 How They Differ

| Point | State | Context |
|---|---|---|
| Where it lives | In code or a database | In the prompt for one model call |
| Size | Can grow large | Limited by the context window |
| Purpose | Full truth about the task | What the model needs right now |
| Who changes it | Code after each step | Rebuilt fresh for every call |

> 💡 **Think of It Like This**
> 
> Think about a long distance train from Delhi to Chennai. The railway system holds the full reservation chart for every coach and every station. Cancellations and upgrades and waiting list changes are all recorded there.
> 
> The ticket checker in coach S4 does not carry the whole chart for the train. At each station they get a short list for their coach. Who boards here and which berths are now free. That small list is all they need to do their job well.
> 
> **The full chart is the agent's state. The short list for one coach at one station is the context.**

---

## 2. The Story: The Houseboat Booking

Long conversations where people change their minds are where state and context matter most.

### 2.1 The Chat

Suresh from Bengaluru wants a houseboat in Alleppey for his family. He first asks for 12 to 13 March. The agent searches and gets a catalogue of 20 boats. Suresh says they are 4 adults and all vegetarian. The agent quotes ₹14,000 a night for a boat called Kayal. Then Suresh changes the plan. He moves the dates to 14 to 15 March and adds his mother so they are now 5 adults. Then he asks whether the price is the same.

### 2.2 What Went Wrong at First

The first version sent the full chat history and the full boat catalogue to the model on every call. The model saw two sets of dates and two guest counts. It happily confirmed ₹14,000 even though that price was for 4 guests. Every call also carried the catalogue of 20 boats which made it slow and costly.

### 2.3 State Plus a Built Context

The fixed version keeps a booking state and builds a small context for each call.

![Comparison of sending the full chat history with 20 boats and old details at about 437 tokens and sending a built context with the latest state and two recent messages at about 93 tokens](../images/aad-agent-state-and-context/context-compare.png)

*The same chat two ways. The built context is smaller and shows only the latest facts.*

> 💡 **Step by Step**
> 
> - Each new message updates the state in code. The dates become 14 to 15 March and the guests become 5.
> - The code notices that the saved quote was for 4 guests and marks it as no longer valid.
> - For the next call the context builder takes the instructions and the booking state and the last two messages.
> - The boat catalogue is left out because a boat is already chosen.
> - The model sees that the quote is not valid and fetches a fresh price for 5 guests instead of repeating the old one.

---

## 3. Designing Agent State

A clear state design prevents most mix ups before they happen.

### 3.1 What Goes in State

| Field | Example From the Booking |
|---|---|
| Goal | Book a houseboat for the family |
| Key facts | Dates and guests and food preference |
| Choices made | Boat Kayal |
| Results | Quote of ₹14,000 for 4 guests |
| Progress | Quote given and booking not yet confirmed |
| Counters | Steps used and cost so far |

### 3.2 Newer Facts Replace Older Ones

When the user changes a fact the state should hold only the new value. The dates field takes the new range and the old dates are gone from the state. The history can keep the old message for records but the model should work from the latest state.

### 3.3 Mark Dependent Facts as Stale

![When guests change from 4 to 5 the state updates the guest count and notices the old quote no longer matches and marks it as not valid so the agent fetches a fresh quote](../images/aad-agent-state-and-context/stale.png)

*A change in one fact can make another fact wrong. Mark it as stale so the agent does not reuse it.*

Some facts depend on others. A price depends on the number of guests and the dates. When either changes the old price must be marked as stale. This one rule would have stopped the wrong quote in the story.

### 3.4 Code Updates State

Let code write to the state and not the model. The model can suggest a change such as *guests are now 5*. Code checks it and saves it. This keeps the state clean even if the model makes a mistake.

> **Golden Rule**
> 
> Never let the model edit the state directly. It proposes changes and code validates and saves them.

---

## 4. Building the Context

With a clean state in place the next job is to build a good context for each call.

### 4.1 What Goes Into a Context

![Instructions and the tool list and the current state and recent messages and summarised results all going into a context window with a limited budget](../images/aad-agent-state-and-context/budget.png)

*Five things compete for a limited context window. The current state matters most.*

### 4.2 The Context Budget

A context window can only hold so many tokens. Even when it is large every extra token costs money and time. Think of the context as a budget. Instructions and tool descriptions take a fixed share. The current state takes a small share. Recent messages and results take whatever is left.

### 4.3 More Is Not Better

It is tempting to send everything to be safe. That usually makes answers worse. Old facts confuse the model and long results bury the important line. Research such as the 2023 paper *Lost in the Middle* showed that models often pay less attention to information buried in the middle of a very long context. Newer models are better at this but the effect has not gone away. A short and focused context gives clearer decisions.

### 4.4 Summarise Large Results

When a tool returns a lot of text keep only what is needed for the next step. After the boat was chosen the full boat list was no longer needed. **Agent Memory and State Management** covers memory and summarisation for very long conversations.

---

## 5. Build State and Context in Python

Here is the houseboat chat with a state updater and a context builder. The program prints the built context and compares its size with sending the full history. Tokens are estimated from the word count here. Real systems use the model's own tokenizer.

### 5.1 The Full Code

```python
import math
import re

SYSTEM = "You are the booking helper for Backwater Stays in Alleppey. Use the booking state. Never guess prices."

BOATS = [f"Boat {n} has {2 + n % 4} bedrooms with AC at {9000 + n * 500} rupees a night" for n in range(1, 21)]

HISTORY = [
    ("user", "Hi we want a houseboat in Alleppey for 12 to 13 March"),
    ("tool", "search_boats returned " + ". ".join(BOATS)),
    ("agent", "Sure. How many guests?"),
    ("user", "We are 4 adults"),
    ("agent", "Any food preference?"),
    ("user", "All of us are vegetarian"),
    ("agent", "Kayal costs 14000 rupees a night for 4 guests. Shall I book it?"),
    ("user", "Sorry change of plan. Make it 14 to 15 March and add my mother so 5 adults"),
    ("agent", "Noted. Let me check Kayal again."),
]
NEW_MESSAGE = "Is the price same?"


def tokens(text):
    return math.ceil(len(text.split()) * 1.3)


def update_state(history):
    state = {}
    quote_dates = None
    for role, text in history:
        low = text.lower()
        dates = re.search(r"(\d{1,2} to \d{1,2} march)", low)
        guests = re.search(r"(\d+) adults", low)
        quote = re.search(r"(\w+) costs (\d+) rupees a night for (\d+) guests", text)
        if role == "user" and dates:
            state["dates"] = dates.group(1).replace("march", "March")
        if role == "user" and guests:
            state["guests"] = int(guests.group(1))
        if role == "user" and "vegetarian" in low:
            state["food"] = "vegetarian"
        if role == "agent" and quote:
            state["boat"] = quote.group(1)
            state["quote"] = {"price": int(quote.group(2)), "for_guests": int(quote.group(3))}
            quote_dates = state.get("dates")
    if "quote" in state:
        same_guests = state["quote"]["for_guests"] == state.get("guests")
        state["quote_still_valid"] = same_guests and quote_dates == state.get("dates")
    return state


def build_context(state, history, new_message, recent=2):
    chat = [f"{role}: {text}" for role, text in history if role != "tool"][-recent:]
    lines = [SYSTEM, "Booking state:"]
    lines += [f"  {key}: {value}" for key, value in state.items()]
    lines += ["Recent messages:"] + [f"  {line}" for line in chat]
    lines.append(f"User now asks: {new_message}")
    return "\n".join(lines)


if __name__ == "__main__":
    state = update_state(HISTORY)
    context = build_context(state, HISTORY, NEW_MESSAGE)
    full = "\n".join([SYSTEM] + [f"{r}: {t}" for r, t in HISTORY] + [NEW_MESSAGE])
    print(context)
    print()
    print(f"Full history: about {tokens(full)} tokens")
    print(f"Built context: about {tokens(context)} tokens")
```

### 5.2 What You Will See

Save the file as `houseboat_context.py` and run `python houseboat_context.py`.

```text
You are the booking helper for Backwater Stays in Alleppey. Use the booking state. Never guess prices.
Booking state:
  dates: 14 to 15 March
  guests: 5
  food: vegetarian
  boat: Kayal
  quote: {'price': 14000, 'for_guests': 4}
  quote_still_valid: False
Recent messages:
  user: Sorry change of plan. Make it 14 to 15 March and add my mother so 5 adults
  agent: Noted. Let me check Kayal again.
User now asks: Is the price same?

Full history: about 437 tokens
Built context: about 93 tokens
```

### 5.3 How the Code Works

1. **The history.** `HISTORY` holds the whole chat including a long tool result with 20 boats.
2. **update_state.** Walks through the messages in order. Later dates and guest counts overwrite earlier ones.
3. **The stale check.** After reading everything it compares the guests and the dates the quote was given for with the current guests and dates and sets `quote_still_valid`. A change in either one makes the quote stale.
4. **build_context.** Puts together the instructions and the state and only the last two non tool messages and the new question.
5. **tokens.** A rough estimate of size so you can compare the two approaches.

### 5.4 Try These Changes Yourself

1. Remove the message that changes the plan. The dates and guests now match the quote so it should become valid again. Then change only the dates in that message and keep 4 adults. The quote should still be marked stale.
2. Change `recent` to 4 and see how much the context grows.
3. Add a new message saying they want a non vegetarian menu and make the state update the food field.

---

## 6. Common Mistakes

State and context bugs are subtle because the agent often still sounds confident. Watch for these.

### 6.1 Mistakes Teams Make

- Sending the full history on every call and paying for the same old text again and again.
- Keeping both the old and new value of a fact so the model picks the wrong one.
- Forgetting to mark dependent facts such as prices as stale when an input changes.
- Letting the model rewrite the state freely so one bad reply corrupts the task.
- Resending large tool results that are no longer needed.

> **Golden Rule**
> 
> Build the context fresh for every call from the latest state. A context copied from an old call carries old mistakes forward.

---

## 7. Interview Questions

Questions about state and context come up often because context limits affect every real agent.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the difference between state and context? | State is the full truth stored in code. Context is the selected slice sent to the model for one call. |
| What is a context window? | The maximum amount of text measured in tokens that a model can read in one call. |
| Why not send the full history every time? | It costs more and is slower and old facts can confuse the model. |
| What is a stale fact? | A saved fact that became wrong because something it depends on changed. |
| Who should update the state? | Code. The model can suggest changes but code validates and saves them. |

---

## 8. Quick Revision

Here is state and context in a few lines.

### 8.1 Points to Remember

- State is the full truth about the task kept in code.
- Context is the small slice built from state for one model call.
- Newer facts replace older ones in the state.
- Mark dependent facts as stale when their inputs change.
- Treat the context window as a budget and keep it focused.
- Summarise or drop large results once they are no longer needed.

### 8.2 What Comes Next

Much of the state comes from tools that talk to outside systems. In the next lesson **Tools and External Integrations** you will learn how agents connect safely to real APIs.

