# Context Windows

*AI Engineer › Prompting & APIs › Introduction to Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/context-windows

Every language model can only read a limited number of tokens at once. This lesson covers that limit the context window: what counts toward it how large it is on current models what happens when a request goes over it and how applications keep long chats and agent sessions inside it. It builds directly on tokens since the window is measured in tokens.

![A model context window with a fixed size limit where older context may get dropped](../images/context-windows/1785827750622-122541140.png)

*The context window is exactly this hard limit: a fixed maximum number of tokens a model can handle in one request with older context dropped if nothing manages it.*

---

## 1. Introduction

### 1.1 What is it?

A context window is the maximum number of tokens a model can handle in a single request. Everything counts toward it: the system prompt the conversation history any documents or tool results you include and the answer the model writes. Many APIs also set a separate smaller limit on output tokens so a model with a very large window may still only write a limited number of tokens in one reply.

### 1.2 Why does it exist?

Context windows exist for two reasons. A model is trained on sequences up to a certain length so it only works reliably up to that length. And the cost of attention grows quickly with sequence length because every token looks at every earlier token while the memory for cached keys and values grows with every token. Providers set the window where quality memory and price are still acceptable.

### 1.3 Why should you learn it?

Every long chat every document question answering app and every agent that calls tools eventually runs into this limit. Knowing how it works tells you when a prompt will be rejected why costs grow as a conversation gets longer and which techniques such as trimming summarisation and retrieval keep an application working.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person can only hold so much information in short-term memory during a conversation before earlier details start slipping away. An AI model's context window is this same kind of hard capacity limit just measured precisely in tokens instead of vaguely in memory.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A long-running coding assistant session accumulating file contents tool results and conversation history will eventually hit the model's context window limit if nothing is done to manage that growth.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding this hard limit an application has no clear reason to actively manage context and will eventually fail unpredictably once the limit is reached.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context window | The maximum number of tokens input plus output that a model can handle in one request |
| Token | The basic unit context is measured in. For English roughly three quarters of a word |
| Max output tokens | A separate cap on how many tokens the model may generate in one reply |
| Stateless API | The model remembers nothing between calls so the application resends the whole conversation each time |
| Context overflow | When the tokens you want to send plus the space reserved for the answer exceed the window |

### 3.2 Fundamental principles

Context in a real application comes from a few sources that all compete for the same window: the system prompt and instructions the conversation history attached documents or resources and results returned by tools. Room must also be left for the answer. Long documents and verbose tool results are usually what fills the window fastest.

![Context made up of tool results resources prompt messages and conversation history](../images/context-windows/1785827754742-458561622.png)

*These sources all add up toward the same fixed limit and together they decide how much room is left for the answer.*

### 3.3 Important components

- The window limit itself which is fixed for each model and listed on its model card or documentation page.
- The token count of everything you send which you measure with the model's tokenizer.
- A reserved output budget so the model has room to finish its answer.
- An overflow strategy that decides what to drop or shorten when the total gets too large.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A session begins with a system prompt and the first user message.
> - Each turn adds more context: a user message the model's reply a tool result or an attached document.
> - Because the API is stateless the application resends the whole history and must compare its token count plus the output budget against the window.
> - As the total approaches the limit the application trims summarises or retrieves only the relevant parts.

### 4.2 Internal processing

Since the full history is resent on every call the input grows with every turn. A chat that adds 300 tokens per turn sends about 3000 tokens on turn 10 and 30000 on turn 100 and you pay for all of them each time. Quality can also drop well before the hard limit. Research such as the 2023 paper Lost in the Middle found that models use information at the start and end of a long context more reliably than information buried in the middle.

![Context growing across turn 1 turn 2 and turn 3 approaching the limit](../images/context-windows/1785827756227-905796323.png)

*This growth pattern is exactly why context management becomes essential the longer a session runs.*

### 4.3 Data flow

The application assembles the context and sends it to the model API. The provider enforces the window as a hard cap. Hosted APIs such as OpenAI and Anthropic reject an oversized request with an error rather than reading part of it while some frameworks and local runtimes silently drop the oldest tokens to make it fit. Either way the fix belongs in your application before the request is sent.

![A host assembling context sending it to the AI model that enforces a hard context window cap](../images/context-windows/1785827757862-681400685.png)

*This hard enforcement is exactly why context window awareness cannot be optional it is a physical constraint imposed by the model itself.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a well designed application a small context manager sits between your code and the model API. It collects the system prompt history documents and tool results counts their tokens reserves space for the answer and applies an overflow strategy such as dropping the oldest turns summarising them or keeping only the most relevant retrieved chunks before each call.

### 5.2 Component interaction

- It builds on tokens and tokenization since every limit and count here is in tokens.
- Techniques such as context compression summarisation and context window optimization build on it to fit more useful information into the same window.
- In tool using and MCP based applications tool results and resources are often the fastest growing part of the context so they need the strictest budgets.

### 5.3 Scalability considerations

Longer more complex sessions push against the context window limit faster making active management increasingly important as session length grows.

### 5.4 Where it fits in production

Every production LLM application should track context size against the model's window limit so requests are not rejected and long sessions do not quietly lose important early information.

---

## 6. Examples

### 6.1 Beginner example

A model with a 128 thousand token window can take a 50 page report in one request. At roughly 500 words or about 650 tokens per page that is around 33 thousand tokens which leaves plenty of room for instructions and a long answer.

### 6.2 Intermediate example

A chatbot with an 8 thousand token window keeps a long running conversation. After about 20 turns the history no longer fits. The code in section 7 counts tokens with tiktoken and drops the oldest question and answer pairs while always keeping the system prompt and reserving 500 tokens for the reply.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production coding assistant tracks accumulated context throughout a long editing session. When usage crosses a set percentage of the window it summarises older turns and tool output into a short note and continues with that summary instead of the full history.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script counts tokens with tiktoken (pip install tiktoken) for a growing chat history and trims the oldest question and answer pairs until the history plus a reserved output budget fits a 2000 token window. The window is kept small so the effect is easy to see. Chat APIs add a few tokens of formatting per message and the PER_MESSAGE_OVERHEAD constant approximates that.

```python
import tiktoken

encoding = tiktoken.get_encoding("o200k_base")
PER_MESSAGE_OVERHEAD = 4


def count_tokens(messages):
    return sum(len(encoding.encode(m["content"])) + PER_MESSAGE_OVERHEAD for m in messages)


def fit_to_window(messages, window_limit, reserved_for_output):
    budget = window_limit - reserved_for_output
    system, history = messages[0], messages[1:]
    while history and count_tokens([system] + history) > budget:
        history = history[2:]
    return [system] + history


if __name__ == "__main__":
    messages = [{"role": "system", "content": "You are a helpful travel assistant for Indian railways."}]
    for turn in range(1, 31):
        messages.append({"role": "user", "content": f"Question {turn}: which trains run from Pune to Nagpur on weekends? " * 3})
        messages.append({"role": "assistant", "content": f"Answer {turn}: here are the weekend trains with timings. " * 5})

    window_limit = 2000
    reserved_for_output = 500
    print("Full history:", len(messages), "messages,", count_tokens(messages), "tokens")

    trimmed = fit_to_window(messages, window_limit, reserved_for_output)
    print("After trimming:", len(trimmed), "messages,", count_tokens(trimmed), "tokens")
    print("Oldest kept message:", trimmed[1]["content"][:12])
```

Running it prints:

```text
Full history: 61 messages, 3465 tokens
After trimming: 25 messages, 1395 tokens
Oldest kept message: Question 19:
```

### 7.2 Code explanation

- count_tokens uses the real o200k_base tokenizer instead of guessing four characters per token and adds a small per message overhead.
- fit_to_window keeps the system prompt always and removes history from the oldest end two messages at a time so no answer is left without its question.
- The budget is the window minus the tokens reserved for the reply. Without that reserve a prompt that exactly fills the window leaves the model no room to answer.
- Dropping old turns is the simplest strategy. Summarising them or retrieving only the relevant ones keeps more information at the cost of extra work.

### 7.3 Best coding practices

- Track context size proactively throughout a session rather than discovering an overflow only when a request fails.
- Use the actual tokenizer for the specific model in use for precise counts rather than a rough character-based estimate in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken for OpenAI models and Hugging Face tokenizers for open models giving exact token counts.
- LangChain which offers a trim_messages helper that cuts a message list down to a token budget.
- Provider SDKs that report input and output token usage with every response.

### 8.2 Frameworks

Agent and orchestration frameworks such as LangChain and LangGraph provide message trimming and summarisation patterns so you do not have to write the budget logic from scratch.

### 8.3 Tools

Provider token counters such as Anthropic's count tokens endpoint and Gemini's count tokens method measure a request exactly before you send it.

### 8.4 When to use each

Use precise model-specific tokenizers in production and simple estimates only for quick prototyping or rough sizing checks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding the context window lets an application proactively manage context instead of failing unexpectedly.
- Precise token tracking enables informed decisions about when to summarize or trim context.

### 9.2 Drawbacks

- The context window is a hard non-negotiable limit that cannot simply be worked around.
- Estimating token count without an exact tokenizer can lead to inaccurate budget tracking.

### 9.3 Trade-offs

A larger context window allows richer conversations but does not eliminate the need for active management since it can still eventually be exceeded.

### 9.4 Common mistakes

- Assuming context can grow indefinitely without ever checking it against the model's actual window limit.
- Using an imprecise token estimate for production decisions instead of the model's actual tokenizer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tracks context size continuously using the model's actual tokenizer never relying on rough estimates for production decisions.

### 10.2 Optimization techniques

Set a safety margin below the hard window limit triggering management techniques before actually hitting the true maximum.

### 10.3 Performance recommendations

Keep token counting itself fast and lightweight since it may need to run frequently throughout a long session.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI lists the context window and maximum output tokens for every model in its documentation and its API returns an error when a request exceeds the window.

### 11.2 Anthropic

Anthropic documents the context window of each Claude model (200 thousand tokens for most and up to 1 million for some) offers a token counting endpoint and its Claude Code tool automatically compacts a long session by summarising earlier conversation when it nears the limit.

### 11.3 Google

Google's Gemini models offer context windows of a million tokens or more and Google publishes long context retrieval tests showing how well the models find a fact hidden in a very long input.

### 11.4 Research

The paper Lost in the Middle by Liu and others (2023) showed that answer accuracy drops when the needed information sits in the middle of a long context which is why bigger windows do not remove the need to manage context.

### 11.5 Production architecture

A typical production system continuously tracks context size against a safety margin below the model's true hard window limit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple context tracker that warns when accumulated context approaches a defined window limit.

### 12.2 Step-by-step implementation

1. Build a function estimating token count for a list of messages.
2. Set a safety margin like 80 percent of the model's actual window limit.
3. Simulate a growing conversation and track token usage after each turn.
4. Trigger a warning once usage crosses the safety margin.

### 12.3 Production-ready approach

A production-ready approach uses the model's actual tokenizer for precise counts and sets a safety margin well below the true hard limit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a request failing with a context length error after a conversation runs long or a framework silently dropping old turns so the model forgets an early instruction. Both happen when nobody checks the token count before sending.

### 13.2 Debugging techniques

When a model seems to have lost track of earlier context log the token count of the exact request that was sent and check whether trimming or truncation removed the missing information.

### 13.3 Monitoring

Track context usage as a percentage of the window limit throughout a session watching for it approaching capacity.

### 13.4 Logging

Log token usage at each turn making it easier to reconstruct exactly when and why a context overflow occurred.

### 13.5 Security

Be cautious about context overflow being used maliciously to push earlier security-relevant instructions out of the model's effective window.

### 13.6 Cost optimization

Since most model providers charge based on token usage active context management directly reduces cost alongside preventing overflow.

---

## 14. Summary

### 14.1 Key takeaways

- The context window is a fixed limit on input plus output tokens for one request.
- Chat APIs are stateless so the whole history is resent and grows every turn.
- Leave room for the answer and trim summarise or retrieve before the limit is reached.
- Quality can drop for information in the middle of a very long context even before the hard limit.

### 14.2 Important points to remember

- Use the model's actual tokenizer for precise tracking not a rough estimate in production.
- Set a safety margin below the true hard limit to trigger management proactively.
- Hosted APIs reject oversized requests while some frameworks silently drop old text.

### 14.3 Quick revision

The context window is a fixed limit on how many tokens a model can handle in one request including its own answer. Because chat history is resent every turn applications must count tokens reserve output space and trim or summarise context before the limit is reached.

