# Why AI Agents Need Memory

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-why-ai-agents-need-memory

Every call to a language model starts with a blank mind. The model does not know who sent the last message or what it said a minute ago. It has no idea what was ordered last week. An agent built only on top of such calls treats every message as if a stranger sent it. Users notice this very quickly. They repeat their name and their address and their order again and again until they give up. Memory is what turns a string of separate calls into an agent that knows who it is working with.

![A new message arrives and the agent first reads what it remembers. It then thinks and acts with that in view and sends a reply. It also writes what is worth keeping into memory which feeds the next read](../images/aad-why-ai-agents-need-memory/overview.png)

*The agent reads memory before it acts and writes back what is worth keeping after.*

This lesson explains what an agent loses when it has no memory and which kind of memory fixes each loss. You will see every kind of memory that the rest of **Agent Memory and State Management** covers. You will also see the problems memory brings with it. At the end you will build two order agents in Python and count how often each one makes the user repeat himself.

---

## 1. Understanding Agent Memory

A few words come up again and again in this module. Here is what each one means.

- **Memory:** Information that your code saves outside the model and gives back to it later. The model itself keeps nothing between calls.
- **Memory read:** Pulling saved information into the context before the model thinks.
- **Memory write:** Saving something from the current run so a later step or a later chat can use it.
- **Working memory:** The scratch space for one task. It holds tool results and the plan while the agent works.
- **Conversation memory:** The messages of the current chat. It lets the agent follow words like it and same and that one.
- **Long-term memory:** Facts that survive after the chat ends. A customer profile or the last order are good examples.

> 💡 **Think of It Like This**
> 
> Think of an old tailor near Kote Gate in Bikaner. He keeps a thick register with the measurements of every regular customer. When you walk in he opens your page before you say a word.
> 
> While you talk he remembers that you asked for a shorter collar this time. While he cuts the cloth he makes chalk marks so he does not lose his place. Once the shirt is stitched the chalk is brushed away.
> 
> **The register is long-term memory. What you said in this visit is conversation memory. The chalk marks are working memory. A tailor who forgot all three would measure you from scratch on every visit.**

---

## 2. A Real Story: The Shop Owner Who Repeated Himself

Wholesale namkeen from Bikaner reaches thousands of small shops across Rajasthan. Most of these shops reorder the same things every week.

### 2.1 The Setup

Marudhar Namkeen is a wholesaler in the Bikaner industrial area. It supplies about 600 kirana shops in Churu and Sikar and Nagaur. The company launched a WhatsApp order agent so shop owners could order at any hour. Mahesh Goyal runs Goyal Kirana in Churu. He orders every Monday and his order rarely changes.

### 2.2 What Went Wrong

The first agent sent each message to the model on its own. In week one Mahesh asked to make the moong dal 15 and the agent asked which order he meant. In week two he typed same as last week and had to list every item again. The agent also asked his shop name and GSTIN and transport every single Monday. In week three he asked for the same order plus five cartons of papad. The agent booked only the papad. The truck reached Churu without any bhujia and his shop ran short for a whole week.

![A WhatsApp chat with the order agent. Mahesh asks for his usual order and the agent wants the full item list and then his shop details. In week three he asks for the same order plus 5 cartons of papad and the agent books only the papad. An alert says the bhujia and moong dal were never booked](../images/aad-why-ai-agents-need-memory/order-chat.png)

*Each message was read alone. The agent could not follow a repeat order and dropped most of it.*

### 2.3 Adding Memory

The team gave the agent three kinds of memory. A draft order now lives in conversation memory for the whole chat. A profile and the last order are saved against each phone number in long-term memory. Prices and line totals sit in working memory only while one order is being worked out.

> 💡 **Step by Step**
> 
> - A message arrives from Mahesh's number in week three. The agent reads his profile and his last order from long-term memory.
> - Same as last week is matched to the saved order of 20 cartons of bhujia and 15 of moong dal.
> - The five cartons of papad are added to the draft that lives in conversation memory.
> - His shop details come from the profile so no question is asked.
> - Line totals go into working memory and the agent works out Rs 79,700. That scratch space is cleared after the reply.
> - When the chat ends the new order is saved as the last order for next Monday.

Over three weeks the forgetful agent asked Mahesh 14 questions. Ten of them asked for something he had already said. The agent with memory asked three questions in total and all three were in the very first chat.

---

## 3. What an Agent Loses Without Memory

Forgetting happens at four different time spans. Each one shows up to the user in its own way.

| Forgetting | When It Happens | What the User Sees | Memory That Fixes It |
|---|---|---|---|
| Within one task | A tool result is lost before the task ends | Steps repeated or a total worked out from half the data | Working memory |
| Within one chat | Each message is read alone | Make it 15 gets the reply which order | Conversation memory |
| Within one session | The chat drops and the user comes back ten minutes later | The half filled cart is gone | Short-term memory |
| Across chats | Every new chat starts empty | Shop name and GSTIN asked every week | Long-term memory |

The model never remembers anything by itself in any of these cases. Whatever an agent seems to remember is text that your code saved and passed back in. Memory is a part of the agent that you design and build.

Two things can make this look untrue. Some APIs keep the chat for you. OpenAI's Responses API for example can link a new request to an earlier one with `previous_response_id`. Chat apps such as ChatGPT and Claude also have memory features that recall facts across chats. In both cases the history is saved outside the model and placed back into the context before each call. The model's weights do not change. The context window also has a size limit. So even remembered text has to be chosen with care and cannot simply grow forever.

> **Golden Rule**
> 
> Treat the model as if it has no memory at all. Anything the agent must remember has to be saved by your code and given back to it.

---

## 4. The Kinds of Agent Memory

Each kind of memory covers one time span and gets its own lesson in this module.

![Agent memory splits into working memory that lasts one task and conversation memory that lasts one chat. Short term memory lasts one session. Long term memory lasts for months and splits into episodic memory of what happened and semantic memory of what is true](../images/aad-why-ai-agents-need-memory/kinds.png)

*Four kinds of memory by how long they last. Long-term memory splits into episodes and facts.*

- **Working memory:** Scratch space for the task in hand. The plan and tool results and half done steps live here. See **Working Memory**.
- **Conversation memory:** The messages of the current chat. See **Conversation Memory**.
- **Short-term memory:** Facts gathered in this session such as a cart or filled form fields. They expire once the session ends. See **Short-Term Memory**.
- **Long-term memory:** Facts that last across chats for months. See **Long-Term Memory**.
- **Episodic memory:** A kind of long-term memory that records what happened and when. Mahesh ordered 20 cartons of bhujia on 3 March. See **Episodic Memory**.
- **Semantic memory:** A kind of long-term memory that holds plain facts. Mahesh's shop is in Churu and he pays on 15 days credit. See **Semantic Memory**.

Where these memories are stored and how the right one is found are separate questions. **External Memory Systems** and **Memory Storage and Retrieval** answer them. Agent frameworks follow the same split. In LangGraph for example a checkpointer saves the state of one conversation thread and a store keeps long-term memories that any thread for the same user can read. **Persistent Agent State** covers saving state so a run can resume.

---

## 5. When Memory Hurts

Memory is not free. An agent that remembers the wrong thing can do more harm than one that remembers nothing.

| Risk | What It Looks Like | Where You Will Fix It |
|---|---|---|
| Stale facts | Last Diwali's offer price quoted in January | Handling Stale Information |
| Too much memory | Old notes fill the context and push out the question | Context Window Management and Conversation Summarization |
| Memory that never leaves | Notes from three years ago still shape replies | Memory Pruning and Expiration |
| Wrong facts saved | A guess by the model saved as if it were true | Memory Storage and Retrieval |
| Leaks between users | One shop sees another shop's credit limit | Memory Isolation Between Users |
| Clashing writers | Two agents save different addresses for one shop | Shared Memory in Multi-Agent Systems |

Marudhar Namkeen hit the first risk in its second month. Its agent had saved a Diwali offer of Rs 2,000 a carton and quoted it to shops in January. The team removed prices from memory. Every price now comes from the price list tool on every order.

> **Golden Rule**
> 
> Remember facts about the user. Fetch facts about the world fresh every time.

---

## 6. Four Questions for Every Memory

Before you save anything ask four questions about it. The answers decide which kind of memory it belongs in.

- **What to keep:** Will this help in a later step or a later chat? A shop name helps every week. A greeting never does.
- **Where to keep it:** In the context for this task or in a session store or in a database that lasts.
- **How long to keep it:** A cart may need thirty minutes and a GSTIN may need years. Prices should not be kept at all.
- **Who can see it:** Only this user or the whole team of agents. Mahesh's credit limit must never reach another shop.

The last lesson **Designing a Memory Architecture** answers these four questions for a complete agent.

---

## 7. Build Two Order Agents in Python

This example plays three Mondays of Mahesh's orders against two agents. One reads every message alone. The other keeps working memory and conversation memory and long-term memory.

### 7.1 The Full Code

```python
import re

PRICE = {"bhujia 1 kg": 2150, "moong dal 1 kg": 1980, "papad 500 g": 1400}
SHORT = {"bhujia": "bhujia 1 kg", "moong dal": "moong dal 1 kg", "papad": "papad 500 g"}
ITEM_RE = re.compile(r"(\d+) cartons (bhujia 1 kg|moong dal 1 kg|papad 500 g)")
CHANGE_RE = re.compile(r"make the (bhujia|moong dal|papad) (\d+)")
DETAILS = ["shop", "gstin", "transport"]

WEEKS = [
    [
        ("Order 20 cartons bhujia 1 kg and 10 cartons moong dal 1 kg", {"bhujia 1 kg": 20, "moong dal 1 kg": 10}),
        ("Make the moong dal 15", {"bhujia 1 kg": 20, "moong dal 1 kg": 15}),
    ],
    [("Same as last week", {"bhujia 1 kg": 20, "moong dal 1 kg": 15})],
    [("Same as last week and add 5 cartons papad 500 g", {"bhujia 1 kg": 20, "moong dal 1 kg": 15, "papad 500 g": 5})],
]


def describe(order):
    return " and ".join(f"{q} cartons {item}" for item, q in order.items())


def parse(text):
    return {m.group(2): int(m.group(1)) for m in ITEM_RE.finditer(text)}


def confirm(order):
    total = sum(PRICE[item] * q for item, q in order.items())
    lines = " + ".join(f"{q} {item}" for item, q in order.items())
    return f"{lines} = Rs {total:,}"


class Shopkeeper:
    def __init__(self):
        self.facts = {"shop": "Goyal Kirana Churu", "gstin": "08ABCPG1234K1Z5", "transport": "Shree Balaji Transport Churu"}
        self.wanted = {}
        self.told = set()
        self.asked = 0
        self.repeated = 0

    def say(self, text, wanted):
        self.wanted = wanted
        self.told.add(("items", describe(parse(text))))
        return text

    def answer(self, field):
        value = describe(self.wanted) if field == "items" else self.facts[field]
        self.asked += 1
        if (field, value) in self.told:
            self.repeated += 1
        self.told.add((field, value))
        return value


class NoMemoryAgent:
    def start(self):
        pass

    def handle(self, text, ask):
        asked = []
        order = parse(text)
        if not order:
            asked.append("items")
            order = parse(ask("items"))
        for field in DETAILS:
            asked.append(field)
            ask(field)
        return asked, order

    def finish(self):
        pass


class MemoryAgent:
    def __init__(self):
        self.long_term = {"profile": {}, "last_order": {}}
        self.trace = []

    def start(self):
        self.conversation = {"draft": {}}
        self.trace = []

    def handle(self, text, ask):
        asked = []
        draft = dict(self.conversation["draft"])
        low = text.lower()
        if "same as last week" in low:
            draft = dict(self.long_term["last_order"])
            self.trace.append(("long term", f"last order {describe(draft)}"))
        change = CHANGE_RE.search(low)
        if change:
            draft[SHORT[change.group(1)]] = int(change.group(2))
            self.trace.append(("conversation", f"changed the draft so {change.group(1)} is {change.group(2)}"))
        for item, q in parse(text).items():
            draft[item] = draft.get(item, 0) + q
            if self.conversation["draft"] or "same as last week" in low:
                self.trace.append(("conversation", f"added {q} cartons {item} to the draft"))
        if not draft:
            asked.append("items")
            draft = parse(ask("items"))
        profile = self.long_term["profile"]
        for field in DETAILS:
            if field not in profile:
                asked.append(field)
                profile[field] = ask(field)
        if not asked:
            self.trace.append(("long term", "shop and GSTIN and transport from the profile"))
        working = {item: PRICE[item] * q for item, q in draft.items()}
        self.trace.append(("working", f"line totals {list(working.values())} then cleared"))
        self.conversation["draft"] = draft
        return asked, draft

    def finish(self):
        self.long_term["last_order"] = dict(self.conversation["draft"])


def run(agent):
    shop = Shopkeeper()
    results = []
    for week, messages in enumerate(WEEKS, 1):
        agent.start()
        for text, wanted in messages:
            asked, order = agent.handle(shop.say(text, wanted), shop.answer)
            results.append((week, text, asked, order, order == wanted))
        agent.finish()
    return shop, results


plain_shop, plain = run(NoMemoryAgent())
memory_agent = MemoryAgent()
memory_shop, remembered = run(memory_agent)

for (week, text, asked_a, order_a, ok_a), (_, _, asked_b, order_b, ok_b) in zip(plain, remembered):
    print(f"Week {week}  shop says: {text}")
    for name, asked, order, ok in (("no memory  ", asked_a, order_a, ok_a), ("with memory", asked_b, order_b, ok_b)):
        questions = ", ".join(asked) if asked else "nothing"
        print(f"  {name}  asks {questions}")
        print(f"  {' ' * 11}  books {confirm(order)}{'' if ok else '  WRONG ORDER'}")
    print()

print("Week 3 with memory, where each need was met")
for layer, what in memory_agent.trace:
    print(f"  {layer:<12}  {what}")
print()
print(f"No memory    {plain_shop.asked} questions and {plain_shop.repeated} of them repeated something already said")
print(f"With memory  {memory_shop.asked} questions and {memory_shop.repeated} of them repeated something already said")
```

### 7.2 What You Will See

Save the file as `order_memory.py` and run `python order_memory.py`.

```text
Week 1  shop says: Order 20 cartons bhujia 1 kg and 10 cartons moong dal 1 kg
  no memory    asks shop, gstin, transport
               books 20 bhujia 1 kg + 10 moong dal 1 kg = Rs 62,800
  with memory  asks shop, gstin, transport
               books 20 bhujia 1 kg + 10 moong dal 1 kg = Rs 62,800

Week 1  shop says: Make the moong dal 15
  no memory    asks items, shop, gstin, transport
               books 20 bhujia 1 kg + 15 moong dal 1 kg = Rs 72,700
  with memory  asks nothing
               books 20 bhujia 1 kg + 15 moong dal 1 kg = Rs 72,700

Week 2  shop says: Same as last week
  no memory    asks items, shop, gstin, transport
               books 20 bhujia 1 kg + 15 moong dal 1 kg = Rs 72,700
  with memory  asks nothing
               books 20 bhujia 1 kg + 15 moong dal 1 kg = Rs 72,700

Week 3  shop says: Same as last week and add 5 cartons papad 500 g
  no memory    asks shop, gstin, transport
               books 5 papad 500 g = Rs 7,000  WRONG ORDER
  with memory  asks nothing
               books 20 bhujia 1 kg + 15 moong dal 1 kg + 5 papad 500 g = Rs 79,700

Week 3 with memory, where each need was met
  long term     last order 20 cartons bhujia 1 kg and 15 cartons moong dal 1 kg
  conversation  added 5 cartons papad 500 g to the draft
  long term     shop and GSTIN and transport from the profile
  working       line totals [43000, 29700, 7000] then cleared

No memory    14 questions and 10 of them repeated something already said
With memory  3 questions and 0 of them repeated something already said
```

### 7.3 How the Code Works

1. **WEEKS.** Three Mondays of messages from the shop. Each message comes with the order Mahesh really wants so the result can be checked.
2. **Shopkeeper.** Plays Mahesh. It answers questions and counts the answers that repeat something he said before.
3. **NoMemoryAgent.** Reads each message alone. It asks the shop details every time and cannot follow a request to repeat an order.
4. **MemoryAgent.** Keeps a draft in conversation memory and a profile and last order in long-term memory. Line totals live in working memory for one turn only.
5. **finish.** Runs when a chat ends. The memory agent saves the draft as the last order here.
6. **run.** Plays all three weeks for one agent and records what it asked and what it booked.

### 7.4 Try These Changes Yourself

1. Replace the line inside `finish` of the memory agent with `pass`. Week two now has to ask for the items again and week three books only the papad.
2. Change the transport in `shop.facts` before week three inside `run`. The memory agent still books the old transport because it never asks. This is the stale fact risk.
3. Add a fourth week that says make the papad 8 and see what each agent books in a fresh chat.

---

## 8. Common Mistakes

Most memory problems come from forgetting that the model remembers nothing. A few come from remembering too much.

### 8.1 Mistakes Teams Make

- Assuming the model will recall the last message on its own.
- Sending each message to the agent with no chat history.
- Saving a profile but never reading it before asking the user questions.
- Keeping prices and stock in memory instead of fetching them fresh.
- Saving every word the user says and keeping it forever.
- Letting the model write to memory with no checks on what it writes.

> **Golden Rule**
> 
> Before the agent asks the user anything it must check whether memory already holds the answer.

---

## 9. Interview Questions

Interviewers ask these questions to see whether you understand where agent memory really lives.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Does an LLM remember earlier calls? | No. Each call starts empty. Memory is text your code saves and sends back. |
| What are the main kinds of agent memory? | Working and conversation and short-term and long-term. Long-term splits into episodic and semantic. |
| What is working memory? | Scratch space for one task. It holds tool results and the plan and is cleared after. |
| Why keep prices out of memory? | Prices change. Facts about the world should be fetched fresh every time. |
| What risks does memory bring? | Stale facts and wrong facts and leaks between users and a crowded context. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- The model keeps nothing between calls. Memory is built by your code.
- Agents forget at four time spans. One task and one chat and one session and across chats.
- Each span has its own kind of memory to fix it.
- Long-term memory splits into episodic memory of events and semantic memory of facts.
- Memory brings risks such as stale facts and leaks so every memory needs a reason and a lifetime.

### 10.2 What Comes Next

The shortest lived memory does the most work inside a single task. The next lesson **Working Memory** shows how an agent keeps track of its plan and its tool results while it works.

