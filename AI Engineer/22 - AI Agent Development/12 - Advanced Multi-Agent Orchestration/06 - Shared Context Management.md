# Shared Context Management

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-shared-context-management

Agents in a team need some common ground. They must agree on the order and the customer and the decisions already made. The easy way is one shared notepad where every agent writes everything. That notepad soon fills with guesses and raw documents and old notes. Every agent reads all of it and a guess written by one agent is read as fact by another. **Shared context management** keeps the common ground clean. Each entry says whether it is a fact or a note and where it came from. Each agent reads a view with only the confirmed facts it needs.

![A shared context holds facts and notes and decisions. A payment view and a quality view and a transport view each pass only confirmed facts to their agent](../images/aad-shared-context-management/overview.png)

*One store and several views. Each agent sees what its job needs.*

This lesson covers what belongs in shared context and how to label it. It then covers views for each agent and keeping the store small. A Python example then pays a farmer from the whole notepad and from a payment view.

---

## 1. Understanding Shared Context

These words describe the common ground between agents.

- **Shared context:** The information several agents rely on for one job.
- **Fact:** An entry confirmed by a trusted source such as the customer or a system of record.
- **Note:** A guess or remark that has not been confirmed.
- **Source:** Who added the entry.
- **View:** The part of the shared context one agent is shown.
- **Compaction:** Replacing old or raw entries with short confirmed summaries.

> 💡 **Think of It Like This**
> 
> Think of a commission agent's shop in the Hapur grain market. Everything said about a deal used to go into one register. That meant prices and gossip and guesses about what the farmer wanted.
> 
> The new munim keeps confirmed facts in the main register with the farmer's signature. Guesses go on a slip until someone checks them. The cashier is shown only the payment page.
> 
> **The main register holds the facts and the slips hold the notes. A farmer's signature is the source and the payment page is the cashier's view.**

---

## 2. A Real Story: The Cheque Nobody Asked For

Hapur near Delhi has one of the busiest grain markets in western Uttar Pradesh. Farmers sell wheat and mustard there through commission agents.

### 2.1 The Setup

A commission agent's firm in Hapur ran each sale through a buying agent and a quality agent and a transport agent and a payment agent. Owner Vinod Garg wanted farmers paid the same day. Developer Shalu Tyagi gave the agents one shared notepad. Each agent wrote whatever it learned and read the whole notepad before acting.

### 2.2 What Went Wrong

A farmer named Rampal sold 42 quintals of mustard. The buying agent wrote that he probably wanted a cheque like last year. Later Rampal said clearly that he wanted a bank transfer to his account. The payment agent read the notepad from the top and found the cheque line first.

A cheque for Rs 2,48,640 was made out. Rampal had already left for his village 40 km away. He had to come back the next day to collect it and the bank took three more days to clear it. The notepad had also grown to a long page per sale because the full lab sheet was pasted in.

![The buying agent's guess says probably cheque. It goes into one notepad with everything mixed. The payment agent reads cheque and the farmer travels back for a cheque](../images/aad-shared-context-management/guess-as-fact.png)

*A guess written in the same place as facts was read as a fact.*

### 2.3 Cleaning the Shared Context

Shalu kept one store for each sale and changed what went into it.

> 💡 **Step by Step**
> 
> - Every entry was marked as a fact or a note with its source.
> - Only entries from the farmer or a system of record counted as confirmed facts.
> - Each agent read a view with confirmed facts tagged for its job.
> - Raw documents like the lab sheet were stored apart and only their key result was added.
> - Notes stayed visible to people reviewing the sale but never reached the payment agent.

---

## 3. What Goes in Shared Context

Shared context should hold what several agents need to agree on.

| Belongs In Shared Context | Keep Elsewhere |
|---|---|
| Confirmed facts about the job | Raw documents and full tool outputs |
| Decisions already made | An agent's private reasoning |
| Open questions waiting for an answer | Data only one agent needs |
| Notes clearly marked as unconfirmed | Old drafts that were replaced |

![Each entry carries its kind as fact or note and its source and whether it is confirmed and tags for who needs it](../images/aad-shared-context-management/entry.png)

*Four labels turn a notepad into something agents can trust.*

---

## 4. Views for Each Agent

A view is a filter over the shared context. It is built in code for each agent.

- **Filter by tag:** Show only entries tagged for the agent's job.
- **Filter by status:** Agents that act on money or safety see only confirmed facts.
- **Order by trust:** Put confirmed facts before notes when notes must be shown.
- **Keep it small:** A short view costs less and leaves less room for distraction.

Frameworks give you the same idea under other names. In LangGraph for example a subgraph or a node can work on its own smaller state schema and the parent passes in only the fields it needs. Whatever the tool the rule is the same. The view is built by code and the agent never decides for itself what it is allowed to read.

> **Golden Rule**
> 
> Never let a note reach an agent that acts on money as if it were a fact. Show acting agents confirmed facts only.

---

## 5. Keeping the Store Small

Shared context grows with every step. Without care it becomes the long prompt problem again.

- **Compact raw material:** Keep the lab sheet in storage and put its key result in the context.
- **Replace and not append:** A corrected fact replaces the old one with a note of the change.
- **Close questions:** When an open question is answered turn it into a fact and remove the question.
- **Link to sources:** Store a pointer to the full document for people who need it.
- **Promote with a check:** A note becomes a fact only when a trusted source confirms it. The entry then records that new source.

These ideas extend **Shared State vs Isolated State**. That lesson was about who may write each field. This one is about what is worth sharing and who sees it.

---

## 6. Build Agent Views in Python

This example stores six entries for one mustard sale. The payment agent pays once from the whole notepad and once from its view. It also prints the size of the quality and transport views. The payment agent is a stand in that takes the first payment mode it finds.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

CONTEXT = [
    {"kind": "fact", "source": "farmer", "confirmed": True, "tags": ["payment", "transport"],
     "text": "Farmer Rampal sold 42 quintals of mustard at Rs 5,920 a quintal."},
    {"kind": "fact", "source": "quality agent", "confirmed": True, "tags": ["quality"],
     "text": "Moisture is 7.5 percent which is within the limit of 8."},
    {"kind": "note", "source": "buying agent", "confirmed": False, "tags": ["payment"],
     "text": "Farmer probably wants payment by cheque like last year."},
    {"kind": "fact", "source": "farmer", "confirmed": True, "tags": ["payment"],
     "text": "Pay by bank transfer to the account ending 4417."},
    {"kind": "raw", "source": "quality agent", "confirmed": True, "tags": ["quality"],
     "text": ("Lab sheet 118: sample drawn from bags 3 and 17 and 29 at 11:40 AM. Oil content 39.2 percent. "
              "Foreign matter 1.1 percent. Damaged seed 0.8 percent. Moisture by oven method 7.5 percent. "
              "Tester signature on file. Machine calibrated on 2 March.")},
    {"kind": "fact", "source": "transport agent", "confirmed": True, "tags": ["transport"],
     "text": "Truck UP-37 leaves the mandi at 4 PM."},
]


def words(entries):
    return sum(len(e["text"].split()) for e in entries)


def payment_agent(entries):
    for e in entries:
        m = re.search(r"by (cheque|bank transfer)", e["text"])
        if m:
            return m.group(1), e
    return None, None


def view(entries, tag):
    return [e for e in entries if tag in e["tags"] and e["kind"] == "fact" and e["confirmed"]]


amount = 42 * 5920
for name, entries in [("whole shared notepad", CONTEXT), ("payment view", view(CONTEXT, "payment"))]:
    mode, used = payment_agent(entries)
    print(f"== {name}")
    print(f"  words read   {words(entries)}")
    print(f"  pays Rs {amount:,} by {mode}")
    print(f"  taken from   {used['kind']} by {used['source']}{'' if used['confirmed'] else ' (not confirmed)'}")
    print()
for tag in ["quality", "transport"]:
    v = view(CONTEXT, tag)
    print(f"{tag:<9} view  {len(v)} entries  {words(v)} words")
```

### 6.2 What You Will See

Save the file as mandi_context.py and run `python mandi_context.py`.

```text
== whole shared notepad
  words read   91
  pays Rs 248,640 by cheque
  taken from   note by buying agent (not confirmed)

== payment view
  words read   21
  pays Rs 248,640 by bank transfer
  taken from   fact by farmer

quality   view  1 entries  11 words
transport view  2 entries  20 words
```

### 6.3 How the Code Works

1. **CONTEXT.** Six entries with a kind and source and confirmed flag and tags.
2. **payment_agent.** The stand in agent. It takes the first payment mode it reads.
3. **view.** Keeps confirmed facts with the agent's tag and drops notes and raw material.
4. **The report.** Shows the words read and the payment mode and where it came from.

Look at the two payment runs. From the whole notepad the agent read 91 words and paid by cheque from an unconfirmed note. From its view it read 21 words and paid by bank transfer from the farmer's own fact. The quality view held one short entry instead of the full lab sheet.

### 6.4 Try These Changes Yourself

1. Move the bank transfer entry above the note and see the notepad run change.
2. Change the note into a confirmed fact by mistake (kind fact and confirmed True) and see the payment view pay by cheque. Labels protect you only when they are set honestly.
3. Add a decision entry for the truck time and show it in the transport view.

---

## 7. Common Mistakes

Shared context goes wrong slowly as more agents write to it.

### 7.1 Mistakes Teams Make

- Mixing guesses and facts in one list with no labels.
- Showing every agent the whole shared context.
- Pasting raw documents into the shared context.
- Appending corrections instead of replacing old facts.
- Recording entries without their source.
- Letting agents that move money act on notes.

> **Golden Rule**
> 
> Record a source with every entry. An entry with no source cannot be trusted or traced.

---

## 8. Interview Questions

These questions check whether you can manage context across agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is shared context? | The information several agents rely on for one job. |
| How do you separate facts from guesses? | Label each entry as a fact or a note with its source. |
| What is a view? | The filtered part of the shared context one agent sees. |
| Which agents should see only confirmed facts? | Agents that act on money or safety. |
| What should happen to raw documents? | Store them apart and add only their key result. |
| How do you keep the store small? | Compact raw material and replace corrected facts. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Label every entry as fact or note with its source.
- Build a view for each agent from tags and status.
- Acting agents see confirmed facts only.
- Keep raw documents out and link to them.
- Replace corrected facts and close answered questions.

### 9.2 What Comes Next

Views decide what agents see. The next lesson **Agent Communication Protocols** covers the rules for how they exchange it.

