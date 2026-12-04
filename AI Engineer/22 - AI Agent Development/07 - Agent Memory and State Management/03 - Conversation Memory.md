# Conversation Memory

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-conversation-memory

People rarely say everything in one message. They give a rule early and a date a little later. Then they change their mind about the guest count and ask a question that only makes sense with all of that in view. A user who says make it 120 expects the agent to know what it refers to. Conversation memory is how an agent keeps the earlier messages of a chat available while the chat goes on.

![Every message of the chat is saved. Pins and the most recent messages are taken from the saved chat. Together with the new message they form the message list for this turn which is sent to the model](../images/aad-conversation-memory/overview.png)

*Each turn the agent builds a fresh message list from pinned items and recent messages plus the new message.*

This lesson explains how a chat is sent to the model on every turn and the common ways to decide which messages go along. You will learn why a plain window of recent messages loses the most important things a user says. You will also learn what to pin so it stays for the whole chat. At the end you will compare three strategies in Python on a real catering chat.

---

## 1. Understanding Conversation Memory

These words describe how a chat is kept and sent.

- **Conversation memory:** The saved messages of the current chat and the rules for which of them reach the model each turn.
- **Turn:** One user message and the agent's reply to it.
- **Role:** The label on each message. System or user or assistant or tool.
- **Window:** The most recent messages that are sent in full. Older ones are left out.
- **Pinned message:** A message that is sent on every turn no matter how old it is. Rules and decisions are pinned.
- **Reference:** A word that points back to something said earlier. It and that one and make it 120 are references.

> 💡 **Think of It Like This**
> 
> Think of a travel agent in Udupi taking a long phone call from a family planning a pilgrimage. In the third minute the caller says their mother cannot climb stairs and needs a lower berth. The call goes on for twenty minutes about dates and hotels and food.
> 
> A good agent writes LOWER BERTH ONLY at the top of the notepad and circles it. The rest of the call flows below that line. By minute twenty they do not recall every word from minute three. The circled note is still right in front of them.
> 
> **The call is the conversation. What they recall well from the last few minutes is the window. The circled note is a pinned message.**

---

## 2. A Real Story: The Puja Lunch With Onion Pakoda

Udupi caterers are known for satvik food cooked without onion or garlic. For a house warming puja most families insist on it.

### 2.1 The Setup

A catering business in Udupi takes most of its orders through a WhatsApp agent. Shalini Rao was planning a griha pravesha lunch at her new house in Manipal. In her second message she wrote that the food must be fully satvik with no onion and no garlic in any dish. The chat then covered the date and the menu and the payasa and the price and an advance payment. It ran to fifteen turns.

### 2.2 What Went Wrong

To save cost the team had told the agent to send only the last eight messages to the model. In her fifteenth turn Shalini asked for one more starter that everyone likes. The agent suggested onion pakoda. It also asked which date the function was on. Both the rule and the date had been given in the first three turns. Neither was in the window any more.

![A catering chat. In turn 2 Shalini says the food must be fully satvik with no onion or garlic and the agent agrees. An alert says this message had left the window twelve turns later. In turn 15 she asks for one more starter and the agent suggests onion pakoda and asks which date the function is on](../images/aad-conversation-memory/lunch-chat.png)

*The rule from turn 2 had left the window. The agent broke it and also asked for the date again.*

Shalini replied that she had said this at the very start. The owner Raghavendra Bhat called her to apologise and promised to fix the agent.

### 2.3 Pinning What Matters

The team kept the window of eight messages and added pins. Any user message that states a rule or a decision is pinned and sent with each turn.

> 💡 **Step by Step**
> 
> - Every message of the chat is saved against the chat ID.
> - When a user message arrives the agent checks whether it states a rule or a decision.
> - The satvik rule and the date and the starter choice and the new guest count are pinned.
> - On each turn the message list is the pins first and then the last eight messages and then the new message.
> - On turn fifteen the model sees the satvik rule and suggests banana bajji.
> - The order summary shows 14 December for 120 guests with goli baje and banana bajji.

---

## 3. How a Chat Reaches the Model

The model keeps nothing between calls so the agent sends the conversation again on every turn. It goes as a list of messages and each one carries a role.

| Role | Who Writes It | Example From the Chat |
|---|---|---|
| System | The team that builds the agent | You take catering orders for an Udupi caterer |
| User | The person chatting | Lunch on banana leaf please |
| Assistant | The agent | Updated to 120 guests |
| Tool | A tool the agent called | Price for the Udupi lunch menu is Rs 280 a plate |

Servers are usually stateless so the chat cannot live in server memory. It is saved in a database or a cache against the chat ID. Each turn the agent loads it and builds the list and appends the new reply. Tool messages tend to be long so keep only their key result in the saved chat.

---

## 4. Ways to Send the History

Sending every message every time is simple but the list grows with each turn. Teams pick one of a few strategies.

| Strategy | What Is Sent | Strength | Weakness |
|---|---|---|---|
| Full history | Every message | Nothing is ever lost | Cost and size grow with every turn |
| Window | The last few messages | Small and cheap | Early rules and facts fall out |
| Window plus pins | Pins plus the recent messages | Small and keeps what matters | Pins must be chosen and kept up to date |
| Window plus summary | A summary of older turns and the recent messages | Keeps the gist of a very long chat | A summary can drop details |

In the code below full history sent 2010 words over fifteen turns. A plain window sent 982 and broke the rule. Window plus pins sent 1245 and got everything right. Real chats with tool results grow far faster than this small one. The summary strategy has its own lesson in **Conversation Summarization**.

You rarely write the window by hand in a real project. LangChain ships `trim_messages` in `langchain_core.messages`. It keeps the last messages that fit a budget and can always keep the system prompt. Here `token_counter=len` simply counts messages so the budget is four messages. In a real agent you pass a token counter instead.

```python
from langchain_core.messages import AIMessage, HumanMessage, SystemMessage, trim_messages

history = [
    SystemMessage("You take catering orders for an Udupi caterer."),
    HumanMessage("The food must be fully satvik. No onion and no garlic in any dish please."),
    AIMessage("Noted. Every dish will be satvik."),
    HumanMessage("The date is 14 December and we expect about 80 guests."),
    AIMessage("14 December for 80 guests. Lunch or dinner?"),
    HumanMessage("Make it 120 guests."),
    AIMessage("Updated to 120 guests."),
    HumanMessage("Please add one more starter."),
]

recent = trim_messages(
    history,
    max_tokens=4,
    token_counter=len,
    strategy="last",
    start_on="human",
    include_system=True,
)
for message in recent:
    print(f"{message.type:<6} {message.content}")
```

```text
system You take catering orders for an Udupi caterer.
human  Make it 120 guests.
ai     Updated to 120 guests.
human  Please add one more starter.
```

The setting `start_on="human"` makes the trimmed list begin on a user message so the model never sees a reply without its question. Notice that the satvik rule was trimmed away exactly as in Shalini's chat. A library window has the same blind spot as a hand written one. Pins are still your job.

Some providers can store the chat for you. The OpenAI Responses API accepts a `previous_response_id` or a conversation object so you do not resend old messages yourself. The model still reads that whole history on every call and you are still billed for its input tokens. Server side storage saves you plumbing. It does not remove the need to decide what the model should see.

> **Golden Rule**
> 
> A rule the user states must reach the model on every turn of that chat. Pin it so no window can push it out.

---

## 5. What to Pin

Pins are the backbone of a long chat. They should be few and short and always current.

![A user message is checked for whether it states a rule or a decision. If yes it is pinned for the whole chat and if no it stays in the normal history. A new pin is checked for whether it replaces an older one and if so the newer pin wins and the older one is dropped](../images/aad-conversation-memory/pin-check.png)

*Rules and decisions get pinned. A newer decision on the same point replaces the older pin.*

- **Rules:** Things that must always hold. No onion or garlic and a budget ceiling are rules.
- **Decisions:** Choices the user has made. The date and the menu items they picked.
- **Corrections:** A change to an earlier decision. Make it 120 guests replaces 80.
- **Promises:** Things the agent agreed to. Six servers are included.

A pin needs care when a decision changes. If both the old guest count and the new one stay pinned the model has to guess which is current. Replace the old pin or mark it as changed. Keep each pin to one line so twenty pins still cost little.

---

## 6. Following References

Many short messages mean nothing on their own. They point back at something said earlier.

| Message | What It Needs to Make Sense |
|---|---|
| Yes please | The question the agent asked just before |
| Godhi payasa please | The two payasa options the agent listed |
| Make it 120 guests | The guest count that was given earlier |
| Add one more starter | The starters already on the menu |

This is why the window should never be smaller than the last few turns. The last assistant message is the most important one to keep because short replies almost always answer it.

> **Golden Rule**
> 
> Always send the agent's last reply together with the new user message. A reply like yes please means nothing without the question it answers.

---

## 7. Build Conversation Memory in Python

This example replays Shalini's fifteen turn chat with three strategies. It counts the words sent and checks the final suggestion and order summary.

### 7.1 The Full Code

```python
import re

CHAT = [
    ("Hello. We need catering for a griha pravesha puja at our new house in Manipal.", "Congratulations. What date is the function and how many guests?"),
    ("The food must be fully satvik. No onion and no garlic in any dish please.", "Noted. Every dish will be satvik."),
    ("The date is 14 December and we expect about 80 guests.", "14 December for 80 guests. Lunch or dinner?"),
    ("Lunch on banana leaf please.", "Banana leaf lunch it is. Shall I share our Udupi lunch menu?"),
    ("Yes please.", "Rice and saaru and sambar and two palyas and kosambari and payasa and one sweet."),
    ("Add goli baje as a starter.", "Goli baje added as the starter."),
    ("Which payasa do you make?", "Godhi payasa or hesaru bele payasa. Both are popular."),
    ("Godhi payasa please. And holige as the sweet.", "Godhi payasa and holige are on the menu."),
    ("Can the sambar be Udupi style with a little jaggery?", "Yes. Our sambar is always Udupi style with jaggery."),
    ("Make it 120 guests. My husband's family is coming too.", "Updated to 120 guests."),
    ("What will it cost per plate?", "Rs 280 per plate. For 120 guests that is Rs 33,600."),
    ("Do you bring the banana leaves and servers?", "Yes. Leaves and six servers are included."),
    ("Can we pay half now and half after the function?", "Yes. Half now is Rs 16,800."),
    ("Fine. I will send the advance tonight.", "Thank you. I will send the payment link."),
]
LAST = "Please add one more starter. Something everyone likes."

USER_RULE = {"onion", "garlic"}
STARTERS = [("onion pakoda", {"onion"}), ("gobi manchurian", {"onion", "garlic"}), ("goli baje", set()), ("banana bajji", set())]
PIN_RE = re.compile(r"\b(no|must|never|always|add|date|guests)\b", re.I)
WINDOW = 8


def messages_upto(turns):
    out = []
    for user, agent in turns:
        out += [("user", user), ("assistant", agent)]
    return out


def full(history):
    return [], history


def window(history):
    return [], history[-WINDOW:]


def window_pinned(history):
    recent = history[-WINDOW:]
    pinned = [m for m in history[:-WINDOW] if m[0] == "user" and PIN_RE.search(m[1])]
    return pinned, recent


def words(msgs):
    return sum(len(text.split()) for _, text in msgs)


def answer(visible):
    raw = " ".join(t for _, t in visible)
    text = raw.lower()
    banned = {item for item in ("onion", "garlic") if f"no {item}" in text}
    on_menu = {name for name, _ in STARTERS if f"add {name}" in text or f"{name} added" in text}
    pick = next(name for name, has in STARTERS if not has & banned and name not in on_menu)
    dates = re.findall(r"\d{1,2} December", raw)
    guests = re.findall(r"(\d+) guests", raw)
    return pick, dates[-1] if dates else "unknown", guests[-1] if guests else "unknown", sorted(on_menu | {pick})


for name, strategy in (("full history", full), ("last 8 messages", window), ("last 8 plus pinned", window_pinned)):
    total = 0
    for turn in range(1, len(CHAT) + 1):
        history = messages_upto(CHAT[: turn - 1])
        user_text = CHAT[turn - 1][0]
        pinned, recent = strategy(history)
        total += words(pinned + recent + [("user", user_text)])
    history = messages_upto(CHAT)
    pinned, recent = strategy(history)
    visible = pinned + recent + [("user", LAST)]
    total += words(visible)
    pick, date, guests, starters = answer(visible)
    breaks = dict(STARTERS)[pick] & USER_RULE
    print(f"{name}")
    print(f"  sends {len(pinned)} pinned and {len(recent)} recent messages at turn 15 ({words(visible)} words)")
    print(f"  words sent over all 15 turns: {total}")
    print(f"  suggests {pick}{'  BREAKS THE NO ONION NO GARLIC RULE' if breaks else ''}")
    print(f"  order summary: date {date}  guests {guests}  starters {', '.join(starters)}")
    if pinned:
        for _, text in pinned:
            print(f"    pinned: {text}")
    print()
```

### 7.2 What You Will See

Save the file as `conversation_memory.py` and run `python conversation_memory.py`.

```text
full history
  sends 0 pinned and 28 recent messages at turn 15 (245 words)
  words sent over all 15 turns: 2010
  suggests banana bajji
  order summary: date 14 December  guests 120  starters banana bajji, goli baje

last 8 messages
  sends 0 pinned and 8 recent messages at turn 15 (71 words)
  words sent over all 15 turns: 982
  suggests onion pakoda  BREAKS THE NO ONION NO GARLIC RULE
  order summary: date unknown  guests 120  starters onion pakoda

last 8 plus pinned
  sends 4 pinned and 8 recent messages at turn 15 (113 words)
  words sent over all 15 turns: 1245
  suggests banana bajji
  order summary: date 14 December  guests 120  starters banana bajji, goli baje
    pinned: The food must be fully satvik. No onion and no garlic in any dish please.
    pinned: The date is 14 December and we expect about 80 guests.
    pinned: Add goli baje as a starter.
    pinned: Make it 120 guests. My husband's family is coming too.
```

### 7.3 How the Code Works

1. **CHAT.** Fourteen saved turns as pairs of user message and agent reply. **LAST** is the new message on turn fifteen.
2. **full and window and window_pinned.** Three strategies. Each returns the pinned messages and the recent messages to send.
3. **PIN_RE.** A simple test for rules and decisions. Real agents often use a small model call for the job.
4. **answer.** Stands in for the model. It can only use rules and facts that appear in the messages it was sent.
5. **The main loop.** Adds up the words sent on every turn and prints the final suggestion and order summary.

### 7.4 Try These Changes Yourself

1. Set `WINDOW` to 4 and see what else the plain window forgets.
2. Remove the word add from `PIN_RE` and check the starters in the pinned summary.
3. Make the pinned strategy drop an older pin when a newer one mentions guests.

---

## 8. Common Mistakes

Conversation memory fails quietly. The agent keeps talking and simply stops honouring what was said earlier.

### 8.1 Mistakes Teams Make

- Using a small fixed window and losing rules from the start of the chat.
- Sending the user message without the agent reply it answers.
- Keeping both the old and the new value of a changed decision.
- Saving long tool outputs in the chat history in full.
- Cutting the window between a tool call and its tool result. Most chat APIs reject a tool message whose matching call is missing.
- Keeping the chat in server memory so a restart wipes it.
- Pinning so much that the pins grow larger than the history.

> **Golden Rule**
> 
> Test every agent with a long chat where the first message holds a rule. Check that the rule is still honoured at the last turn.

---

## 9. Interview Questions

These questions test whether you can keep a long chat coherent without sending everything.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How does a model see earlier messages? | The agent sends them again as a list of messages with roles on every turn. |
| What is the problem with a plain window? | Early rules and facts fall out once enough turns pass. |
| What should be pinned? | Rules and decisions and corrections and promises the agent made. |
| What happens when a decision changes? | The newer pin replaces the older one so the model never has to guess. |
| Which message must always go with the user message? | The agent's last reply. Short user messages usually answer it. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- The chat is sent again as a list of role tagged messages on every turn.
- Save the chat against its ID outside the server.
- A plain window is cheap but loses early rules.
- Pin rules and decisions and replace a pin when the decision changes.
- Always keep the previous agent message with the new user message.

### 10.2 What Comes Next

A chat can break and start again a few minutes later. The next lesson **Short-Term Memory** covers facts that should last for a whole session but not forever.

