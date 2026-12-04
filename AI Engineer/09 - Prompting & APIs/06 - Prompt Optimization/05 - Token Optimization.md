# Token Optimization

*AI Engineer › Prompting & APIs › Prompt Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/token-optimization

The previous lessons covered prompt compression and prompt caching both specific techniques. This lesson covers token optimization more broadly: taking a holistic view across an entire application to identify and reduce every meaningful source of unnecessary token usage.

![Unmanaged token usage across a system given holistic token optimization applied resulting in lower cost and latency across every layer](../images/token-optimization/1785883015008-631733957.png)

*This is exactly what token optimization achieves: taking a broad system-wide view to reduce token usage across every layer not just one prompt.*

---

## 1. Introduction

### 1.1 What is it?

Token optimization is the broader practice of auditing and reducing token usage across an entire application including prompts injected context and generated output.

### 1.2 Why does it exist?

Token optimization exists because cost and latency come from every token flowing through a system not just from the prompt text itself making a narrow focus on one piece insufficient.

### 1.3 Why should you learn it?

This lesson ties together prompt compression and caching covered in the previous two lessons into a complete system-wide approach to managing token cost.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reducing a household's overall energy bill means looking at every appliance and habit not just one light bulb. Token optimization takes that same whole-system view across everything contributing to an application's token usage.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team compressed their main prompt but still saw high costs until they realized a large chunk of unnecessary retrieved context was also being included on every request. Auditing the whole pipeline not just the prompt revealed the bigger savings opportunity.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Prompt compression and prompt caching both covered in the previous two lessons are specific tools. Token optimization is the overall discipline of knowing when and where to apply each one across a full system.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token optimization | Reducing token usage holistically across an entire application |
| Token audit | Measuring how many tokens each part of a request uses and what each part costs |
| Token budget | The maximum tokens an application allows per request for each part such as context or output |
| Input tokens | Everything you send: system prompt, tool definitions, retrieved context, chat history and the question |
| Output tokens | Everything the model generates including hidden reasoning tokens on reasoning models |
| Output bounding | Limiting answer length through instructions and a max output tokens setting |

### 3.2 Fundamental principles

Compression alone optimizes one specific prompt. Token optimization instead takes a holistic view across prompts and context and outputs.

![Compression alone optimizing one specific prompt compared with token optimization taking a holistic view across prompts context and outputs](../images/token-optimization/1785883017298-149358678.png)

*This comparison shows exactly why token optimization needs to look beyond just the prompt text to find the biggest savings opportunities.*

Input and output tokens are not equal. Most providers charge several times more for an output token than for an input token. Output is also generated one token at a time so long answers are slow as well as costly. Reasoning models add hidden reasoning tokens that are billed as output. A short instruction such as answer in at most three sentences can therefore save more money than trimming hundreds of input tokens.

Some input costs are easy to miss. Tool definitions are sent as input on every call. Chat history grows with every turn so a long conversation resends the same old messages again and again. Language matters too. Older tokenizers split Hindi and other Indian scripts into many more tokens than English while newer ones are much better.

### 3.3 Important components

- Prompt compression and caching from the previous two lessons as specific optimization tools.
- Context management that controls how much retrieved context and chat history gets included.
- Output bounding that asks for concise answers and sets a max output tokens limit as a safety net.
- Model choice that sends easy requests to a smaller and cheaper model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Audit token usage across the whole application.
> - Identify the biggest sources of unnecessary tokens.
> - Apply targeted fixes to each source.
> - Overall token usage drops across the whole system.

### 4.2 Internal processing

Every provider returns a usage object with input and output token counts for each call. A token audit logs these counts per feature and also counts each part of the prompt separately with a tokenizer. You then multiply by the input and output prices to see where the money goes. Fix the biggest share first. Then rerun your test set to make sure quality did not drop and measure again.

![Auditing token usage across the whole application identifying the biggest sources of unnecessary tokens applying targeted fixes overall token usage dropping across the system](../images/token-optimization/1785883019011-170551261.png)

*This flow is exactly the disciplined system-wide process behind genuine token optimization rather than fixing just one narrow piece.*

### 4.3 Data flow

Key levers for reducing token usage include prompt compression and caching limiting retrieved or injected context and requesting concise bounded output.

![Levers for reducing token usage including prompt compression and caching limiting retrieved or injected context and requesting concise bounded output](../images/token-optimization/1785883020754-447121799.png)

*Applying these levers together is exactly what produces meaningful system-wide token savings rather than a single isolated fix.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application with multiple token-consuming components audits and optimizes each one individually. Total token usage gets reduced across the system producing meaningful cost and latency improvement overall.

![An application with multiple token-consuming components each audited and optimized individually total token usage reduced across the system meaningful cost and latency improvement overall](../images/token-optimization/1785883022551-225776717.png)

*This end-to-end view is exactly how token optimization delivers meaningful compounding savings by addressing every significant source of token usage.*

### 5.2 Component interaction

- The next lesson covers context window optimization making the most of a limited context budget.
- This builds on prompt compression and prompt caching from the previous two lessons.
- It feeds into cost optimization two lessons later which looks at model choice and spending at the business level.

### 5.3 Scalability considerations

A systematic token optimization audit pays off proportionally more for applications operating at high request volumes where small per-request savings compound significantly.

### 5.4 Where it fits in production

Production teams periodically run a full token audit across their AI pipeline rather than optimizing individual prompts in isolation.

---

## 6. Examples

### 6.1 Beginner example

An app replies to users in Hindi and English. The same sentence is counted with two tokenizers. Older tokenizers split Hindi into many small pieces so the same message costs far more.

```python
import tiktoken

english = "Your refund will reach your bank account within five working days."
hindi = "आपका रिफंड पांच कार्य दिवसों के भीतर आपके बैंक खाते में पहुंच जाएगा।"

for name in ["cl100k_base", "o200k_base"]:
    enc = tiktoken.get_encoding(name)
    print(f"{name}: English {len(enc.encode(english))} tokens, Hindi {len(enc.encode(hindi))} tokens")
```

Output:

```text
cl100k_base: English 12 tokens, Hindi 70 tokens
o200k_base: English 12 tokens, Hindi 18 tokens
```

With cl100k_base the Hindi sentence uses almost six times the tokens of the English one. With o200k_base used by newer OpenAI models the gap is much smaller. When you serve Indian languages measure with the tokenizer of the model you actually use.

### 6.2 Intermediate example

A chatbot resends the whole conversation on every turn. The code compares that with keeping only the last four turns plus a short summary of older ones.

```python
system_tokens = 800
tokens_per_turn = 150
turns = 20

full_history_total = 0
for turn in range(1, turns + 1):
    full_history_total += system_tokens + tokens_per_turn * turn

window = 4
summary_tokens = 200
windowed_total = 0
for turn in range(1, turns + 1):
    kept_turns = min(turn, window)
    summary = summary_tokens if turn > window else 0
    windowed_total += system_tokens + summary + tokens_per_turn * kept_turns

print(f"Resend full history: {full_history_total:,} input tokens over {turns} turns")
print(f"Last {window} turns plus a summary: {windowed_total:,} input tokens")
print(f"Saved: {(1 - windowed_total / full_history_total) * 100:.0f}%")
```

Output:

```text
Resend full history: 47,500 input tokens over 20 turns
Last 4 turns plus a summary: 30,300 input tokens
Saved: 36%
```

The longer the conversation the bigger the saving because full history grows with every turn. The next lesson on context window optimization looks at how to choose what to keep.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team audits its RAG pipeline and finds retrieved documents are 60 percent of input tokens. Many chunks are never used in the answers. They retrieve fewer and shorter chunks and add an instruction to keep answers under 120 words. They then rerun their test set and confirm answer quality did not drop.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a token audit for one request. It counts each part with a real tokenizer and weights input and output by price. The prices are example values in dollars per million tokens. Use your provider's current price list.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")

INPUT_PRICE = 1.25
OUTPUT_PRICE = 10.00


def count(text):
    return len(enc.encode(text))


def audit_request(parts, expected_output_tokens):
    rows = {name: (count(text), INPUT_PRICE) for name, text in parts.items()}
    rows["output"] = (expected_output_tokens, OUTPUT_PRICE)
    costs = {name: tokens * price / 1_000_000 for name, (tokens, price) in rows.items()}
    total_cost = sum(costs.values())
    for name, (tokens, _) in rows.items():
        print(f"{name:18} {tokens:6} tokens  {costs[name] / total_cost * 100:5.1f}% of cost")
    print(f"{'total':18} {sum(t for t, _ in rows.values()):6} tokens  ${total_cost * 1000:.2f} per 1,000 requests")


if __name__ == "__main__":
    parts = {
        "system_prompt": "You are a support assistant for an online store. Answer only from the context. " * 4,
        "tool_definitions": '{"name": "get_order", "description": "Look up an order by id", "parameters": {"order_id": "string"}} ' * 6,
        "retrieved_context": "Refunds are processed within five working days after the item is picked up. " * 60,
        "chat_history": "User asked about delivery dates and the assistant explained the courier process. " * 15,
        "user_question": "What is the refund policy for damaged items?",
    }
    audit_request(parts, expected_output_tokens=400)
```

Output:

```text
system_prompt          65 tokens    1.4% of cost
tool_definitions      169 tokens    3.7% of cost
retrieved_context     901 tokens   19.8% of cost
chat_history          196 tokens    4.3% of cost
user_question           9 tokens    0.2% of cost
output                400 tokens   70.5% of cost
total                1740 tokens  $5.68 per 1,000 requests
```

Output is under a quarter of the tokens but about 70 percent of the cost because output costs eight times more here. Retrieved context is the biggest input part. These are the two places to optimize first.

### 7.2 Code explanation

- count uses the o200k_base tokenizer so each number is a real token count and not a guess.
- audit_request prices input parts at INPUT_PRICE and the expected output at OUTPUT_PRICE and prints each part's share of the cost.
- The table shows that the part with the most tokens is not always the part with the most cost. Always look at cost and not only at token count.

### 7.3 Best coding practices

- Audit token usage and cost across every part of a request not just the prompt text.
- Log the usage object returned by the API for every call so the audit uses real numbers from production.
- Re-run the audit and the test set after each optimization pass to confirm real savings with no quality loss.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken for counting OpenAI tokens and the token counting endpoints in the Anthropic and Gemini SDKs.
- The usage object in every provider SDK which reports input and output and cached tokens per call.

### 8.2 Frameworks

RAG frameworks such as LlamaIndex and LangChain covered in the Frameworks and Tools module let you set how many chunks to retrieve and how large each chunk is. These two settings control most of the context tokens.

### 8.3 Tools

Observability tools such as Langfuse and LangSmith and Helicone record token usage and cost per request so you can break it down by feature and by prompt version.

### 8.4 When to use each

Run a full token optimization audit for any application at meaningful scale especially where cost has become a significant operating expense.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A system-wide audit often reveals bigger savings opportunities than optimizing a single prompt in isolation.
- It produces a clear measurable picture of where token cost is actually coming from.

### 9.2 Drawbacks

- A full audit takes more time and coordination than a single narrow optimization pass.
- Optimizing one component like context in isolation can sometimes hurt quality if not carefully tested.

### 9.3 Trade-offs

Token optimization trades some added audit and coordination effort for a more complete often larger reduction in overall cost and latency.

### 9.4 Common mistakes

- Focusing narrowly on prompt text while ignoring larger token consumers like retrieved context.
- Cutting token usage aggressively without re-testing that quality is preserved across the whole system.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice runs periodic system-wide token audits rather than one-off optimization of individual prompts.

### 10.2 Optimization techniques

Prioritize optimizing the component contributing the most tokens first since it typically offers the largest savings opportunity.

### 10.3 Performance recommendations

Track total token usage per request over time watching for growth that signals a new optimization opportunity has emerged.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API returns usage metadata with prompt and output token counts for each call and offers a count tokens method so teams can measure requests before sending them.

### 11.2 OpenAI

OpenAI's latency optimization guide asks developers to generate fewer tokens and use fewer input tokens. Its reasoning models expose a reasoning effort setting that changes how many reasoning tokens are used.

### 11.3 Anthropic

Anthropic's API reports input and output and cache tokens per call and offers a token counting endpoint. Its docs also note that tool definitions add input tokens to every request.

### 11.4 Helicone and Langfuse

Open source observability tools such as Helicone and Langfuse log every LLM call with its token counts and cost so teams can find the most expensive features.

### 11.5 Amazon

Amazon Bedrock publishes input token and output token metrics in CloudWatch so teams can track token usage per model.

### 11.6 Microsoft

Azure OpenAI reports token usage per deployment in Azure Monitor and lets teams set tokens per minute quotas for each deployment.

### 11.7 Production architecture

A typical production architecture periodically runs a full token audit across its AI pipeline addressing prompts context and output together.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small token audit tool breaking down estimated token usage across system prompt context and expected output for a sample request.

### 12.2 Step-by-step implementation

1. Define a sample request with system prompt context and user question.
2. Estimate token usage for each component separately.
3. Identify the component contributing the most tokens.
4. Apply a targeted optimization to that specific component.

### 12.3 Production-ready approach

A production-ready approach runs periodic full-system token audits prioritizes the largest contributors and re-measures after each optimization pass.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is optimizing prompt text extensively while a much larger unnoticed source of tokens like retrieved context remains unaddressed.

### 13.2 Debugging techniques

When cost remains high despite prompt optimization run a full component-level audit to find where the remaining token usage is actually concentrated.

### 13.3 Monitoring

Monitor token usage broken down by component over time watching for a new component quietly becoming the dominant cost driver.

### 13.4 Logging

Log per-component token counts for each request making it possible to analyze where token usage is actually concentrated across the system.

### 13.5 Security

Ensure token optimization efforts like trimming context do not accidentally remove information needed for safety or accuracy.

### 13.6 Cost optimization

A full token audit usually reveals more savings than optimizing a single part in isolation. Look at output length and model choice early because output tokens are the most expensive tokens.

---

## 14. Summary

### 14.1 Key takeaways

- Token optimization takes a holistic view across an entire application not just one prompt.
- It combines prompt compression caching context management and output bounding together.
- A full audit often reveals bigger savings opportunities than optimizing any single component alone.

### 14.2 Important points to remember

- Audit token usage across every component of a request not just the prompt text.
- Prioritize the biggest contributor first for the largest savings.
- The next lesson covers context window optimization making the most of a limited context budget.

### 14.3 Quick revision

Token optimization takes a holistic system-wide view of token usage combining prompt compression caching context management and output bounding together. The next lesson covers context window optimization making the most of a limited context budget.

