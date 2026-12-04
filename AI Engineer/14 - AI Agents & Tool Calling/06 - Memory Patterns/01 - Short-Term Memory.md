# Short-Term Memory

*AI Engineer › AI Agents & Tool Calling › Memory Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/short-term-memory

The previous module covered advanced agent patterns: router evaluator-optimizer debate critic self-discovery and reflection-retry patterns. This module covers memory patterns different ways an agent can retain and use information across time. We start with short-term memory the working memory an agent keeps during a single conversation.

![A user message enters the context window older turns slide out and the agent replies using only what still fits](../images/short-term-memory/1785915196328-7458592.png)

*Short-term memory is what an agent can still see in its current context window*

---

## 1. Introduction

### 1.1 What is it?

Short-term memory is the information an agent keeps directly inside its context window during one conversation or task: recent messages tool outputs and intermediate reasoning steps that are still available for the next model call. It disappears once the session ends or the window fills up and older content gets dropped.

### 1.2 Why does it exist?

A language model has no memory of its own between calls. Each request is answered from scratch using only whatever text is included in that request. Short-term memory exists to solve this by carrying recent conversation turns forward so the agent can refer back to what the user just said a few messages ago.

### 1.3 Why should you learn it?

Every agent that holds a conversation depends on short-term memory even the simplest chatbot. It is the first memory concept you need before long-term storage retrieval or any of the more advanced patterns covered later in this module make sense.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A support bot that forgot the order number**
> 
> A team built a support chatbot that answered each question in total isolation without passing along earlier turns. A customer gave their order number then asked about a refund and the bot asked for the order number again. Once the team started passing the last several turns back into every call the bot could finally follow a conversation the way a human agent would.

### 2.2 Business problem

> 💡 **Context windows are not free**
> 
> Sending the entire conversation history on every single call gets expensive and slow as a conversation grows and eventually the history no longer fits in the model's context window at all. Businesses need a way to keep a conversation coherent without paying for and transmitting unlimited text on every turn.

### 2.3 Why this concept is needed

> 💡 **Without it every message stands alone**
> 
> Without short-term memory an agent cannot handle a multi-step conversation at all. A user could never say fix the second one and have the agent know what the second one refers to. Short-term memory is what makes a sequence of messages feel like one continuous exchange instead of a series of unrelated questions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context window | The maximum amount of text a model can read in a single call |
| Turn | One exchange a user message and the agent's reply |
| Token budget | The portion of the context window reserved for conversation history |
| Sliding window | A strategy that keeps only the most recent N turns |
| Conversation buffer | The in-memory structure holding the active turns |
| Truncation | Dropping older content once the buffer exceeds its budget |

### 3.2 Fundamental principles

Short-term memory is bounded by the context window so it cannot simply grow forever. Every strategy for managing it whether a fixed buffer a sliding window or a rolling summary is really a policy for deciding what stays and what gets dropped once the conversation grows longer than the window allows.

![A full buffer keeps everything and quickly overflows while a sliding window keeps only recent turns and stays bounded](../images/short-term-memory/1785915198805-351455029.png)

*Keeping everything versus keeping only what recently mattered*

### 3.3 Important components

- A message buffer holding the active turns in order
- A token counter tracking how much of the budget is used
- A truncation or summarization strategy for handling overflow
- A session identifier tying the buffer to one conversation
- A turn counter for ordering and debugging

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a message flows through short-term memory**
> 
> - A new user message arrives and is appended to the conversation buffer.
> - The system counts tokens used by the buffer so far.
> - If the buffer is still under budget it is sent to the LLM as is.
> - If the buffer is over budget the oldest turns are truncated or summarized first.
> - The trimmed buffer plus the new message is sent to the LLM.
> - The LLM's response is appended back into the buffer for the next turn.

### 4.2 Internal processing

Internally most implementations keep the buffer as a simple ordered list of messages and re-check the token count on every turn. When the count crosses the budget the system either drops the oldest turns outright a sliding window or replaces them with a shorter summary generated by the model itself trading exact wording for a smaller footprint.

![A new message is buffered checked against the token budget truncated or summarized if needed sent to the LLM and the response is appended back](../images/short-term-memory/1785915200597-325156217.png)

*Step by step flow of a message through short-term memory*

### 4.3 Data flow

Short-term memory is not just one list of messages. It typically splits into three parts that each play a different role in what the agent sees on its next call.

- Raw recent messages: the last few user and assistant turns kept word for word. Follow up questions like what about the second one resolve against these.
- A rolling summary: a short text that replaces older turns once they no longer fit. It keeps key facts such as an order number at a fraction of the tokens.
- A working scratchpad: tool calls tool results and intermediate steps for the task in progress. In agents this is often the largest part and the first thing to trim.

![Short-term memory breaks into raw recent messages a rolling summary of older turns and a working scratchpad for intermediate steps](../images/short-term-memory/1785915202241-34530283.png)

*The three building blocks of short-term memory*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production a client sends a message to the agent server that pulls the current session's short-term buffer from a session store appends the new message and calls the LLM. Once short-term memory overflows or the session ends relevant content can be pushed into long-term memory covered in the next lesson so it is not lost entirely.

![A client message goes to an agent server that reads and writes a session store calls the LLM and can push overflow into long-term memory](../images/short-term-memory/1785915204032-221193121.png)

*End to end architecture of short-term memory in a live agent*

### 5.2 Component interaction

- The session store holds the buffer and summary keyed by a session or thread id. The agent server loads it at the start of each request and saves it after the reply.
- The memory manager builds the final prompt in a fixed order: system prompt then summary then recent turns then the new message. It enforces the token budget before every model call.
- Tool calls and their results share the same budget. When trimming always keep a tool call and its matching tool result together. Many chat APIs reject a request that has a tool result without the call that produced it.
- When a session ends or a fact looks worth keeping the memory manager can write it to long-term memory which is the next lesson.

### 5.3 Scalability considerations

Each active conversation needs its own buffer so a system serving many concurrent users needs a fast session store often an in-memory cache like Redis rather than holding every buffer in a single process's memory.

### 5.4 Where it fits in production

Short-term memory sits directly in the request path of every conversational agent between receiving a message and calling the model. It is the first memory layer any agent needs before long-term storage or retrieval ever come into play.

---

## 6. Examples

### 6.1 Beginner example

A beginner example keeps a plain list of messages and sends the whole list with every new request without worrying about token limits yet. This uses the OpenAI Responses API which accepts a list of role and content messages as input. It needs an OPENAI_API_KEY to run.

```python
from openai import OpenAI

client = OpenAI()
messages = [{"role": "system", "content": "You are a helpful support agent."}]

while True:
    user_text = input("you: ")
    if user_text in {"quit", "exit"}:
        break
    messages.append({"role": "user", "content": user_text})
    response = client.responses.create(model="gpt-5-mini", input=messages)
    reply = response.output_text
    messages.append({"role": "assistant", "content": reply})
    print("agent:", reply)
```

This works for short chats. Every turn sends the full list again so cost and latency grow with each message and a long chat will eventually exceed the context window.

### 6.2 Intermediate example

An intermediate example uses LangChain's trim_messages helper to keep only the most recent messages that fit a token budget. include_system keeps the system prompt and start_on makes sure the kept history starts on a user message. The approximate counter makes it run offline.

```python
from langchain_core.messages import AIMessage, HumanMessage, SystemMessage, trim_messages
from langchain_core.messages.utils import count_tokens_approximately

history = [
    SystemMessage("You are a polite support agent for an Indian e-commerce store."),
    HumanMessage("My order number is 48213"),
    AIMessage("Got it. How can I help with order 48213?"),
    HumanMessage("It arrived damaged, the screen is cracked"),
    AIMessage("Sorry about that. Would you like a refund or a replacement?"),
    HumanMessage("A refund please"),
]

trimmed = trim_messages(
    history,
    max_tokens=70,
    token_counter=count_tokens_approximately,
    strategy="last",
    include_system=True,
    start_on="human",
)

print(f"before: {len(history)} messages, {count_tokens_approximately(history)} tokens")
print(f"after: {len(trimmed)} messages, {count_tokens_approximately(trimmed)} tokens")
for m in trimmed:
    print(f"{m.type}: {m.content}")
```

Output:

```text
before: 6 messages, 89 tokens
after: 4 messages, 63 tokens
system: You are a polite support agent for an Indian e-commerce store.
human: It arrived damaged, the screen is cracked
ai: Sorry about that. Would you like a refund or a replacement?
human: A refund please
```

Notice what was lost: the order number. Pure trimming is cheap but forgets early facts. The next step is to summarise what you drop instead of throwing it away which the implementation below does.

### 6.3 Real-world production example

> 💡 **A support agent with bounded memory**
> 
> A production support agent keeps the last ten turns verbatim and maintains a running summary of everything earlier in the conversation. When a customer refers back to something said thirty messages ago the summary usually still captures it even though the exact wording is gone.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation counts real tokens with tiktoken keeps the system prompt outside the trimmed history and folds dropped turns into a rolling summary. simple_summarize is a stand in that keeps the dropped user messages. In production you would pass a function that asks a small model to summarise them.

```python
import tiktoken

ENC = tiktoken.get_encoding("o200k_base")


def count_tokens(text):
    return len(ENC.encode(text))


def simple_summarize(old_summary, dropped_turns):
    facts = [text for role, text in dropped_turns if role == "user"]
    return " ".join(filter(None, [old_summary] + facts))


class ShortTermMemory:
    def __init__(self, system_prompt, history_budget=40, summarize=simple_summarize):
        self.system_prompt = system_prompt
        self.history_budget = history_budget
        self.summarize = summarize
        self.summary = ""
        self.turns = []

    def _history_tokens(self):
        return sum(count_tokens(text) for _, text in self.turns) + count_tokens(self.summary)

    def add_turn(self, role, text):
        self.turns.append((role, text))
        while self._history_tokens() > self.history_budget and len(self.turns) > 2:
            dropped = self.turns.pop(0)
            self.summary = self.summarize(self.summary, [dropped])

    def build_messages(self):
        messages = [{"role": "system", "content": self.system_prompt}]
        if self.summary:
            messages.append({"role": "system", "content": f"Summary of earlier conversation: {self.summary}"})
        messages += [{"role": role, "content": text} for role, text in self.turns]
        return messages


if __name__ == "__main__":
    memory = ShortTermMemory("You are a support agent for an online store.", history_budget=40)
    memory.add_turn("user", "My order number is 48213")
    memory.add_turn("assistant", "Got it, how can I help with that order?")
    memory.add_turn("user", "I want a refund because it arrived damaged")
    memory.add_turn("assistant", "Sure, I am starting the refund process now")
    memory.add_turn("user", "How long will it take?")

    for m in memory.build_messages():
        print(f"{m['role']}: {m['content']}")
    print(f"history tokens: {memory._history_tokens()}")
```

Output:

```text
system: You are a support agent for an online store.
system: Summary of earlier conversation: My order number is 48213
user: I want a refund because it arrived damaged
assistant: Sure, I am starting the refund process now
user: How long will it take?
history tokens: 30
```

### 7.2 Code explanation

- count_tokens uses tiktoken's o200k_base encoding which is the tokenizer used by recent OpenAI models. Use your own model's tokenizer when you use another provider.
- add_turn appends the new message and then drops the oldest turns one by one while the history plus summary is over budget. It always keeps at least the last two turns.
- Every dropped turn is passed to summarize so its key facts survive in self.summary. Here the order number 48213 survives even though its turn was removed.
- build_messages returns the list in the right order: system prompt then summary then recent turns. This list is exactly what gets sent to the LLM next.

### 7.3 Best coding practices

- Use the model's actual tokenizer to count tokens not a word count approximation once moving past a prototype
- Always keep the system prompt outside the trimmed buffer so instructions never get dropped
- Trim whole turns and keep tool calls together with their tool results
- Test with conversations long enough to trigger truncation not just short ones
- Keep the budget configurable per model since context window sizes vary widely

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- LangChain's trim_messages for token based sliding windows and the SummarizationMiddleware for agents built with create_agent in LangChain 1.x. The older ConversationBufferMemory and ConversationSummaryMemory classes are legacy and now live in the langchain-classic package
- LlamaIndex's Memory class for chat history with a token limit. It replaces the older ChatMemoryBuffer
- tiktoken for accurately counting tokens against a specific model's tokenizer

### 8.2 Frameworks

- LangGraph whose checkpointers such as InMemorySaver save the message state per thread_id so short-term memory survives across turns of an agent graph
- Semantic Kernel's ChatHistory with truncation and summarization reducers for managing bounded conversation context
- The OpenAI Responses API which can keep conversation state on the server through previous_response_id or the Conversations API

### 8.3 Tools

- Redis commonly used as a fast session store for active conversation buffers
- In-memory caches for single-process prototypes and low-traffic agents

### 8.4 When to use each

Use a plain buffer for short prototypes where conversations rarely grow long. Use a sliding window plus summarization once conversations regularly exceed the context window. Reach for a dedicated session store like Redis once you have more than one process or need to survive a server restart.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Gives an agent coherence across multiple turns in the same conversation
- Cheap and simple to implement compared to long-term storage and retrieval
- Keeps latency low since no external lookup is required

### 9.2 Drawbacks

- Everything is lost once the session ends unless explicitly pushed to long-term memory
- Grows unbounded without an explicit truncation or summarization strategy
- Summarization can lose exact details that a user later asks about

### 9.3 Trade-offs

Keeping more history verbatim improves accuracy on follow-up questions but costs more tokens and latency on every call. Summarizing aggressively keeps costs low but risks losing details the user still cares about.

### 9.4 Common mistakes

- Sending the full raw history on every call without any budget until the model call eventually fails
- Truncating from the wrong end and dropping the newest message instead of the oldest
- Forgetting to persist anything to long-term memory before the session ends

---

## 10. Best Practices

### 10.1 Industry standards

Most production agents reserve a fixed token budget for conversation history separate from the system prompt and any retrieved context and enforce that budget on every single call.

### 10.2 Optimization techniques

- Summarize older turns instead of dropping them outright when detail still matters
- Cache token counts per turn instead of recomputing them from scratch every time
- Trim tool outputs more aggressively than user messages since they are often the largest and least reusable content

### 10.3 Performance recommendations

- Set the budget based on the specific model's context window not a fixed guess
- Measure how often truncation actually triggers in real traffic before tuning it further
- Keep the most recent turn intact at all times since it usually matters most

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI Responses API can store conversation state on the server so a new request can point at the previous response with previous_response_id instead of resending all messages. It also has a truncation setting that when set to auto drops items from the start of the conversation if the input would exceed the model's context window.

### 11.2 Anthropic

Claude Code compacts a long session by summarising earlier conversation when the context window fills up and users can trigger it with the /compact command. Anthropic's API also offers context editing that can clear old tool results from the context as a conversation grows.

### 11.3 LangChain

LangGraph stores each conversation's messages in a checkpointer keyed by thread_id. LangChain provides trim_messages and a SummarizationMiddleware so agents can keep that history inside a token budget.

### 11.4 Google

The Google Gen AI Python SDK offers chat sessions through client.chats.create. The session object keeps the message history on the client and sends it with each new message which is short-term memory in its simplest form.

### 11.5 Microsoft

Microsoft's Semantic Kernel provides chat history reducers. A truncation reducer keeps only recent messages and a summarization reducer replaces older messages with a summary when history passes a set size.

### 11.6 Redis

Redis is widely used as the session store for chat buffers because reads and writes take well under a millisecond. There is an official Redis checkpointer package for LangGraph so agent state can live in Redis instead of process memory.

### 11.7 Production architecture

Across these companies the pattern is the same: a bounded per-session buffer of recent turns sits directly in the request path with older content either dropped or summarized once it exceeds the model's context window.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple chat agent that keeps the last ten turns verbatim and automatically summarizes anything older once the buffer exceeds a fixed token budget.

### 12.2 Step-by-step implementation

1. Create a buffer that stores each turn with its role and text
2. Add a token counter using the model's real tokenizer
3. When the buffer exceeds the budget summarize the oldest half of the turns with a single LLM call
4. Replace those turns in the buffer with the generated summary
5. Send the trimmed buffer plus the new message to the LLM on every turn
6. Test with a long multi-topic conversation to confirm older details still surface through the summary

### 12.3 Production-ready approach

For production back the buffer with a session store like Redis so it survives server restarts log every truncation event and monitor how often summarization triggers so you can tune the budget with real traffic data.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Buffer growing unbounded because the truncation check was never wired into the write path
- Session buffers leaking across users due to a shared or missing session identifier
- Summarization silently dropping a detail the user asks about moments later

### 13.2 Debugging techniques

- Log the exact buffer contents sent on every call to reproduce confusing responses
- Replay a long conversation against the memory module in isolation to see when truncation kicks in
- Compare the summary against the original turns it replaced to catch quality regressions

### 13.3 Monitoring

Track average buffer size how often truncation or summarization triggers and token usage per call since a spike often signals a conversation pattern the system was not designed for.

### 13.4 Logging

Log the session id turn count and token count alongside every call so a bad response can be traced back to exactly what context the model actually saw.

### 13.5 Security

Scope every buffer strictly to its session identifier and never let one user's short-term memory leak into another user's context especially in multi-tenant systems.

### 13.6 Cost optimization

Summarizing older turns instead of always sending raw history keeps per-call token costs predictable even as conversations grow long.

---

## 14. Summary

### 14.1 Key takeaways

- Short-term memory is the bounded in-context information an agent uses during one conversation
- It exists because language models have no memory of their own between calls
- Sliding windows and summarization are the two main strategies for keeping it within budget

### 14.2 Important points to remember

- Always enforce a token budget rather than sending unbounded history
- Summarize instead of dropping content outright when detail still matters
- Next up is Long-Term Memory that covers how information survives beyond a single session

### 14.3 Quick revision

Short-term memory gives an agent coherence within one conversation by keeping recent turns available in the context window managed through a sliding window or summarization once the budget is exceeded. Next we look at Long-Term Memory that covers how an agent retains information across sessions instead of losing it the moment a conversation ends.

![This lesson was Short-Term Memory the next lesson is Long-Term Memory](../images/short-term-memory/1785915205845-185882583.png)

*Continue to the next lesson Long-Term Memory*

