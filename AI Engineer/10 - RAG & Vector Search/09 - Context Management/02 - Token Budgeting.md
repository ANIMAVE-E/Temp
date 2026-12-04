# Token Budgeting

*AI Engineer › RAG & Vector Search › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/token-budgeting

The previous lesson closed the Re-Ranking module with the lost in the middle problem. This lesson opens the Context Management module with token budgeting which decides how to spend a model's limited context window across everything a RAG prompt has to carry.

![A limited total token budget split across system prompt retrieved context and room left for generation](../images/token-budgeting/1785845084493-901929137.png)

*This is exactly what token budgeting does: it allocates a limited context window across everything a prompt needs to include.*

---

## 1. Introduction

### 1.1 What is it?

Token budgeting means planning in advance how many tokens each part of a request may use. A RAG request usually has five parts: the system prompt the retrieved context the conversation history the user's question and the space kept free for the model's answer. All five share one context window.

### 1.2 Why does it exist?

It exists because the context window is a fixed shared limit and the parts compete for it. Input tokens and output tokens both count. If the total goes over the limit the API returns an error or a framework silently drops content. Every token also costs money and adds latency so a budget keeps cost predictable too.

### 1.3 Why should you learn it?

Budgeting is something you will write in almost every RAG or chatbot project. It is also where many production bugs come from such as answers cut off halfway or the most useful chunk quietly dropped from a long prompt.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A family planning its monthly salary sets aside rent and EMIs first because they are fixed. The rest is split between groceries and savings and if one month needs more groceries savings shrink. Token budgeting works the same way. The system prompt and answer space are fixed costs and context and history share what is left.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system sometimes exceeds its context limit because retrieved context conversation history and system instructions were never deliberately allocated space. Token budgeting solves this by planning space for each in advance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without token budgeting a RAG system risks unpredictably truncating important content whenever the combined input happens to exceed the context window.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token | The unit of text a model reads and writes. In English one token is about 4 characters or three quarters of a word |
| Context window | The maximum number of tokens (input plus output) a model can handle in one request |
| Token budgeting | Planning how many tokens each part of the prompt may use |
| Output reserve | Tokens kept free for the model's answer. Usually set through max_tokens or max_output_tokens |
| Allocation | The share of the budget given to one part such as retrieved context or history |
| Tokenizer | The model specific program that splits text into tokens. Different models split the same text differently |

### 3.2 Fundamental principles

A total token budget is divided across the system prompt the retrieved context the conversation history the question and the output reserve. Fixed parts are counted first and variable parts share the rest.

![A total token budget divided across system prompt retrieved context conversation history and response space](../images/token-budgeting/1785792794903-811860653.png)

*This deliberate division is exactly what token budgeting accomplishes turning a single fixed resource into planned predictable allocations.*

### 3.3 Important components

- The system prompt with instructions which is usually small and fixed.
- Retrieved context from the retrieval and re-ranking modules which is usually the largest variable part.
- Conversation history which grows with every turn unless it is trimmed or summarised.
- The output reserve which must be set aside before anything else. For reasoning models the hidden reasoning tokens also come out of the output allowance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Look up the model's context window and its maximum output tokens.
> - Count the system prompt and the question with the model's own tokenizer and set aside the output reserve.
> - Split the remaining tokens between retrieved context and history (for example 70 to 30).
> - Fill the context share with chunks in rank order and the history share with the newest turns first. Give any unused context tokens to history.

### 4.2 Internal processing

If the budget is exceeded the API rejects the request or a framework trims content in a way you did not choose. With the OpenAI Responses API for example the truncation setting is disabled by default so an oversized request fails. Setting it to auto drops older conversation items instead. If the budget is respected you decide exactly what gets cut.

![Budget exceeded resulting in content getting truncated and budget respected resulting in all content fitting correctly](../images/token-budgeting/1785792796447-723846877.png)

*This contrast is exactly why deliberate token budgeting matters avoiding the unpredictable truncation that comes from not planning allocations in advance.*

### 4.3 Data flow

A simple follow up such as and what about COD orders? needs little new context but depends heavily on history. A fresh detailed question needs more retrieved context and less history. Good budgets shift the split based on the request.

![A simple query needing less context and leaving more room for history and a complex query needing more context and leaving less room for history](../images/token-budgeting/1785792798034-58484134.png)

*This dynamic adjustment shows that token budgeting does not have to be a fixed one-size-fits-all allocation across every query.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When the budget is tight use a clear priority order. Always keep the system prompt and the output reserve. Next keep the most relevant retrieved chunks. Keep recent history after that and drop or summarise the oldest turns first.

![Priority when budget is tight with system prompt always kept first most relevant retrieved context second and recent conversation history third](../images/token-budgeting/1785792799520-512007619.png)

*This priority order gives a concrete plan for what to trim first when the total content genuinely exceeds the available budget.*

### 5.2 Component interaction

- Token budgeting works on the output of top-K selection from the previous module. The chunks kept there are what fills the context share.
- Short context also reduces the lost in the middle problem covered in the previous lesson.
- Context filtering covered in the next lesson removes irrelevant chunks before they compete for budget.

### 5.3 Scalability considerations

Context windows of 128K to 1M tokens make overflow less common but budgeting still matters. Cost grows with every input token so a chat that resends 50,000 tokens of history on every turn gets expensive fast. Self hosted models often run with smaller windows such as 8K or 32K to save GPU memory.

### 5.4 Where it fits in production

Token budgeting fits into every production RAG system as a standard practice for reliably assembling prompts within context limits.

---

## 6. Examples

### 6.1 Beginner example

Token counts differ by tokenizer and by language. Hindi text took more than twice as many tokens with the older cl100k_base tokenizer as with the newer o200k_base one. This matters for Indian apps that mix English and Indian languages.

```python
import tiktoken

texts = {
    "English": "Please share the refund status of my order.",
    "Hindi": "कृपया मेरे ऑर्डर के रिफंड की स्थिति बताएं।",
}
for name in ("cl100k_base", "o200k_base"):
    enc = tiktoken.get_encoding(name)
    counts = {lang: len(enc.encode(t)) for lang, t in texts.items()}
    print(name, counts)
```

Output:

```text
cl100k_base {'English': 9, 'Hindi': 42}
o200k_base {'English': 9, 'Hindi': 17}
```

### 6.2 Intermediate example

The full implementation in section 7 builds a prompt for a deliberately tiny 220 token window so you can see chunks and history turns being dropped. To make it dynamic change context_share per request. For example use 0.4 for short follow up questions and 0.8 for fresh detailed questions.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A typical support chatbot on a 128K model might fix 1,500 tokens for the system prompt and 2,000 for the answer. It then caps retrieved context at 6,000 tokens and history at 4,000 tokens even though far more would fit. The caps keep cost and latency steady and older turns are summarised once they no longer fit.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete token budgeting function. It counts tokens with tiktoken reserves the fixed parts fills retrieved chunks in rank order and then keeps the newest history turns that fit.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")


def count(text):
    return len(enc.encode(text))


def build_prompt(window, system, question, chunks, history, output_reserve, context_share=0.7):
    fixed = count(system) + count(question)
    remaining = window - fixed - output_reserve
    if remaining <= 0:
        raise ValueError("System prompt question and output reserve alone exceed the window")

    context_budget = int(remaining * context_share)
    picked, used_context = [], 0
    for chunk in chunks:
        cost = count(chunk)
        if used_context + cost <= context_budget:
            picked.append(chunk)
            used_context += cost

    history_budget = remaining - used_context
    kept, used_history = [], 0
    for turn in reversed(history):
        cost = count(turn)
        if used_history + cost > history_budget:
            break
        kept.insert(0, turn)
        used_history += cost

    report = {
        "system + question": fixed,
        "context": used_context,
        "history": used_history,
        "output reserve": output_reserve,
        "chunks kept": f"{len(picked)} of {len(chunks)}",
        "turns kept": f"{len(kept)} of {len(history)}",
    }
    return picked, kept, report


system = "You are a support assistant for an Indian electronics store. Answer only from the context."
question = "My mixer arrived broken. How do I get my money back?"
chunks = [
    "Damaged items: upload a photo of the product and box within 48 hours of delivery to start a refund.",
    "Refunds go to the original payment method within 7 working days. UPI refunds are usually faster.",
    "Cash on delivery refunds need your bank account number and IFSC code.",
    "Exchange is available for size and colour issues on clothing within 10 days.",
]
history = [
    "User: Hi, I ordered a mixer last week.",
    "Assistant: Thanks. How can I help with your mixer order?",
    "User: It came today.",
    "Assistant: Great. Is everything okay with the delivery?",
]

picked, kept, report = build_prompt(window=220, system=system, question=question,
                                     chunks=chunks, history=history, output_reserve=100)
for name, value in report.items():
    print(f"{name:18s} {value}")
```

Output:

```text
system + question  30
context            58
history            30
output reserve     100
chunks kept        3 of 4
turns kept         3 of 4
```

The total is 30 + 58 + 30 + 100 = 218 tokens which fits the 220 token window. The least relevant chunk about clothing exchange and the oldest history turn were dropped.

### 7.2 Code explanation

- fixed counts the system prompt and question first and the output reserve is subtracted before anything else.
- context_budget takes 70 percent of what is left and chunks are added in rank order. A chunk that does not fit is skipped so a shorter one later can still fit.
- history_budget gets everything the context did not use so no tokens are wasted.
- History is walked from newest to oldest and stops at the first turn that does not fit so the conversation stays continuous.

### 7.3 Best coding practices

- Count tokens with the tokenizer of the exact model you call. Use the provider's token counting endpoint when there is no local tokenizer.
- Always set max_tokens or max_output_tokens to match your output reserve.
- Leave a small safety margin because chat formatting adds a few tokens per message that plain text counting does not see.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken for OpenAI models (o200k_base for GPT-4o and newer models).
- Hugging Face tokenizers and AutoTokenizer for open models such as Llama Qwen and Mistral.
- Provider token counting APIs such as Anthropic messages.count_tokens and Gemini models.count_tokens.

### 8.2 Frameworks

LangChain has trim_messages to cut chat history to a token limit and LlamaIndex has ChatMemoryBuffer with a token_limit. Both still need you to choose the limits.

### 8.3 Tools

Provider dashboards and tracing tools such as LangSmith and Langfuse show input and output tokens per request so you can check real usage against your budget.

### 8.4 When to use each

Apply deliberate token budgeting whenever a RAG system combines multiple variable-length content sources into a single prompt.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents unpredictable content truncation by planning allocations in advance.
- Allows dynamic query-aware adjustment of how budget gets spent.

### 9.2 Drawbacks

- Adds some implementation complexity compared to simply passing all available content.
- Requires accurate token counting specific to the language model in use.

### 9.3 Trade-offs

A bigger context share can make answers more complete but leaves less room for history and raises cost. A bigger history share helps follow up questions but can crowd out the chunks that actually answer the question.

### 9.4 Common mistakes

- Not reserving explicit space for the model's response causing it to run out of room mid-answer.
- Using inaccurate or generic token counting instead of the specific model's actual tokenizer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always reserves explicit space for system instructions and expected response length before allocating the rest.

### 10.2 Optimization techniques

Adjust budget allocation dynamically based on query complexity giving more space to context for complex questions.

### 10.3 Performance recommendations

Monitor actual token usage against allocated budgets in production catching cases where allocations need adjustment.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI Responses API takes max_output_tokens and a truncation setting. Reasoning tokens used by reasoning models count against the output limit so the reserve must cover them too.

### 11.2 Anthropic

The Anthropic Messages API requires max_tokens on every request and offers a count_tokens endpoint to measure a prompt before sending it.

### 11.3 Google

The Gemini API offers a count_tokens method and reports prompt and response token counts in usage metadata.

### 11.4 LangChain

LangChain provides trim_messages which keeps the last messages that fit a max_tokens limit using a token counter you supply.

### 11.5 LlamaIndex

LlamaIndex chat engines use a ChatMemoryBuffer whose token_limit caps how much history is sent with each request.

### 11.6 Hugging Face

Hugging Face tokenizers let you count tokens locally for open models and chat templates show exactly how many extra tokens the message formatting adds.

### 11.7 Production architecture

A typical production RAG system implements explicit token budgeting logic reliably assembling prompts within context limits across varied queries.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a token budgeting system for a conversational RAG application and test it across queries of varying complexity.

### 12.2 Step-by-step implementation

1. Implement accurate token counting for the target language model.
2. Build a budgeting function reserving space for system prompt response context and history.
3. Test with queries requiring varying amounts of retrieved context.
4. Confirm the assembled prompt always stays within the model's context window.

### 12.3 Production-ready approach

A production-ready approach dynamically adjusts budget allocation based on query characteristics monitored continuously against actual usage patterns.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are counting characters or words instead of tokens. Another is using the wrong tokenizer for the model and forgetting the output reserve so answers stop halfway with a finish reason of length.

### 13.2 Debugging techniques

If answers are cut off check the finish reason in the response. If requests fail with context length errors log the token count of each part of the prompt to see which part grew.

### 13.3 Monitoring

Monitor actual token usage across each budget category catching allocations that consistently run over or under their planned share.

### 13.4 Logging

Log the token budget allocation used for each request making it easier to debug context-related issues.

### 13.5 Security

Ensure budget trimming logic never accidentally drops access control or safety-related content from the system prompt.

### 13.6 Cost optimization

Careful token budgeting avoids wasting tokens on unnecessary content directly reducing language model cost per request.

---

## 14. Summary

### 14.1 Key takeaways

- Token budgeting deliberately allocates a limited context window across different content types.
- It should reserve explicit space for system instructions and expected response length.
- Allocation can be adjusted dynamically based on query complexity.

### 14.2 Important points to remember

- Use accurate model-specific token counting rather than rough estimates.
- Reserve response space explicitly to avoid mid-answer truncation.
- The next lesson covers context filtering removing irrelevant content before it uses budget.

### 14.3 Quick revision

Token budgeting deliberately allocates a limited context window across system instructions retrieved context conversation history and response space preventing unpredictable truncation. The next lesson covers context filtering exploring how removing irrelevant content before it competes for budget further improves efficiency.

