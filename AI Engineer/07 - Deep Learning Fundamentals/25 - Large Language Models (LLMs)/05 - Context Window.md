# Context Window

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/context-window

The previous lesson covered next token prediction which uses all previous tokens to guide generation. This lesson covers the context window which is the limit on how many tokens a model can actually use at once.

![All tokens a model can consider at once limited to a fixed maximum length forming the context window](../images/context-window/1785844121224-740260768.png)

*This is exactly what a context window is: the maximum amount of text a model can actually consider at one time.*

---

## 1. Introduction

### 1.1 What is it?

The context window is the maximum number of tokens a language model can work with in a single call. It covers everything: the system instructions the conversation history any pasted documents and the tokens the model generates in its reply.

### 1.2 Why does it exist?

The context window exists because processing text requires compute and memory that grows with sequence length forcing every model to have some fixed maximum limit.

### 1.3 Why should you learn it?

The context window decides how long a document you can send how much chat history you can keep and how much room is left for the answer. It is one of the first numbers to check when picking a model for a real application.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person can only hold a limited amount of information in short-term memory during a conversation before earlier details start to fade. A language model's context window works the same way holding only a limited amount of recent text at once.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a long-running chat assistant notices it forgets details mentioned earlier in a lengthy conversation. Understanding the context window explains exactly why this happens and how to work around it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear understanding of the context window applications risk silently losing important earlier information once a conversation grows too long.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context window | The maximum number of tokens a model can handle in one call counting input and output together |
| Context length | Another common term for the size of the context window |
| Truncation | Cutting off text that no longer fits within the context window. Usually the oldest text is dropped |
| Max output tokens | A separate limit many APIs set on how many tokens the reply itself may contain |
| KV cache | Stored attention keys and values for every token in the window. Its memory grows with the number of tokens |
| Stateless model | The model keeps no memory between calls. The application must resend any history it wants the model to see |

### 3.2 Fundamental principles

In a very long conversation only the most recent tokens fit in the context window. Older text gets cut off once the limit is reached. The model does not remember anything on its own between calls. Each request the application sends is the whole context so whatever the application leaves out is simply gone for the model.

![A very long conversation having only the most recent tokens fit in the context window with older text getting cut off](../images/context-window/1785775275325-158783052.png)

*This cutoff behavior is the practical everyday consequence of the context window limit that every language model has.*

### 3.3 Important components

- A maximum token limit defining the model's context window size.
- A truncation strategy deciding which text to drop once the limit is exceeded.
- The tokens actually included covering everything the model can currently see and use.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Track the total number of tokens in the current conversation or input.
> - Compare this count against the model's maximum context window size.
> - If the count exceeds the limit remove or summarize older text to fit within the window.
> - Pass only the text that fits within the context window into the model for generation.

### 4.2 Internal processing

Internally the limit has a few sources. Models with learned position embeddings such as GPT-2 have exactly 1,024 position slots so longer input simply cannot be encoded. Models with rotary position embeddings (RoPE) can technically take longer input but quality drops sharply beyond the length they were trained on. On top of that the serving system caps the window because attention and the KV cache need memory for every token.

### 4.3 Data flow

Tokens flow into the model up to the context window limit. Anything beyond that limit either gets dropped or must be handled separately before the model ever sees it.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A small context window uses less memory and runs faster but forgets sooner. A large context window remembers more but costs more compute and memory. The memory side is easy to estimate. For a model like Llama 3 8B the KV cache needs 2 (keys and values) × 32 layers × 8 KV heads × 128 dimensions × 2 bytes which is about 128 KB per token. A full 128,000 token window therefore needs about 16 GB of GPU memory for one conversation on top of the model weights.

![A small context window using less memory and running faster but forgetting sooner and a large context window remembering more but costing more compute as the trade-off in choosing context window size](../images/context-window/1785775277174-123231026.png)

*This trade-off directly shapes how different language models are designed and priced.*

### 5.2 Component interaction

- The context window limits how much text next-token prediction covered in the previous lesson can actually consider.
- It relates closely to the attention mechanisms covered in the Attention Mechanism module since standard attention compares every token with every earlier token.
- Prompting covered in the next lesson must work within the constraints of the context window.

### 5.3 Scalability considerations

Standard self attention does work proportional to the square of the sequence length so doubling the context roughly quadruples the attention compute for processing a prompt. KV cache memory grows linearly with length. Optimisations such as FlashAttention reduce memory traffic but do not remove this growth. A long context is also not perfect memory: research such as the 2023 Lost in the Middle study found that models often use information at the start and end of a long context better than information in the middle.

### 5.4 Where it fits in production

Production applications must actively manage context window limits often summarizing or trimming older conversation history to stay within bounds.

---

## 6. Examples

### 6.1 Beginner example

Estimating how many pages of text fit within a language model's stated context window size.

A rough rule for English is that one token is about three quarters of a word. The snippet estimates how much text fits in a 128,000 token window after reserving space for the answer.

```python
context_window = 128_000
reserved_for_output = 4_000
words_per_token = 0.75
words_per_page = 500

input_tokens = context_window - reserved_for_output
words = input_tokens * words_per_token
print(f"Input budget: {input_tokens:,} tokens")
print(f"About {words:,.0f} words or {words / words_per_page:,.0f} pages")

```

Output:

```text
Input budget: 124,000 tokens
About 93,000 words or 186 pages

```

This is only an estimate. Code tables and Indian language text use more tokens per word so always count with the model's own tokenizer.

### 6.2 Intermediate example

Building a simple chat history manager that trims older messages once a conversation approaches the context window limit.

The helper below keeps the system message and then adds messages from newest to oldest until a token budget is used up.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")

def count(message):
    return len(tokenizer.encode(f"{message['role']}: {message['content']}\n"))

def trim_history(messages, budget):
    system, rest = messages[0], messages[1:]
    used = count(system)
    kept = []
    for message in reversed(rest):
        cost = count(message)
        if used + cost > budget:
            break
        kept.append(message)
        used += cost
    return [system] + list(reversed(kept)), used

messages = [
    {"role": "system", "content": "You are a helpful travel assistant."},
    {"role": "user", "content": "I am planning a trip to Jaipur in December."},
    {"role": "assistant", "content": "December is a great time. Days are pleasant and nights are cool."},
    {"role": "user", "content": "My budget is 20,000 rupees for three days."},
    {"role": "assistant", "content": "That works for a mid range hotel food and local sightseeing."},
    {"role": "user", "content": "Which forts should I see first?"},
]

trimmed, used = trim_history(messages, budget=60)
for m in trimmed:
    print(m["role"], "->", m["content"])
print("Tokens used:", used)

```

Output:

```text
system -> You are a helpful travel assistant.
user -> My budget is 20,000 rupees for three days.
assistant -> That works for a mid range hotel food and local sightseeing.
user -> Which forts should I see first?
Tokens used: 53

```

The trim worked but it dropped the message that said the trip is to Jaipur. The model can no longer answer which forts to see. This is why production systems keep a short summary of older turns such as User is planning a 3 day Jaipur trip in December instead of only dropping them.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Long running chat assistants keep the system prompt fixed then keep the most recent turns and replace older turns with a short running summary. Coding assistants and RAG systems go further and only place the most relevant files or document chunks into the window instead of everything.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that checks whether text fits within GPT-2's context window while leaving room for the reply and keeps only the most recent tokens if it does not.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
max_context_window = tokenizer.model_max_length
max_new_tokens = 200

text = "This is a long conversation history. " * 150
token_count = len(tokenizer.encode(text))
budget = max_context_window - max_new_tokens

print("Context window:", max_context_window)
print("Input tokens:", token_count)
if token_count > budget:
    print("Too long by", token_count - budget, "tokens")
    ids = tokenizer.encode(text)[-budget:]
    print("Kept the last", len(ids), "tokens")
else:
    print("Fits with room for", max_new_tokens, "output tokens")

```

Output:

```text
Context window: 1024
Input tokens: 1051
Too long by 227 tokens
Kept the last 824 tokens

```

The tokenizer also prints a warning that the sequence is longer than the model maximum. Encoding long text is fine but passing more than 1,024 tokens to GPT-2 itself would fail.

### 7.2 Code explanation

- model_max_length reads the window size from the tokenizer config instead of hard coding it. For GPT-2 it is 1,024.
- encode converts the text into tokens so we count exactly what the model would need to process.
- The budget subtracts max_new_tokens because the reply shares the same window as the input.
- Slicing with [-budget:] keeps the most recent tokens which is simple left truncation. Real applications usually trim whole messages instead of cutting mid sentence.

### 7.3 Best coding practices

- Always check token counts against the context window before sending text to a model rather than assuming it will fit.
- Reserve some space within the context window for the model's generated output not just the input text.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers providing tokenizers to count tokens against context window limits.
- LangChain and similar orchestration libraries offering built-in conversation history management for context windows.

### 8.2 Frameworks

Many application frameworks for language models include built-in tools for managing conversation history within context window limits.

### 8.3 Tools

Token counting tools help estimate context window usage before sending requests to a language model.

### 8.4 When to use each

Use simple truncation for straightforward applications. Use summarization techniques when preserving older context matters more for the task.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps compute and memory requirements predictable and bounded.
- Larger context windows enable handling longer documents and conversations directly.

### 9.2 Drawbacks

- Text beyond the context window gets lost unless actively managed.
- Larger context windows significantly increase compute cost and memory requirements.

### 9.3 Trade-offs

A larger context window preserves more information but costs more to run while a smaller one is cheaper but forgets earlier content sooner.

### 9.4 Common mistakes

- Not accounting for the context window limit when building long-running conversational applications.
- Forgetting to reserve context window space for the model's own generated output.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice actively monitors and manages token usage against context window limits in any production conversational application.

### 10.2 Optimization techniques

Summarize or compress older conversation history rather than simply dropping it preserving important context within a smaller token budget.

### 10.3 Performance recommendations

Choose a context window size appropriate for the application's typical input length balancing capability against cost.

---

## 11. Real Company Usage

### 11.1 Google

Google announced Gemini 1.5 Pro in 2024 with a context window of up to 1 million tokens and published tests on finding a single fact hidden in very long inputs.

### 11.2 OpenAI

OpenAI lists the context window and maximum output tokens separately for each model in its documentation. GPT-4.1 released in 2025 supports up to about 1 million tokens of context.

### 11.3 Meta

Meta extended Llama 3.1 to a 128,000 token context window compared with 8,192 tokens in the first Llama 3 release.

### 11.4 Anthropic

Anthropic's Claude models have offered a 200,000 token context window and Anthropic documents prompt caching so that a long fixed prefix such as a big document does not have to be fully reprocessed and billed at the full input rate on every call.

### 11.5 Amazon

Amazon's Nova Pro and Nova Lite models on Bedrock support context windows of about 300,000 tokens.

### 11.6 Microsoft

Microsoft released Phi-3 mini in two versions with 4,000 and 128,000 token context windows which shows the same model family can trade window size against cost.

### 11.7 Production architecture

A typical production conversational system tracks token usage continuously summarizing or trimming history to stay within the model's context window.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple chat history manager that keeps conversation history within a fixed context window limit.

### 12.2 Step-by-step implementation

1. Track conversation messages and their token counts as a conversation grows.
2. Set a maximum context window limit for the application.
3. Trim or summarize the oldest messages whenever the limit is approached.
4. Verify the trimmed conversation still fits comfortably within the context window.

### 12.3 Production-ready approach

A production-ready approach actively monitors token usage per conversation and applies a clear tested strategy for handling content that exceeds the context window.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not accounting for the context window at all. Depending on the API this causes an error for oversized requests or older content being silently dropped. Another is forgetting that the reply shares the window so a nearly full prompt leaves the answer cut short.

### 13.2 Debugging techniques

If a model seems to forget earlier conversation details check whether that content has fallen outside the context window.

### 13.3 Monitoring

Monitor average and maximum token usage per request in production watching for cases approaching the context window limit.

### 13.4 Logging

Log token counts alongside context window limits for each request helping diagnose truncation-related issues.

### 13.5 Security

Enforce context window limits strictly preventing malicious or accidental oversized inputs from causing unexpected failures.

### 13.6 Cost optimization

Choosing an appropriately sized context window for the application rather than defaulting to the largest available helps control compute costs.

---

## 14. Summary

### 14.1 Key takeaways

- The context window is the maximum number of tokens a model can consider at once.
- Text beyond this limit gets truncated or must be managed separately.
- Larger context windows preserve more information but cost more compute.

### 14.2 Important points to remember

- Production applications must actively manage conversation history against context window limits.
- Reserve context window space for the model's generated output not just input text.
- The next lesson covers prompting crafting input text to guide the model.

### 14.3 Quick revision

The context window sets the maximum amount of text a language model can consider at once directly shaping what it can and cannot remember. The next lesson covers prompting exploring how to craft input text within this window to effectively guide the model's output.

