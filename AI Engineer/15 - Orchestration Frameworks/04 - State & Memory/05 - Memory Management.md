# Memory Management in MCP

*AI Engineer › Orchestration Frameworks › State & Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/memory-management

The previous lesson covered context synchronization. This lesson covers memory management examining how a system deliberately decides what context to keep and what to let go of as a conversation grows.

![Growing context deciding what to keep or forget fitting within the window](../images/memory-management/1785828288818-115280248.png)

*Memory management is exactly this: making deliberate decisions about what stays and what gets dropped as context keeps accumulating.*

---

## 1. Introduction

### 1.1 What is it?

Memory management is the set of rules a host uses to decide which context the model sees on each call. Some things stay word for word. Some are squeezed into a summary. Some are pinned because they must never be lost. The rest is dropped or moved to long term storage where it can be fetched again when needed.

In MCP the host makes these decisions because it owns the conversation. Tool results from servers are often the biggest items in the context. A single database query or file read can be thousands of tokens. So memory management covers both chat turns and tool output.

### 1.2 Why does it exist?

Every model has a fixed context window measured in tokens. Long chats and large tool results fill it quickly. Even before the limit each extra token adds cost and delay and very long inputs can make models pay less attention to details in the middle. Something has to decide what stays.

### 1.3 Why should you learn it?

Good memory management is what lets a long running assistant stay accurate and affordable. Bad memory management shows up as an agent that forgets the user's budget after twenty messages or a bill that grows with every turn or a request that fails because it is over the limit.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person remembers the general gist of a conversation from last month while forgetting the exact wording but still recalls yesterday's conversation in vivid detail. Memory management gives an AI application this same kind of graceful deliberate forgetting.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A long-running coding assistant session cannot keep every single file and message verbatim forever so it needs a deliberate strategy for what stays fully detailed and what gets summarized or dropped.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without deliberate memory management a system either crashes into the context window limit unexpectedly or arbitrarily drops information that might actually still matter.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token budget | The number of tokens you allow for history inside the model's context window |
| Recency | Keeping the most recent turns word for word |
| Relevance | Keeping context because it matters to the current task no matter how old it is |
| Pinned fact | A fact such as a budget or an allergy that is always kept |
| Rolling summary | A short text that replaces older turns and is updated each time more turns are folded in |
| Tiered memory | Working memory for the current turn plus short term recent turns plus long term summaries or stored facts |

### 3.2 Fundamental principles

Common memory management strategies include prioritizing recency prioritizing relevance and summarizing older content instead of dropping it entirely.

![Recency keeping recent context relevance keeping important context and summarization compressing old context](../images/memory-management/1785828290681-93728028.png)

*These are exactly the main strategies available for deciding what to keep and what to let go of as context accumulates.*

### 3.3 Important components

- Recency-based retention covered in this lesson as the simplest common strategy.
- Relevance-based retention covered here as a more nuanced approach.
- Tiered memory covered here as a structured way to combine multiple strategies.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - After each turn the host counts the tokens it would send.
> - If the count is above the budget it takes the oldest turns beyond the last few.
> - It folds those turns into the rolling summary and removes them from the list.
> - Pinned facts and the system prompt are always kept.
> - Large tool results are cut to the part that matters or stored and replaced by a short reference.
> - The next model call gets the system prompt and pinned facts and summary and recent turns.

### 4.2 Internal processing

A tiered memory approach organizes information into working memory for the current turn short-term memory for recent turns and long-term memory as summarized history.

![Working memory for the current turn short-term memory for recent turns and long-term memory as summarized history](../images/memory-management/1785828292322-916576371.png)

*This tiered structure is exactly how many production systems combine recency and summarization into one coherent memory management approach.*

### 4.3 Data flow

Forgetting too aggressively risks losing genuinely important information while forgetting too conservatively risks overflowing the context window and the right balance sits between these two extremes.

![Forgetting too aggressively and forgetting too conservatively both needing balance](../images/memory-management/1785828293859-103183616.png)

*This balance is exactly the core tension every memory management strategy needs to navigate carefully.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host's memory manager decides what reaches the AI model directly while offloading less immediately relevant content to long-term storage.

![A host memory manager deciding what reaches the AI model offloading content to long-term storage](../images/memory-management/1785828295432-134561637.png)

*This end-to-end view is exactly how memory management fits within the broader architecture actively curating what the AI model actually sees.*

### 5.2 Component interaction

- The next lesson covers context security protecting sensitive information within managed context.
- Context compression earlier in this module covers summarizing and shrinking text in more depth. Memory management decides when and where to apply it.
- Context persistence earlier in this module is where long term memory is stored between sessions.

### 5.3 Scalability considerations

Effective memory management becomes increasingly important as sessions grow longer since unmanaged growth would otherwise inevitably hit the context window limit.

### 5.4 Where it fits in production

Every production application supporting long-running conversations relies on deliberate memory management to stay coherent and within budget.

---

## 6. Examples

### 6.1 Beginner example

The simplest strategy keeps the system prompt and then walks back from the newest message until a token budget is used up. Tokens are counted with tiktoken. The +4 per message is a rough allowance for the role markers each message adds.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")


def tokens(message: dict) -> int:
    return len(enc.encode(message["content"])) + 4


def keep_recent(messages: list[dict], budget: int) -> list[dict]:
    system, rest = messages[0], messages[1:]
    kept, used = [], tokens(system)
    for message in reversed(rest):
        if used + tokens(message) > budget:
            break
        kept.append(message)
        used += tokens(message)
    return [system] + kept[::-1]


chat = [{"role": "system", "content": "You are a helpful tutor for Class 12 physics."}]
for i in range(1, 9):
    chat.append({"role": "user", "content": f"Question {i}: explain topic {i} of electrostatics in simple words"})
    chat.append({"role": "assistant", "content": f"Answer {i}: a short explanation of topic {i}"})

trimmed = keep_recent(chat, budget=120)
print("before:", len(chat), "messages,", sum(map(tokens, chat)), "tokens")
print("after: ", len(trimmed), "messages,", sum(map(tokens, trimmed)), "tokens")
print("oldest kept:", trimmed[1]["content"])
```

```text
before: 17 messages, 287 tokens
after:  7 messages, 117 tokens
oldest kept: Question 6: explain topic 6 of electrostatics in simple words
```

### 6.2 Intermediate example

LangChain ships the same idea as trim_messages in langchain_core. strategy last keeps the newest messages. include_system keeps the system prompt. start_on human makes sure the kept history starts with a user message which many chat APIs expect.

```python
from langchain_core.messages import AIMessage, HumanMessage, SystemMessage, trim_messages
from langchain_core.messages.utils import count_tokens_approximately

history = [SystemMessage("You are a cooking assistant for Indian home cooks.")]
for dish in ["poha", "upma", "dosa", "rajma", "biryani"]:
    history.append(HumanMessage(f"How do I make {dish} for four people?"))
    history.append(AIMessage(f"Here is a simple {dish} recipe with exact quantities."))

trimmed = trim_messages(
    history,
    max_tokens=80,
    strategy="last",
    token_counter=count_tokens_approximately,
    include_system=True,
    start_on="human",
)
for message in trimmed:
    print(f"{message.type:6} {message.content}")
```

```text
system You are a cooking assistant for Indian home cooks.
human  How do I make biryani for four people?
ai     Here is a simple biryani recipe with exact quantities.
```

count_tokens_approximately is a fast estimate. Pass a model's own token counter when you need exact numbers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production customer support assistant retains the full detail of the last five exchanges while summarizing everything earlier into a compact background note keeping the conversation coherent without ever overflowing its context window.

---

## 7. Code Implementation

### 7.1 Complete implementation

This memory manager combines three strategies. A pinned fact is always kept. Recent turns stay word for word. Older turns are folded into a rolling summary when the token count goes over budget. The summarizer here is a simple function so the file runs offline. In a real app you would call a small model to write the summary.

```python
from dataclasses import dataclass, field
from typing import Callable

import tiktoken

enc = tiktoken.get_encoding("o200k_base")


def count(text: str) -> int:
    return len(enc.encode(text))


def simple_summarizer(previous: str, old: list[dict]) -> str:
    asks = [m["content"].split("?")[0] for m in old if m["role"] == "user"]
    return "; ".join(([previous] if previous else []) + asks)


@dataclass
class MemoryManager:
    system: str
    budget: int
    keep_recent: int = 4
    summarize: Callable[[str, list[dict]], str] = simple_summarizer
    pinned: list[str] = field(default_factory=list)
    summary: str = ""
    turns: list[dict] = field(default_factory=list)

    def add(self, role: str, content: str, pin: bool = False) -> None:
        if pin:
            self.pinned.append(content)
            return
        self.turns.append({"role": role, "content": content})
        if self.size() > self.budget and len(self.turns) > self.keep_recent:
            old, self.turns = self.turns[: -self.keep_recent], self.turns[-self.keep_recent :]
            self.summary = self.summarize(self.summary, old)

    def build(self) -> list[dict]:
        lines = [self.system]
        if self.pinned:
            lines.append("Facts to remember: " + " ".join(self.pinned))
        if self.summary:
            lines.append("Earlier the user asked: " + self.summary)
        return [{"role": "system", "content": "\n".join(lines)}] + self.turns

    def size(self) -> int:
        return sum(count(m["content"]) for m in self.build())


memory = MemoryManager(system="You are a travel assistant.", budget=100)
memory.add("user", "I am vegetarian and my budget is 30000 rupees.", pin=True)
for place in ["Goa", "Manali", "Jaipur", "Munnar", "Ooty"]:
    memory.add("user", f"What can I do in {place}? Keep it short.")
    memory.add("assistant", f"In {place} you can explore local food and sights.")

for message in memory.build():
    print(f"{message['role']:9} {message['content']}")
print("tokens in context:", memory.size(), "of", memory.budget)
```

```text
system    You are a travel assistant.
Facts to remember: I am vegetarian and my budget is 30000 rupees.
Earlier the user asked: What can I do in Goa; What can I do in Manali; What can I do in Jaipur
user      What can I do in Munnar? Keep it short.
assistant In Munnar you can explore local food and sights.
user      What can I do in Ooty? Keep it short.
assistant In Ooty you can explore local food and sights.
tokens in context: 95 of 100
```

### 7.2 Code explanation

- pinned holds facts that must survive any trimming. The vegetarian and budget line is still there after many turns.
- When size() goes over budget the oldest turns beyond keep_recent are passed to summarize together with the old summary. So the summary rolls forward instead of nesting.
- build() puts the system prompt and pinned facts and summary into one system message followed by the recent turns.
- summarize is a parameter. Swap simple_summarizer for a function that calls a cheap model to get real summaries.
- Counting uses tiktoken's o200k_base encoding. Use the tokenizer that matches your model when exact counts matter.

### 7.3 Best coding practices

- Budget by tokens not by message count. One pasted file can be bigger than fifty short messages.
- Pin facts the user states about themselves or the task so trimming can never remove them.
- Roll the summary forward. Feed the old summary into the next summary instead of stacking summaries.
- Trim or store large tool results and keep a short reference that the model can use to fetch them again.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- langchain_core provides trim_messages and count_tokens_approximately for token based trimming.
- LangChain 1.x provides SummarizationMiddleware for agents built with create_agent. It summarizes older messages when a token or message threshold is reached. The older ConversationBufferMemory style classes now live in langchain_classic for legacy code.
- The MCP reference servers include a memory server that stores facts as a small knowledge graph which any MCP host can use as long term memory.

### 8.2 Frameworks

LangGraph keeps short term memory in checkpointed thread state and long term memory in its Store. Semantic Kernel from Microsoft offers chat history reducers that either truncate or summarize older messages.

### 8.3 Tools

tiktoken counts tokens for OpenAI models. Most providers also offer a token counting endpoint or return token usage with each response. Use those numbers to decide when to trim.

### 8.4 When to use each

Use a simple recency-based strategy for straightforward applications and a tiered summarization-based approach for long-running information-dense sessions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Deliberate memory management keeps a long-running conversation coherent without overflowing the context window.
- Summarization preserves at least some signal from older content rather than dropping it entirely.

### 9.2 Drawbacks

- Any forgetting strategy risks losing some genuinely useful detail.
- Summarization itself costs additional model calls and adds some latency.

### 9.3 Trade-offs

Memory management trades perfect recall for staying within a hard non-negotiable context window limit.

### 9.4 Common mistakes

- Never implementing any memory management letting a session eventually overflow unexpectedly.
- Forgetting too aggressively losing genuinely important context the AI model still needed.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice implements deliberate memory management for any application supporting long-running conversations.

### 10.2 Optimization techniques

Combine recency and relevance keeping recent context automatically while also preserving genuinely important older content.

### 10.3 Performance recommendations

Trim before you hit the hard limit and leave room for the model's reply. Keep the start of the prompt stable where you can. Providers that cache prompt prefixes can only reuse the cache if the first part of the input has not changed so put the system prompt and pinned facts first and trim from the middle.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code compacts a long conversation into a summary when the context is nearly full. Users can also run the /compact command themselves.

### 11.2 OpenAI

ChatGPT's memory feature saves facts users share such as preferences. Users can view and delete these saved memories in settings. That is pinned long term memory managed for the user.

### 11.3 Google

Vertex AI Agent Engine offers Memory Bank which creates long term memories from conversations and fetches the relevant ones in later sessions.

### 11.4 Amazon

Amazon Bedrock AgentCore Memory keeps short term conversation events and extracts long term memories such as summaries and user preferences.

### 11.5 Microsoft

Semantic Kernel includes chat history reducers that cut a conversation to the latest messages or summarize the older ones once it grows past a set size.

### 11.6 LangChain

LangChain offers trim_messages and SummarizationMiddleware and LangGraph adds a Store for long term memory across threads.

### 11.7 Production architecture

A typical production host keeps the system prompt and pinned facts first. Then a rolling summary. Then recent turns within a token budget. Long term facts live in a database or a memory server and are fetched when relevant.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a memory management system that summarizes older messages while keeping recent ones in full detail.

### 12.2 Step-by-step implementation

1. Build a chat history with more tokens than your chosen budget.
2. Count tokens with tiktoken and trim from the oldest side while keeping the system prompt.
3. Add a pinned facts list and confirm a fact from the first message survives.
4. Fold removed turns into a rolling summary and confirm the summary does not nest.
5. Print the final token count and confirm it stays under budget.

### 12.3 Production-ready approach

A production-ready approach combines multiple strategies recency relevance and summarization tuned based on the application's realistic conversation patterns.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a memory management strategy that trims too aggressively causing the AI model to lose track of genuinely important earlier context.

### 13.2 Debugging techniques

When an AI model seems to forget something it should still know check whether memory management trimmed that specific information prematurely.

### 13.3 Monitoring

Track how often memory management actually triggers and how much content gets trimmed each time useful for tuning the strategy.

### 13.4 Logging

Log exactly what gets trimmed and when making it easier to diagnose cases where the model seems to have missing context.

### 13.5 Security

Be careful that summarization does not inadvertently drop security-relevant context covered further in the next lesson.

### 13.6 Cost optimization

Effective memory management directly reduces token usage and cost since most providers charge based on context size.

---

## 14. Summary

### 14.1 Key takeaways

- Memory management decides what the model sees on each call within a token budget.
- Combine recency and pinned facts and a rolling summary into tiered memory.
- Large MCP tool results are often the biggest items. Trim them or store them and keep a reference.

### 14.2 Important points to remember

- Prefer summarizing older content over dropping it entirely when possible.
- Trigger memory management proactively before hitting the true hard context window limit.
- The next lesson covers context security protecting sensitive information within managed context.

### 14.3 Quick revision

Memory management deliberately decides what context to keep and what to let go of combining recency relevance and summarization to stay coherent within the hard context window limit. The next lesson covers context security protecting sensitive information within managed context.

