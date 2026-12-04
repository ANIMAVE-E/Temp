# Prompt Compression

*AI Engineer › Prompting & APIs › Prompt Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-compression

The previous lesson covered prompt chaining. This lesson covers prompt compression a more direct optimization: reducing a prompt's length while preserving the task performance it was already achieving saving cost and improving latency.

![A long padded prompt compressed to only what genuinely matters resulting in a shorter prompt with the same task performance](../images/prompt-compression/1785882792864-182384212.png)

*This is exactly what prompt compression does: cutting a prompt down to only what genuinely matters without sacrificing task performance.*

---

## 1. Introduction

### 1.1 What is it?

Prompt compression means reducing a prompt's length by removing unnecessary words repetition or padding while preserving the task performance it was already achieving.

### 1.2 Why does it exist?

Prompt compression exists because prompts often accumulate unnecessary length over time and every extra token adds directly to both cost and latency without necessarily improving results.

### 1.3 Why should you learn it?

For any prompt reused at scale compression is one of the most direct measurable ways to reduce cost since savings apply to every single future request.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-edited piece of writing says the same thing as a bloated first draft but in fewer words without losing meaning. Prompt compression applies that same editing discipline to a prompt.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team discovered their production prompt had grown padded with redundant phrasing added over many iterations. Compressing it to only what genuinely mattered cut token usage noticeably without any drop in quality.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tokens and tokenization in Module 1 showed that token count drives cost. Prompt compression is the concrete practice of cutting that count without hurting results.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt compression | Reducing a prompt's length while preserving its task performance |
| Padding | Unnecessary words or phrasing that add length without adding value |
| Instruction tokens | The fixed task instructions and rules you wrote |
| Context tokens | Retrieved documents and chat history and examples that are added to each request |
| Compression ratio | Original token count divided by compressed token count. A 1000 token prompt cut to 250 tokens has a ratio of 4x |

### 3.2 Fundamental principles

A padded prompt has extra words that add cost not clarity. A compressed prompt instead has every word earning its place.

![A padded prompt having extra words that add cost not clarity compared with a compressed prompt where every word earns its place](../images/prompt-compression/1785882794702-92516091.png)

*This comparison shows exactly the mindset shift behind prompt compression: treating every word as something that must justify its cost.*

Before compressing anything measure where the tokens actually go. In many real apps the hand written instructions are only a few hundred tokens. The retrieved documents and few shot examples and chat history are often thousands. Cutting ten words from the instructions helps a little. Sending three relevant chunks instead of ten helps far more.

Compression is done in two broad ways. Manual compression is careful editing by a person. You remove filler and repeated rules and long examples. Automatic compression uses a tool such as LLMLingua. It uses a small language model to drop low information tokens from long context before the main model sees it. Automatic compression can cut a lot but the text it produces is hard for people to read and must be tested carefully.

### 3.3 Important components

- A review process actively looking for unnecessary words or repetition in an existing prompt.
- A verification step confirming task performance stays the same after compression.
- A tracked compression ratio measuring how much length was actually reduced.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Review the prompt for unnecessary words or repetition.
> - Remove or shorten anything not genuinely needed.
> - Test that task performance stays the same.
> - The shorter prompt achieves the same result at lower cost.

### 4.2 Internal processing

The model reads every token you send and you pay for every token you send. Polite filler such as please carefully and thoroughly adds tokens but rarely changes the answer. Repeating the same rule twice also rarely makes the model follow it better than one clear statement. Some words do carry meaning though. Output format rules and safety rules and key definitions often look short but change behaviour a lot. That is why every cut must be checked on a test set and not judged by eye.

![Reviewing the prompt for unnecessary words removing or shortening anything not needed testing that performance stays the same shorter prompt achieving the same result at lower cost](../images/prompt-compression/1785882796554-440879022.png)

*This flow is exactly the disciplined process behind compressing a prompt without accidentally hurting the results it was already achieving.*

### 4.3 Data flow

Common prompt compression techniques include removing redundant or repeated phrasing and shortening overly long examples. Using concise delimiters and labels also helps.

![Common prompt compression techniques including removing redundant or repeated phrasing shortening overly long examples and using concise delimiters and labels](../images/prompt-compression/1785882799186-784834705.png)

*Applying these techniques together is exactly what produces a genuinely leaner more cost-efficient prompt.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A high-volume application sending many requests compresses its prompt to essential content. The same task performance results at lower token cost producing meaningful savings across millions of requests.

![A high-volume application sending many requests prompt compressed to essential content same task performance at lower token cost meaningful savings across millions of requests](../images/prompt-compression/1785882800861-634828461.png)

*This end-to-end view is exactly why prompt compression matters most at scale: small per-request savings add up dramatically across high volume.*

### 5.2 Component interaction

- The next lesson covers prompt caching which reuses repeated prompt content to save cost. A long prompt that stays exactly the same across requests can sometimes be cheaper to cache than to compress.
- This connects to token optimization later in this module which looks at both input and output tokens.
- It also connects to tokens and tokenization in Module 1 since compression directly targets that same measurable unit.

### 5.3 Scalability considerations

A small compression gain per request compounds significantly at scale making compression especially valuable for prompts used across huge request volumes.

### 5.4 Where it fits in production

Production teams periodically review and compress high-volume prompt templates as a standard cost-optimization practice.

---

## 6. Examples

### 6.1 Beginner example

A padded summarization prompt is rewritten in one short sentence. The friendly persona and the repeated rule about length are removed. The token counts come from the o200k_base tokenizer used in the code section.

```text
Before (64 tokens):
You are a very helpful and friendly assistant. Please carefully and thoroughly
review the following piece of customer feedback that has been provided below,
and then please provide a clear and concise summary of the main points that the
customer is making. It is very important that the summary is short and clear.
Make sure the summary is short.

After (15 tokens):
Summarize the main points of this customer feedback in two short sentences.
```

### 6.2 Intermediate example

Few shot examples are often the biggest part of a classification prompt. Trimming each example down to its essential structure keeps the same demonstration value with far fewer tokens.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")

long_example = """Example 1
Customer message: Hello team, I hope you are all doing well. I am writing to you today
because I placed an order last week for a pair of running shoes and I have still not
received them. I checked the tracking page many times and it says nothing. I am really
upset because I needed them for a marathon this Sunday. Please help me as soon as possible.
Correct category: delivery_delay
Reason: The customer is talking about an order that has not arrived on time."""

short_example = """Message: Ordered running shoes last week, still not delivered, tracking shows nothing.
Category: delivery_delay"""

long_tokens = len(enc.encode(long_example))
short_tokens = len(enc.encode(short_example))
print(f"Long example: {long_tokens} tokens")
print(f"Short example: {short_tokens} tokens")
print(f"With 6 examples per request you save about {(long_tokens - short_tokens) * 6} tokens per request")
```

Output:

```text
Long example: 105 tokens
Short example: 20 tokens
With 6 examples per request you save about 510 tokens per request
```

The short example still shows the model the input style and the exact label format. The greeting and the story about the marathon taught the model nothing about the category.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Consider a classification service handling a few lakh requests a day. The team measures its prompt and finds that six long few shot examples are 70 percent of the input. Trimming those examples cuts the prompt by about 30 percent. They rerun the test set and see no drop in accuracy so the new version ships.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small script that measures a prompt before and after compression with a real tokenizer. It also estimates the daily saving at a given traffic and price. The price here is only an example. Check your provider's current price list.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")


def count_tokens(text):
    return len(enc.encode(text))


original_prompt = (
    "You are a very helpful and friendly assistant. Please carefully and thoroughly "
    "review the following piece of customer feedback that has been provided below, "
    "and then please provide a clear and concise summary of the main points that the "
    "customer is making. It is very important that the summary is short and clear. "
    "Make sure the summary is short."
)
compressed_prompt = "Summarize the main points of this customer feedback in two short sentences."

before = count_tokens(original_prompt)
after = count_tokens(compressed_prompt)
print(f"Original: {before} tokens")
print(f"Compressed: {after} tokens")
print(f"Saved per request: {before - after} tokens ({(1 - after / before) * 100:.0f}%)")

requests_per_day = 200_000
price_per_million_input = 0.25
daily_saving = (before - after) * requests_per_day / 1_000_000 * price_per_million_input
print(f"At {requests_per_day:,} requests a day and ${price_per_million_input} per million input tokens: ${daily_saving:.2f} saved per day")
```

Output:

```text
Original: 64 tokens
Compressed: 15 tokens
Saved per request: 49 tokens (77%)
At 200,000 requests a day and $0.25 per million input tokens: $2.45 saved per day
```

Notice the saving here is only a few dollars a day. Compressing short instructions matters only at very high volume. The same method applied to long examples or retrieved context saves far more.

### 7.2 Code explanation

- tiktoken.get_encoding loads the o200k_base tokenizer used by recent OpenAI models. Other providers use their own tokenizers so counts differ a little between models.
- count_tokens returns the real number of tokens instead of a rough guess of four characters per token.
- The script prints both counts and the saving per request and then converts that saving into money for a given daily volume.

### 7.3 Best coding practices

- Always test that compressed prompts maintain the same task performance before deploying them.
- Use the tokenizer or token counting endpoint of the provider you actually call for accurate measurements.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken for counting OpenAI tokens. Anthropic and Google expose token counting endpoints in their SDKs.
- Prompt evaluation tools from Module 5 for confirming compressed prompts keep the same performance.

### 8.2 Frameworks

LLMLingua and LLMLingua-2 from Microsoft Research are open source tools for automatic prompt compression. They are most useful for long retrieved context rather than short instructions.

### 8.3 Tools

Prompt playgrounds let you directly compare original and compressed prompts against the same test examples.

### 8.4 When to use each

Compress any prompt used at meaningful volume. A truly one-off low-volume prompt may not justify the effort of a dedicated compression pass.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Compression directly reduces cost and latency for every future request using the prompt.
- The savings from a well-compressed high-volume prompt compound significantly over time.

### 9.2 Drawbacks

- Over-aggressive compression risks accidentally removing content the model actually needed.
- Compressing a prompt takes real review time and testing effort.

### 9.3 Trade-offs

Prompt compression trades some upfront review and testing effort for meaningful compounding cost and latency savings at scale.

### 9.4 Common mistakes

- Compressing so aggressively that important instructions or context get accidentally removed.
- Not re-testing task performance after compression risking a quiet quality regression.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice periodically reviews high-volume prompts for compression opportunities as part of standard cost management.

### 10.2 Optimization techniques

Compress incrementally and re-test at each step rather than making one large unverified compression pass.

### 10.3 Performance recommendations

Track both token savings and task performance together confirming compression genuinely improves cost without sacrificing quality.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API offers a count tokens method so teams can measure a prompt's size before sending it. Gemini bills by input and output tokens so a shorter prompt lowers the bill directly.

### 11.2 OpenAI

OpenAI's latency optimization guide lists using fewer input tokens as one of its core principles. It suggests trimming retrieved context and shortening instructions.

### 11.3 Anthropic

Anthropic's API has a token counting endpoint that returns the input token count of a message before you send it. This makes it easy to measure the effect of each compression step.

### 11.4 LangChain

LangChain provides a trim_messages helper that cuts chat history down to a token budget before each model call.

### 11.5 Amazon

Amazon Bedrock prices on demand model calls by input and output tokens. Bedrock Knowledge Bases let you set how many retrieved results go into the prompt which is a simple form of context compression.

### 11.6 Microsoft

Microsoft Research published LLMLingua and LLMLingua-2 as open source prompt compression methods. The LLMLingua paper reported up to 20x compression with little loss of accuracy on its benchmarks.

### 11.7 Production architecture

A typical production architecture periodically audits and compresses its highest-volume prompt templates as part of ongoing cost management.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool comparing an original prompt against a compressed version estimating token savings while confirming task performance is preserved.

### 12.2 Step-by-step implementation

1. Write a padded verbose prompt for a task.
2. Compress it by removing unnecessary words and repetition.
3. Estimate the token savings between the two versions.
4. Test both prompts against the same examples to confirm equal performance.

### 12.3 Production-ready approach

A production-ready approach compresses incrementally re-tests at each step and tracks both token savings and task performance together.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an overly aggressive compression pass accidentally removing an instruction the model actually needed causing a quiet quality regression.

### 13.2 Debugging techniques

When quality drops after compression compare the compressed and original prompts side by side to identify exactly what was removed.

### 13.3 Monitoring

Monitor task performance closely after any compression change confirming the reduction in length did not also reduce quality.

### 13.4 Logging

Log both token count and quality metrics for each prompt version making the trade-off between compression and quality visible over time.

### 13.5 Security

Ensure compression does not accidentally remove safety or constraint instructions since those are just as important to preserve as task instructions.

### 13.6 Cost optimization

Prompt compression is a direct cost optimization because token savings apply to every future request. Spend the effort where the tokens are. That usually means context and examples rather than the instruction wording.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt compression reduces a prompt's length while preserving its task performance.
- It directly reduces cost and latency with savings compounding significantly at scale.
- Compression should always be verified against task performance to avoid a quiet quality regression.

### 14.2 Important points to remember

- Compress incrementally and re-test at each step.
- Never accidentally remove safety or constraint instructions during compression.
- The next lesson covers prompt caching reusing repeated prompt content to save cost.

### 14.3 Quick revision

Prompt compression reduces a prompt's length while preserving its task performance directly cutting cost and latency especially valuable at high request volumes. The next lesson covers prompt caching reusing repeated prompt content to save cost.

