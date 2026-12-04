# Single-Agent vs Multi-Agent Architecture

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-single-agent-vs-multi-agent-architecture

A single agent and a team of agents can answer the same question. Inside they work very differently. In a single agent one loop holds every message and every tool. In a multi-agent system the work moves between agents that each see only their own part. That changes where facts can get lost and how much each question costs. It also changes how hard a failure is to trace. **Single-Agent vs Multi-Agent Architecture** compares the two designs part by part so you can see what each one gives up.

![Two rows. A single agent has one loop with one context and every tool and gives an answer. A multi-agent system has agents with their own context and tools and a handover passes work between them before the answer](../images/aad-single-agent-vs-multi-agent-architecture/overview.png)

*One context against many. The handover is where a team can lose facts.*

This lesson lines the two architectures up on control and context and tools and cost. It then looks closely at the place where each one loses information. A Python example runs one long order chat through a single agent and through two kinds of agent team.

---

## 1. Understanding the Two Architectures

These words describe the parts being compared.

- **Single-agent architecture:** One model loop with one context and one list of tools.
- **Multi-agent architecture:** Several agent loops with their own context and tools and a way to pass work between them.
- **Context window:** The amount of text a model can read in one call. It is measured in tokens which are small pieces of words.
- **Context isolation:** Keeping each agent's messages out of the other agents' prompts.
- **Handover record:** The facts one agent passes to the next when work moves.
- **Agent as tool:** A middle design where one agent calls a helper agent the way it calls a tool.

> 💡 **Think of It Like This**
> 
> Think of two tailors in Patiala. One is a master tailor who works alone. He takes the measurements and listens to the customer and cuts and stitches. Everything sits in his head and his head gets crowded in the wedding season.
> 
> The other is a big boutique. The front desk takes the order and the cutter cuts and the embroiderer stitches. Each person has a clear job. The order card that travels with the cloth decides whether the embroiderer knows the colour.
> 
> **The master tailor is a single agent while the boutique is a team of agents. Its order card is the handover record. A card that only says make it like last time is a weak handover.**

---

## 2. A Real Story: The Dupatta in the Wrong Colour

Patiala is famous for phulkari embroidery. Families abroad often order hand stitched dupattas from workshops there for weddings.

### 2.1 The Setup

A phulkari workshop in Patiala took custom orders over WhatsApp. Owner Baljinder Kaur Sidhu wanted an assistant to chat with buyers and send a clean order sheet to the stitchers. Developer Arshdeep Grewal built one agent that held the whole chat and wrote the order at the end.

### 2.2 What Went Wrong

A buyer in Toronto chatted for two days about a dupatta for her daughter's wedding. Her first message asked for mustard yellow with pink thread in the bagh style. Then came dozens of messages about size and courier and payment. The agent kept only the latest part of the chat in its context to stay within its limit. When it wrote the order sheet the colour and the style had fallen out. The model itself could read far more. Arshdeep had set the trim himself to keep each call cheap and fast.

The stitchers used the workshop's usual red base. Three weeks of handwork had to be redone and the dupatta went by rush courier at an extra cost of Rs 6,000.

![The first message with mustard yellow reaches a context that keeps only the latest messages. The first message falls out and the dupatta is stitched in the usual red](../images/aad-single-agent-vs-multi-agent-architecture/lost-colour.png)

*A single agent loses facts when old messages leave its context.*

### 2.3 Trying a Team

Arshdeep split the work between a design agent and an order agent.

> 💡 **Step by Step**
> 
> - The design agent handled colour and style and pattern.
> - The order agent handled size and date and payment.
> - His first version passed a short summary between them. A test showed the colour still went missing.
> - He replaced it with a handover record of named fields such as colour and style.
> - The order agent now started with that record and confirmed every field with the buyer.

---

## 3. The Two Designs Side by Side

The table compares the parts that matter most when you build and run each design.

| Aspect | Single Agent | Multi-Agent |
|---|---|---|
| Who decides the next step | One loop decides every step | A supervisor or the agents decide who acts |
| Context | One window holds everything | Each agent holds only its own part |
| Tools | All tools in one list | A few tools for each agent |
| Where facts get lost | Old messages fall out of the window | At the handover between agents |
| Model calls | Fewer | More because of routing and handovers |
| Debugging | One trace to read | Several traces to join |
| Testing | Test one prompt | Test each agent and every handover |

Neither design is better in general. Each moves the risk to a different place.

---

## 4. Where Context Lives

The biggest difference between the designs is what each model call can see.

- **A single agent sees everything:** That helps when steps depend on each other. It hurts when the chat grows past the window or when unrelated detail distracts the model. Today's models accept from about a hundred thousand to over a million tokens. Even so answers get worse and costlier as the context fills with old detail. So most apps trim or summarise long chats on purpose and that is where facts slip out.
- **A team sees in parts:** Each agent reads a short focused context. Facts that belong to another agent are invisible unless someone passes them on.
- **The handover is the weak joint:** A free text summary keeps whatever its writer thought mattered. Named fields keep what the next agent needs.

![When the design agent finishes it can pass a one line summary that says like her mother's old one and the order agent misses colour and style. Or it passes a handover record with colour and style and pattern and the order agent has every fact](../images/aad-single-agent-vs-multi-agent-architecture/handover.png)

*Splitting does not keep facts safe on its own. The handover record does.*

> **Golden Rule**
> 
> Pass facts between agents as named fields. A one line summary drops whatever its writer thought was minor.

---

## 5. Choosing Between Them

Most teams do not need to pick one design forever. There is a path between the two.

- **Start with a single agent:** Fix memory first with the methods in **Agent Memory and State Management** such as saving key facts outside the chat.
- **Try an agent as a tool:** One agent stays in charge and calls a helper agent for one job. The helper returns a short result and the main context stays clean. The OpenAI Agents SDK supports this directly with the as_tool method on an agent.
- **Move to a full team:** Do it when separate jobs need separate prompts and tools. Design the handover records before you write the agents.

| Your Situation | Likely Fit |
|---|---|
| Short tasks with linked steps | Single agent |
| One side job that floods the context | Agent as a tool |
| Separate jobs with separate tools and owners | Multi-agent |

---

## 6. Compare the Designs in Python

This example runs one order chat of eight messages three ways. First a single agent with a context limit of 60 words. Real limits are far larger but a tiny limit lets eight short messages show the same effect. Next a team that passes a short summary. Last a team that passes a handover record. It counts the words each design reads and lists the facts missing when the order is confirmed. The summary is a scripted stand in for an LLM.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

CONTEXT_LIMIT = 60

CHAT = [
    ("design", "Customer wants a phulkari dupatta in mustard yellow with pink thread."),
    ("design", "She asked for the bagh style that covers the whole cloth."),
    ("design", "She sent a photo of her mother's old bagh for the pattern."),
    ("order", "Length should be 2.5 metres and width 1.1 metres."),
    ("order", "The wedding is on 14 February so delivery must reach Toronto by 5 February."),
    ("order", "She will pay half now by bank transfer and half before dispatch."),
    ("order", "Total price agreed is Rs 18,500 including courier."),
    ("order", "Please confirm the full order before stitching starts."),
]
FACTS = {"colour": "mustard", "style": "bagh", "length": "2.5 metres", "deadline": "5 February", "price": "Rs 18,500"}


def count(texts):
    return sum(len(t.split()) for t in texts)


def window(messages, limit):
    kept = []
    for m in reversed(messages):
        if count(kept + [m]) > limit:
            break
        kept.insert(0, m)
    return kept


def facts_in(texts):
    joined = " ".join(texts)
    return [k for k, v in FACTS.items() if v in joined]


def run_agent(start, messages):
    context, read, largest = list(start), 0, 0
    for text in messages:
        context = window(context + [text], CONTEXT_LIMIT)
        read += count(context)
        largest = max(largest, count(context))
    return context, read, largest


def single_agent():
    return run_agent([], [t for _, t in CHAT])


def llm_summary(texts):
    return ["Customer wants a phulkari dupatta like her mother's old one."]


def structured_handover(texts):
    joined = " ".join(texts)
    colour = re.search(r"in (\w+ \w+) with", joined).group(1)
    style = re.search(r"the (\w+) style", joined).group(1)
    return [f"HANDOVER colour={colour} style={style} pattern=photo of mother's bagh"]


def team(handover):
    design = [t for topic, t in CHAT if topic == "design"]
    order = [t for topic, t in CHAT if topic == "order"]
    _, read1, big1 = run_agent([], design)
    context, read2, big2 = run_agent(handover(design), order)
    return context, read1 + read2, max(big1, big2)


print(f"{'setup':<22} {'words read':<12} {'largest context':<17} missing at the final step")
for name, fn in [("single agent", single_agent),
                 ("team with a summary", lambda: team(llm_summary)),
                 ("team with a handover", lambda: team(structured_handover))]:
    context, read, largest = fn()
    missing = [k for k in FACTS if k not in facts_in(context)]
    print(f"{name:<22} {read:<12} {largest:<17} {', '.join(missing) or 'none'}")
print()
print("order agent context with a handover:")
for line in team(structured_handover)[0]:
    print(f"  {line}")
```

### 6.2 What You Will See

Save the file as phulkari_designs.py and run `python phulkari_designs.py`.

```text
setup                  words read   largest context   missing at the final step
single agent           331          58                colour, style
team with a summary    268          53                colour, style
team with a handover   268          59                none

order agent context with a handover:
  HANDOVER colour=mustard yellow style=bagh pattern=photo of mother's bagh
  Length should be 2.5 metres and width 1.1 metres.
  The wedding is on 14 February so delivery must reach Toronto by 5 February.
  She will pay half now by bank transfer and half before dispatch.
  Total price agreed is Rs 18,500 including courier.
  Please confirm the full order before stitching starts.
```

### 6.3 How the Code Works

1. **CHAT.** Eight messages marked as design or order.
2. **window.** Keeps the latest messages that fit in the limit. It stands in for a model's context limit.
3. **run_agent.** Feeds messages one at a time and counts the words read at each call.
4. **llm_summary and structured_handover.** The two ways to pass design facts to the order agent.
5. **team.** Runs the design agent and then starts the order agent with the handover.

Look at the first two rows. The single agent read the most words and still lost colour and style. The team with a summary read fewer words and lost the same two facts. Only the team with a handover record reached the last step with every fact.

### 6.4 Try These Changes Yourself

1. Raise CONTEXT_LIMIT to 100 and see the single agent keep every fact.
2. Change llm_summary so that it mentions the colour and check what is still missing.
3. Add the delivery city to the handover record and print it.

---

## 7. Common Mistakes

Most mistakes come from thinking a split fixes memory by itself.

### 7.1 Mistakes Teams Make

- Splitting agents to fix a memory problem that a saved fact list would solve.
- Passing free text summaries between agents.
- Testing each agent alone and never the handover.
- Giving a single agent an endless chat with no plan for old messages.
- Forgetting that every handover adds a call and a delay.
- Keeping separate traces that cannot be joined into one run.

> **Golden Rule**
> 
> Test the handover as its own part. Most facts lost in a team are lost between agents and not inside them.

---

## 8. Interview Questions

These questions check whether you can compare the two designs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How does context differ? | A single agent holds everything in one window. Each agent in a team holds only its part. |
| Where does a single agent lose facts? | When old messages fall out of its window. |
| Where does a team lose facts? | At the handover between agents. |
| How should facts pass between agents? | As named fields in a handover record. |
| What is an agent as a tool? | A helper agent called like a tool by one agent that stays in charge. |
| Which design costs more calls? | The multi-agent design because of routing and handovers. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A single agent has one loop and one context and every tool.
- A team splits context and tools and adds handovers.
- Single agents lose old messages. Teams lose facts at handovers.
- Pass named fields between agents and test the handover.
- An agent as a tool sits between the two designs.

### 9.2 What Comes Next

A team works only when each agent knows its job. The next lesson **Agent Roles and Responsibilities** shows how to define them.

