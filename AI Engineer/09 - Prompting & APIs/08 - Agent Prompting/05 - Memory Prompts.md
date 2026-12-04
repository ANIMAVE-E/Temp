# Memory Prompts

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/memory-prompts

The previous lesson covered routing prompts. This lesson covers memory prompts. They take memory instructions from Module 5 and use them inside an agent's multi-step run. The agent deliberately records what matters so far and carries it forward to the next step.

![A long multi-step agent task given a memory prompt tracking what matters so far resulting in the agent staying consistent across many steps](../images/memory-prompts/1785884567550-355525230.png)

*This is exactly what memory prompts provide for an agent: deliberately tracking what matters across a long task keeping behavior consistent step after step.*

---

## 1. Introduction

### 1.1 What is it?

A model has no memory between calls. Each API call sees only the tokens you send. Agent memory is therefore something your code builds. It stores key facts and decisions and finished steps and puts a compact version of them into the prompt of every new step.

Memory prompts are the two prompts around that store. A read prompt shows the memory to the model and tells it how to use it. A write prompt asks the model to pull out what is worth remembering from the latest step or message.

### 1.2 Why does it exist?

Without memory an agent treats each step as if it were the first. It looks up the same order twice and asks the user for details they already gave. It also contradicts a decision it made five steps ago. Simply resending the full history fixes this only for short tasks. Long histories become slow and expensive and the important facts get buried.

### 1.3 Why should you learn it?

Any agent that runs more than a handful of steps or talks to the same user across sessions needs a memory design. Deciding what to store and how to show it and when to forget it is a core agent engineering skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone working through a long multi-day project keeps notes on key decisions and findings so far rather than starting from scratch each day. Memory prompts give an agent that same running set of notes across a long task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A delivery support agent looked up the same order three times in one chat. Each step only saw the last user message. Worse it once sent a replacement to the old Indore address after the customer had asked for Bhopal. The team added a structured memory with keyed facts such as delivery_city and a list of finished steps. Repeat lookups stopped and the newest address replaced the old one instead of sitting next to it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Memory instructions in Module 5 told a chat assistant what to remember about a user. Agent memory prompts apply the same discipline to the agent's task state. That state is the facts found and the decisions made and the steps done across many tool calls.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent memory | Key facts decisions and progress carried forward across an agent's steps |
| Short term memory | State for the current task or conversation such as a scratchpad or recent messages |
| Long term memory | Facts kept across sessions such as user preferences stored in a database |
| Memory write | Extracting what is worth remembering from a step and saving it |
| Memory injection | Including relevant memory content in the prompt for a new step |
| Summarisation | Compressing older memory into a shorter note to save context |

### 3.2 Fundamental principles

Stateless steps forget what happened before. Memory prompts carry key facts forward deliberately. Good memory is selective and structured and current. It keeps only what later steps need. It stores facts under keys so a new value replaces the old one. And it lets the newest information win when sources disagree.

![Stateless steps having each step forget what happened before compared with memory prompts carrying key facts forward deliberately](../images/memory-prompts/1785884570114-9647318.png)

*This comparison shows exactly why deliberate memory management matters for an agent handling a genuinely long multi-step task.*

### 3.3 Important components

- A memory store such as a Python object for one run or a database for long term memory.
- A write step that records facts and decisions and finished steps after each action.
- A read step that formats memory compactly and injects it into each new prompt.
- Instructions on how to use memory such as do not redo finished steps and trust the latest message over old memory.
- A size limit with summarisation or trimming of older entries.
- Rules about what must never be stored such as passwords or full card numbers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide what facts matter for later steps.
> - Maintain a running memory of key facts.
> - Include relevant memory in each new step's prompt.
> - The agent stays consistent and informed across the whole task.

### 4.2 Internal processing

The model only knows what is in its context window for this call. When your code injects a memory block the model treats it like any other context. Clear labels such as facts and done and recent notes help it use each part correctly. Putting the memory block in a stable position near the top of every step prompt also helps prompt caching. The unchanging prefix can be reused between calls.

Research systems show the range of designs. Generative Agents by Park and others (2023) kept a memory stream and retrieved entries by recency and importance and relevance. MemGPT by Packer and others (2023) let the model move information between a small in-context memory and an external store through function calls.

![Deciding what facts matter for later steps maintaining a running memory including relevant memory in each new step agent staying consistent across the whole task](../images/memory-prompts/1785884571761-138223824.png)

*This flow is exactly the deliberate process behind keeping an agent's behavior coherent across a genuinely long multi-step task.*

### 4.3 Data flow

Data flows in a loop. After each step the write side records new facts and outcomes. Before the next step the read side selects and formats relevant memory into the prompt. When memory grows past a limit the oldest notes are summarised. For long term memory the store is a database or vector index and the read side retrieves only the entries related to the current request.

An agent typically needs to remember key facts discovered so far and decisions already made. It also needs its progress against the overall plan.

![What an agent typically needs to remember including key facts discovered so far decisions already made and progress against the overall plan](../images/memory-prompts/1785884573603-65098190.png)

*Tracking all three of these together is exactly what keeps an agent from losing important context as a task grows longer.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A long-running agent task with many steps maintains and updates a running memory each step. Relevant memory gets injected into each new step's prompt keeping the agent behaving consistently across the entire task.

![A long-running agent task with many steps running memory maintained and updated each step relevant memory injected into each new step agent behaving consistently across the entire task](../images/memory-prompts/1785884575123-913835627.png)

*This end-to-end view is exactly how memory prompts keep a long agent task coherent step after step rather than starting fresh each time.*

### 5.2 Component interaction

- The next lesson covers multi-step reasoning which chains several reasoning stages within an agent.
- This connects directly to memory instructions in Module 5 applied here to an agent's task state.
- It also connects to planning prompts earlier in this module since memory tracks progress against that plan.
- Context window optimization in Module 6 gives the techniques for keeping memory within budget.

### 5.3 Scalability considerations

As a task grows longer memory can grow large. Context window optimization from Module 6 is directly relevant here. For long term memory across many users keep memory in a database keyed by user and retrieve only a few relevant entries per request.

### 5.4 Where it fits in production

Production agent systems handling genuinely long or complex tasks maintain deliberate memory management as a core part of their execution loop.

---

## 6. Examples

### 6.1 Beginner example

An agent records which sources it has already checked so it does not check the same one twice during a research task.

```python
sources = ["rbi.org.in", "npci.org.in", "rbi.org.in", "news-site.com"]
checked = set()

for source in sources:
    if source in checked:
        print(f"skip {source}: already checked")
        continue
    print(f"check {source}")
    checked.add(source)

print("memory:", sorted(checked))
```

```text
check rbi.org.in
check npci.org.in
skip rbi.org.in: already checked
check news-site.com
memory: ['news-site.com', 'npci.org.in', 'rbi.org.in']
```

### 6.2 Intermediate example

Keyed facts fix the stale memory problem. The write prompt asks the model to return only new or changed keys and code merges them. The model's reply is simulated here as a JSON string.

```python
import json

memory = {"customer_name": "Riya", "delivery_city": "Indore"}

model_update = '{"delivery_city": "Bhopal", "preferred_slot": "evening"}'

update_prompt = (
    "Current memory as JSON:\n" + json.dumps(memory) + "\n\n"
    "New message: Please send it to my Bhopal address instead, evenings work best.\n"
    "Return JSON with only the keys that are new or changed."
)
print(update_prompt)
print()

memory.update(json.loads(model_update))
print("memory after update:", memory)
```

```text
Current memory as JSON:
{"customer_name": "Riya", "delivery_city": "Indore"}

New message: Please send it to my Bhopal address instead, evenings work best.
Return JSON with only the keys that are new or changed.

memory after update: {'customer_name': 'Riya', 'delivery_city': 'Bhopal', 'preferred_slot': 'evening'}
```

Because delivery_city is a key the new city replaces Indore. A plain list of sentences would hold both cities and leave the model to guess which is current.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A multi-step research agent keeps a running memory of key findings and the sources already checked. It feeds a short summary of that memory into each new search step. This avoids repeat searches across a task of dozens of steps and keeps the final report consistent with earlier findings.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a fuller agent memory with keyed facts and finished steps and recent notes. Older notes roll into a summary when there are too many. The summarise function simply joins old notes so the file runs offline. In production it would be a short model call that compresses them.

```python
import json


class AgentMemory:
    def __init__(self, max_notes=3):
        self.facts = {}
        self.done_steps = []
        self.notes = []
        self.summary = ""
        self.max_notes = max_notes

    def set_fact(self, key, value):
        self.facts[key] = value

    def mark_done(self, step, outcome):
        self.done_steps.append(f"{step}: {outcome}")

    def add_note(self, note):
        self.notes.append(note)
        if len(self.notes) > self.max_notes:
            old = self.notes[:-self.max_notes]
            self.notes = self.notes[-self.max_notes:]
            self.summary = summarise(self.summary, old)

    def as_context(self):
        return (
            "<memory>\n"
            f"facts: {json.dumps(self.facts)}\n"
            f"done: {self.done_steps or 'nothing yet'}\n"
            f"summary of older notes: {self.summary or 'none'}\n"
            f"recent notes: {self.notes}\n"
            "</memory>"
        )


def summarise(previous, old_notes):
    return " | ".join([previous] + old_notes if previous else old_notes)


def build_step_prompt(goal, step, memory):
    return (
        f"Goal: {goal}\n"
        f"{memory.as_context()}\n"
        "Use the memory. Do not redo steps listed under done. "
        "If memory and the latest user message disagree, trust the latest message.\n"
        f"Current step: {step}"
    )


if __name__ == "__main__":
    goal = "Resolve the customer's late delivery complaint."
    memory = AgentMemory(max_notes=2)
    memory.set_fact("order_id", "48213")
    memory.mark_done("order_lookup", "shipped 2 days ago, in transit")
    for note in ["customer is polite", "customer travelling on Friday", "wants delivery before Friday"]:
        memory.add_note(note)
    memory.set_fact("delivery_city", "Bhopal")

    print(build_step_prompt(goal, "Draft a reply with the expected delivery date.", memory))
```

Running it prints:

```text
Goal: Resolve the customer's late delivery complaint.
<memory>
facts: {"order_id": "48213", "delivery_city": "Bhopal"}
done: ['order_lookup: shipped 2 days ago, in transit']
summary of older notes: customer is polite
recent notes: ['customer travelling on Friday', 'wants delivery before Friday']
</memory>
Use the memory. Do not redo steps listed under done. If memory and the latest user message disagree, trust the latest message.
Current step: Draft a reply with the expected delivery date.
```

### 7.2 Code explanation

- facts is a dictionary so set_fact replaces old values instead of piling them up.
- done_steps records each finished step with its outcome. The step prompt tells the model not to redo them.
- add_note keeps only the last max_notes notes. Older ones are folded into summary so memory stays bounded.
- With max_notes set to 2 the first note moved into the summary after the third note arrived.
- as_context wraps everything in a memory tag with labelled parts so the model can tell memory apart from instructions.
- build_step_prompt adds two rules. Do not redo finished steps and trust the latest message over old memory.

### 7.3 Best coding practices

- Store facts under keys so updates replace stale values.
- Record finished steps with outcomes and not only their names.
- Bound memory size and summarise older entries.
- Never store secrets or sensitive personal data unless a later step truly needs them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph checkpointers save a thread's state between steps and turns for short term memory. The LangGraph Store keeps long term memories across threads.
- Mem0 and Letta (the project that grew out of MemGPT) are open source libraries focused on agent memory.
- Vector databases such as Chroma or FAISS can index memories so only relevant ones are retrieved.

### 8.2 Frameworks

LangGraph models agent state explicitly as a typed state object passed between nodes. That makes memory a first class part of the graph. The OpenAI Agents SDK offers session objects that store conversation history across runs.

### 8.3 Tools

Tracing tools such as LangSmith or Langfuse show the exact prompt of each step including the injected memory. That lets you see what the agent knew when it made a decision.

### 8.4 When to use each

Use deliberate memory prompts for any genuinely long or multi-step agent task. Short single-step tasks may not need explicit memory management at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Deliberate memory keeps an agent's behavior consistent and avoids redundant repeated work.
- It gives the agent access to relevant earlier context exactly when a new step needs it.

### 9.2 Drawbacks

- Unmanaged memory can grow large over a long task consuming significant context window budget.
- Deciding what genuinely counts as relevant memory takes real design effort.

### 9.3 Trade-offs

Memory prompts trade some added design and management effort for meaningfully more consistent non-redundant agent behavior across long tasks.

### 9.4 Common mistakes

- Not maintaining any memory at all letting an agent repeat work or lose track of earlier decisions.
- Letting memory grow unbounded without summarization or trimming wasting context window budget.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice maintains deliberate filtered memory for any agent task expected to run more than a few steps.

### 10.2 Optimization techniques

Summarize or trim older memory content for genuinely long tasks keeping only what remains relevant to upcoming steps.

### 10.3 Performance recommendations

Test agent behavior specifically on longer tasks confirming memory management continues to work well as task length grows.

---

## 11. Real Company Usage

### 11.1 OpenAI

ChatGPT has a memory feature that saves facts users share such as preferences and uses them in later chats. Users can view and delete saved memories.

### 11.2 Anthropic

Claude Code reads CLAUDE.md memory files at the start of a session so project conventions carry over between sessions. Anthropic's API also offers a memory tool that lets Claude store and read files in a memory directory that your application controls.

### 11.3 LangChain

LangGraph documents short term memory through checkpointers and long term memory through its Store interface with namespaces per user.

### 11.4 Letta

Letta grew out of the MemGPT research project. It builds agents that manage their own in-context memory blocks and an external archival store.

### 11.5 Research

Generative Agents (Park and others 2023) and MemGPT (Packer and others 2023) are widely cited designs for agent memory retrieval and management.

### 11.6 Production architecture

A typical production agent architecture keeps short term task state in a checkpointed state object and long term user memory in a database. It retrieves and injects only relevant entries and summarises or expires old ones.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small agent memory system that tracks key facts across several steps of a task and injects relevant memory into each new step's prompt.

### 12.2 Step-by-step implementation

1. Define a multi-step task needing information from earlier steps.
2. Implement a simple memory tracking mechanism.
3. Inject memory into each new step's prompt.
4. Confirm later steps correctly reference earlier facts.

### 12.3 Production-ready approach

A production-ready approach maintains filtered relevant memory summarizes it for long tasks and tests consistency specifically on longer agent workflows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent repeating an earlier step because that step's outcome was never recorded. Another is stale memory. An old value stays next to a new one and the model uses the old one. A third is memory leaking across users when long term memory is not namespaced by user id.

### 13.2 Debugging techniques

When an agent seems to repeat work check whether the relevant outcome was actually captured in memory and correctly injected into later steps.

### 13.3 Monitoring

Monitor memory size over the course of long tasks watching for unbounded growth that could eventually hit context window limits.

### 13.4 Logging

Log the memory state at each step making it easy to trace exactly what the agent knew when it made a given decision.

### 13.5 Security

Exclude sensitive information from long lived agent memory unless a later step truly needs it. Follow the same principles as memory instructions in Module 5. Namespace long term memory by user and let users see and delete what is stored. Treat stored memory written from user messages as untrusted input since an attacker can try to plant instructions in it.

### 13.6 Cost optimization

Keep memory focused and summarized where needed since unmanaged growth directly increases the token cost of every subsequent step.

---

## 14. Summary

### 14.1 Key takeaways

- Memory prompts deliberately track key facts decisions and progress across an agent's multi-step task.
- They keep an agent's behavior consistent and avoid redundant repeated work.
- Memory should be filtered and summarized for genuinely long tasks to manage context window budget.

### 14.2 Important points to remember

- Track only genuinely relevant facts decisions and progress.
- Summarize or trim memory for long-running tasks.
- The next lesson covers multi-step reasoning chaining several reasoning stages within an agent.

### 14.3 Quick revision

Memory prompts deliberately track key facts decisions and progress across an agent's multi-step task keeping its behavior consistent and non-redundant. The next lesson covers multi-step reasoning chaining several reasoning stages within an agent.

