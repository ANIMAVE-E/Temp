# Context in MCP

*AI Engineer › Prompting & APIs › Introduction to Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/context

A model knows only two things when it answers: what it learned in training and what you put in front of it right now. Context is the second part. This lesson covers what counts as context inside a single prompt how an application gathers it from conversation history tool results and documents and how it all reaches the model within the context window.

![Context made up of tool results resources and conversation history](../images/context/1785824527291-604460160.png)

*This diagram shows the sources that combine to form context.*

---

## 1. Introduction

### 1.1 What is it?

Context is the background information you give a model so it can do the task well. Inside one prompt it sits next to the instruction (what to do) the input (the data to work on) and the output format. It answers questions the model cannot know on its own: who the user is what happened earlier what the company's policy says or what today's date is. In a real application context is assembled from several places such as conversation history documents retrieved from a knowledge base results returned by tools and in MCP based apps resources exposed by servers.

### 1.2 Why does it exist?

Context exists because a model's knowledge is frozen at training time and it has no memory between calls. It does not know your customer your order or your internal documents and it cannot guess today's date. Whatever it needs must be in the request. Missing context is one of the main reasons for generic or invented answers.

### 1.3 Why should you learn it?

Choosing the right context is often the difference between a vague answer and a correct one. Too little and the model guesses. Too much and it gets slower costlier and can be distracted by irrelevant text. Learning to select and arrange context well is the base for retrieval augmented generation agents and tool calling later in the course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor reviewing a patient's history test results and current symptoms before making a diagnosis relies on assembled context not just the most recent thing said. A model is in the same position: it can only use what is placed in front of it and it relies on that information to give a specific answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support assistant that only sees the user's latest message ("Can I return them?") cannot know which order or which policy applies so it gives a shallow generic answer. Adding the customer's order details and the return policy as context lets it answer correctly in one line.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Context management directly determines whether an AI application feels coherent over a long session or loses track of earlier still-relevant information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context | Background information given to the model alongside the instruction so it can answer specifically |
| Instruction | The part of the prompt that says what to do |
| Context window | The fixed maximum number of tokens a model can handle in one request |
| Context accumulation | How context grows as more turns tool calls and documents are added |
| Context assembly | The process of combining different context sources into the final messages sent to the model |

### 3.2 Fundamental principles

Context reaches the model from a few main sources: background you write into the prompt yourself conversation history documents or resources fetched for the task and tool results. Good context is relevant (it helps with this request) correct (it is up to date) and clearly separated from the instruction so the model does not confuse data with commands.

![Context made up of tool results resource content prompt messages and conversation history](../images/context/1785800854810-210237764.png)

*These four sources are exactly what gets combined into the context an AI model actually reasons over during any given turn.*

### 3.3 Important components

- Context sources the places background information comes from.
- Delimiters such as XML style tags or headings that separate context from the instruction and input.
- Context accumulation how these sources build up over a session.
- The context window limit the constraint all of this must fit within.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each turn adds new context: a user message the model's reply a tool result or a retrieved document.
> - The application selects the context relevant to the current request and places it in clearly marked sections.
> - The model reads the assembled messages and produces a response grounded in that context.
> - The cycle repeats with context accumulating so the application must keep trimming or summarising.

### 4.2 Internal processing

The model treats everything in the request as one sequence of tokens and has no built in way to know which text is trusted instruction and which is background. Clear separation helps. Putting context inside tags like  and  or under a heading and telling the model to answer only from it reduces invented answers. Placement matters too: with long documents providers recommend putting the documents first and the question at the end.

![Context growing across turn 1 turn 2 and turn 3 of a conversation](../images/context/1785800856230-473652513.png)

*This accumulation is exactly why long running sessions need active management to stay within the model's limits.*

### 4.3 Data flow

Because the context window is fixed older or less relevant context may need to be dropped or summarised once the limit is near. The data flows from its sources into an assembler in your application then into the messages of one API request and finally into the model.

![The model context window having a fixed size limit with older or less relevant context possibly getting dropped](../images/context/1785800857684-245129281.png)

*This fixed limit is exactly why context management becomes essential for any long running AI application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a typical application context comes from several places and is assembled before each call. In an MCP based application (MCP is the Model Context Protocol covered in the MCP category) context such as tool results and resources originates at a server passes through a client and is assembled by the host application before it reaches the model. Without MCP the same roles are played by your own code calling databases search and APIs.

![A server providing context passing through a client assembled by the host and sent to the AI model](../images/context/1785800859266-577221016.png)

*This end to end flow shows the path context takes in an MCP based application from server to client to host and finally to the model.*

### 5.2 Component interaction

- Context sits beside the instruction input and output format which together make up a prompt.
- Context windows and context compression techniques decide how much of it fits and how to shrink it.
- In MCP based applications messages carry this context between client and server and prompts and resources are two of its sources.

### 5.3 Scalability considerations

As a session grows longer actively managing which context stays relevant becomes more important than simply accumulating everything indefinitely.

### 5.4 Where it fits in production

Every production LLM application must actively manage context since unmanaged growth eventually exceeds the model's context window and irrelevant context lowers answer quality.

---

## 6. Examples

### 6.1 Beginner example

Without context the question "Can I still return my earbuds?" has no good answer. The first code example adds four context lines: who the customer is the delivery date the return policy and today's date. Now the model can work out that 8 days have passed and the 10 day window is still open.

### 6.2 Intermediate example

Across several turns context comes from history a tool call and a policy document. The second code example assembles them into chat messages and when the total passes a token budget it drops the oldest pair of turns while keeping the system prompt the fresh tool result and the question.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant tracks accumulated context across an entire editing session including file contents past tool calls and conversation history actively trimming less relevant older context as the session grows.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first script builds a single prompt where the context is clearly separated from the instruction and the question using XML style tags. It runs with plain Python.

```python
def build_prompt(instruction, context_items, user_input):
    context_block = "\n".join(f"- {item}" for item in context_items)
    return (
        f"{instruction}\n\n"
        f"<context>\n{context_block}\n</context>\n\n"
        f"<question>\n{user_input}\n</question>"
    )


if __name__ == "__main__":
    instruction = "Answer the customer's question using only the context below. If the context does not contain the answer say so."
    context_items = [
        "Customer: Priya Sharma, Gold member since 2021",
        "Order 4417: wireless earbuds, delivered on 12 November",
        "Return policy: electronics can be returned within 10 days of delivery",
        "Today's date: 20 November",
    ]
    user_input = "Can I still return my earbuds?"
    print(build_prompt(instruction, context_items, user_input))
```

Running it prints:

```text
Answer the customer's question using only the context below. If the context does not contain the answer say so.

<context>
- Customer: Priya Sharma, Gold member since 2021
- Order 4417: wireless earbuds, delivered on 12 November
- Return policy: electronics can be returned within 10 days of delivery
- Today's date: 20 November
</context>

<question>
Can I still return my earbuds?
</question>
```

The second script assembles context from conversation history a tool result and a document into chat messages and keeps the total under a token budget using tiktoken (pip install tiktoken). The budget is tiny so the trimming is visible.

```python
import tiktoken

encoding = tiktoken.get_encoding("o200k_base")


def tokens(text):
    return len(encoding.encode(text))


def assemble_messages(system_prompt, history, tool_results, documents, question, budget):
    context_parts = [f"[tool] {r}" for r in tool_results] + [f"[document] {d}" for d in documents]
    user_message = "Context:\n" + "\n".join(context_parts) + f"\n\nQuestion: {question}"
    kept_history = list(history)
    used = tokens(system_prompt) + tokens(user_message) + sum(tokens(m["content"]) for m in kept_history)
    while kept_history and used > budget:
        for dropped in kept_history[:2]:
            used -= tokens(dropped["content"])
        kept_history = kept_history[2:]
    messages = [{"role": "system", "content": system_prompt}] + kept_history
    messages.append({"role": "user", "content": user_message})
    return messages, used


if __name__ == "__main__":
    history = [
        {"role": "user", "content": "Hi, I ordered earbuds last week."},
        {"role": "assistant", "content": "Thanks Priya. How can I help with order 4417?"},
        {"role": "user", "content": "They stopped charging."},
        {"role": "assistant", "content": "Sorry to hear that. Let me check your options."},
    ]
    messages, used = assemble_messages(
        system_prompt="You are a support assistant for an Indian electronics store. Be brief.",
        history=history,
        tool_results=["get_order(4417) -> delivered 12 November, wireless earbuds"],
        documents=["Electronics can be returned within 10 days of delivery."],
        question="Can I still return them? Today is 20 November.",
        budget=85,
    )
    for m in messages:
        print(f"{m['role']:>9}: {m['content'].replace(chr(10), ' | ')[:70]}")
    print("Tokens used:", used)
```

Running it prints:

```text
   system: You are a support assistant for an Indian electronics store. Be brief.
     user: They stopped charging.
assistant: Sorry to hear that. Let me check your options.
     user: Context: | [tool] get_order(4417) -> delivered 12 November, wireless e
Tokens used: 77
```

### 7.2 Code explanation

- build_prompt keeps the instruction the context and the question in separate labelled sections so the model knows which text is background and which is the request.
- The instruction tells the model to answer only from the context and to say so when the answer is missing which reduces made up answers.
- assemble_messages puts the tool result and the document into the latest user message under a Context heading and keeps the system prompt separate.
- When the total is over budget the oldest pair of turns is dropped first. The order number is still available because the fresh tool result carries it.

### 7.3 Best coding practices

- Track the size of assembled context and trim it proactively before hitting the model's hard context window limit.
- Prioritize the most relevant recent context over older less relevant information when trimming is necessary.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken and Hugging Face tokenizers for measuring how much of the context window assembled context uses.
- The official MCP SDKs which provide the message structures that carry tool results and resources between client and server.

### 8.2 Frameworks

LangChain and LangGraph covered in their own categories later in the course provide message trimming summarisation and memory utilities for long running sessions.

### 8.3 Tools

Provider playgrounds show exactly which messages you are sending and MCP Inspector shows what context an MCP server is providing which helps debug what the model actually receives.

### 8.4 When to use each

Use simple manual context assembly for small applications and a framework's context management utilities once sessions grow long and complex.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Well-managed context lets an AI model give coherent well-informed responses across a long session.
- Combining tool results resources and history gives the model a much fuller picture than any single source alone.

### 9.2 Drawbacks

- Context grows quickly and unmanaged growth eventually exceeds the model's context window.
- Deciding what to trim when context gets too large is a genuinely hard problem without a universal answer.

### 9.3 Trade-offs

Keeping more context available trades increased processing cost and window usage for potentially more informed AI model responses.

### 9.4 Common mistakes

- Letting context accumulate indefinitely without any trimming strategy eventually exceeding the model's window.
- Trimming context carelessly accidentally dropping information the model still actually needs.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice actively monitors context size and applies a deliberate trimming or summarization strategy before hitting hard limits.

### 10.2 Optimization techniques

Summarise or compress older context rather than dropping it entirely so important facts survive in fewer tokens.

### 10.3 Performance recommendations

Keep assembled context as focused as possible since a larger context generally means slower and more costly AI model processing.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's prompting documentation recommends wrapping documents and other context in XML tags and placing long documents before the question. Anthropic also created the Model Context Protocol as an open standard for supplying context from external tools and data to models.

### 11.2 OpenAI

OpenAI's prompt engineering guide recommends giving the model reference text and using delimiters to mark distinct parts of the input so the model can tell context from instructions.

### 11.3 Google

Google's Gemini prompting guidance lists adding contextual information as a core strategy and shows how examples and background change the output.

### 11.4 Retrieval systems

Retrieval augmented generation used by tools such as Perplexity and many enterprise assistants is built entirely on fetching relevant documents at question time and inserting them as context.

### 11.5 Production architecture

A typical production system actively tracks context size and applies trimming or summarization before ever hitting a hard model limit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple context assembler that combines conversation history and tool results then trims older entries once a size limit is reached.

### 12.2 Step-by-step implementation

1. Track conversation history as a growing list of messages.
2. Add tool results and resource content into this same assembled context.
3. Set a maximum size limit and trim the oldest entries once it is exceeded.
4. Confirm the most recent relevant context is always preserved.

### 12.3 Production-ready approach

A production-ready approach actively monitors context size in real time rather than discovering a limit has been exceeded only after a request fails.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a request failing with a context length error or a framework silently trimming old turns so the model loses information it still needed. Another is pasting context without delimiters so the model treats part of a document as an instruction.

### 13.2 Debugging techniques

When a model seems to have lost track of earlier context check whether that information was trimmed during context assembly.

### 13.3 Monitoring

Track context size over the course of a session watching for it approaching the model's hard window limit.

### 13.4 Logging

Log what gets trimmed from context and when making it easier to diagnose cases where the model seems to have missing information.

### 13.5 Security

Treat context from documents web pages and tool results as untrusted data. It can contain hidden instructions (prompt injection) so keep it clearly delimited and never let it override the system prompt. Also avoid putting sensitive personal data into context that gets logged or stored longer than necessary.

### 13.6 Cost optimization

Smaller well-curated context directly reduces AI model processing cost since most providers charge based on context size.

---

## 14. Summary

### 14.1 Key takeaways

- Context is the background information beside the instruction input and output format that lets a model answer specifically.
- In applications it is assembled from history documents tool results and in MCP apps resources.
- Separate context clearly from instructions and keep only what is relevant.
- Context accumulates across a session and must be actively managed to stay within window limits.

### 14.2 Important points to remember

- A model knows only its training data and what is in the current request.
- Use delimiters and tell the model to answer only from the given context.
- Treat context from documents and tools as untrusted data.

### 14.3 Quick revision

Context is the background information you put in front of a model so it can answer specifically. It comes from your own prompt text conversation history documents and tool results and it must be clearly separated from instructions and kept within the context window.

