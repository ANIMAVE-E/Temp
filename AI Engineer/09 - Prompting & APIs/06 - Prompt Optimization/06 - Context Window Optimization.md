# Context Window Optimization

*AI Engineer › Prompting & APIs › Prompt Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/context-window-optimization

The previous lesson covered token optimization broadly. This lesson focuses specifically on context window optimization: deliberately managing what content fits within a model's limited context window so the most important information is always what actually gets used.

![A context window filled carelessly compared with one deliberately prioritized and managed resulting in the most important content always fitting and getting used](../images/context-window-optimization/1785883118299-24577201.png)

*This is exactly what context window optimization achieves: deliberately prioritizing content so the most important information always fits and gets used.*

---

## 1. Introduction

### 1.1 What is it?

Context window optimization means deliberately managing what content like conversation history or retrieved documents fits within a model's limited context window budget.

### 1.2 Why does it exist?

Context window optimization exists because context windows from Module 1 are limited. Careless filling can push out important content in favor of less relevant material. Even when everything fits a very full window costs more and can make answers worse.

### 1.3 Why should you learn it?

For any application handling long conversations or large amounts of retrieved content deliberately managing the context window is essential for consistently good results.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Packing a small suitcase for a trip means deliberately choosing the most important items first rather than grabbing whatever is closest until the bag is full. Context window optimization applies that same deliberate prioritization to a model's limited context space.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's long-running chatbot conversations eventually pushed important early context out of the window entirely since older messages were simply included until the limit was hit. Deliberately summarizing older history instead kept the most relevant details available much longer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Context windows in Module 1 established the basic limit. This lesson covers the practical discipline of managing that limit well rather than letting it fill up carelessly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context window optimization | Deliberately managing what content fits within a limited context budget |
| Context budget | The tokens you allow for each part such as system prompt, history, documents and output |
| Output reservation | Tokens kept free for the answer because input and output share the same window |
| Truncation | Cutting off content that no longer fits within the context window |
| Sliding window | Keeping only the most recent messages in full |
| Context prioritization | Deciding which content matters most when not everything can fit |

### 3.2 Fundamental principles

Careless filling lets the context window fill up with whatever comes first. Deliberate management instead prioritizes the most relevant content to fit.

![Careless filling letting the context window fill up with whatever comes first compared with deliberate management prioritizing the most relevant content to fit](../images/context-window-optimization/1785883120455-209018311.png)

*This comparison shows exactly why deliberate context window management produces more reliable results than simply letting content accumulate until the limit is hit.*

Three facts shape every decision here. First the window holds input and output together. If the input uses almost all of it the answer gets cut short so always reserve room for output. Second a bigger window is not free. Every extra token adds cost and latency. Several studies have also found that answer quality can drop as the input grows very long even when it fits. Third position matters. The 2023 paper Lost in the Middle found that models used information at the start and end of a long context better than information buried in the middle.

So a good context has a clear order. The system prompt is pinned at the top and never trimmed. Then comes a short summary of older history. Then the most relevant documents with the best ones at the edges. The latest messages and the question come last.

### 3.3 Important components

- A clear sense of what content genuinely matters most for the current task.
- A prioritization strategy deciding what stays and what gets trimmed or summarized.
- A trimming or summarization mechanism applied to less critical content.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify what content genuinely matters most.
> - Prioritize that content within the context budget.
> - Trim or summarize less critical content.
> - The context window is used efficiently for maximum task quality.

### 4.2 Internal processing

Before each model call your code builds the context from parts. It counts tokens for each part with a tokenizer and not by message count because one pasted document can be longer than fifty short messages. It subtracts the system prompt and the output reservation from the window. It then fills the remaining budget in priority order. When history no longer fits the oldest turns are replaced by a summary made by a cheaper model call. The summary is updated every few turns rather than on every request.

![Identifying what content matters most prioritizing it within the context budget trimming or summarizing less critical content context window used efficiently for maximum task quality](../images/context-window-optimization/1785883122844-921481352.png)

*This flow is exactly the deliberate process behind making the most of a limited fixed context window.*

### 4.3 Data flow

Techniques for managing a context window include summarizing older conversation history retrieving only the most relevant documents and prioritizing recent or critical content first.

![Techniques for managing a context window including summarizing older conversation history retrieving only the most relevant documents and prioritizing recent or critical content first](../images/context-window-optimization/1785883124885-151929852.png)

*Applying these techniques together is exactly what keeps a context window genuinely useful even as content grows over time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application handling long conversations or large documents allocates its context window budget deliberately. The most relevant content gets retained while less relevant content gets trimmed so the model consistently has what it actually needs.

![An application handling long conversations or large documents context window budget allocated deliberately most relevant content retained and less relevant trimmed model consistently having what it needs](../images/context-window-optimization/1785883126898-419467646.png)

*This end-to-end view is exactly how deliberate context window management keeps a system reliable even as conversations or documents grow large.*

### 5.2 Component interaction

- The next lesson covers cost optimization the broader business view of managing AI spend.
- This builds on context windows in Module 1 and token optimization in the previous lesson.
- It also connects to context compression in the RAG Prompting module which shrinks retrieved content so it fits.

### 5.3 Scalability considerations

Good context window management scales well to genuinely long-running conversations or large document sets avoiding the quality drop that comes from naive truncation.

### 5.4 Where it fits in production

Production chat applications and RAG systems both depend heavily on deliberate context window management to stay reliable over time.

---

## 6. Examples

### 6.1 Beginner example

A long chat is shortened by summarizing its first half into a brief recap. The quality of that recap depends on the summarization prompt. A good one says exactly what must survive.

```text
Summarize the conversation below for the assistant that will continue it.
Keep: the customer's name, order ids, amounts, dates, promises already made
and any open question. Drop greetings and small talk.
Write at most 120 words as short bullet points.

Conversation:
{older_messages}
```

Without the keep list a summary may drop an order id or a promise the assistant already made. That is the kind of detail users notice at once.

### 6.2 Intermediate example

A RAG system retrieves six chunks but has room for only 800 tokens of documents. The code picks chunks by relevance score within the budget and skips weak matches. It then places the best chunks at the start and end of the list and weaker ones in the middle.

```python
chunks = [
    ("Refund policy for damaged items", 0.91, 300),
    ("Refund timelines by payment method", 0.84, 250),
    ("How to raise a pickup request", 0.77, 200),
    ("Exchange policy for wrong size", 0.62, 280),
    ("Company history and founders", 0.31, 400),
    ("Careers page and open roles", 0.18, 350),
]


def select_chunks(chunks, budget, min_score=0.5):
    picked, used = [], 0
    for title, score, tokens in sorted(chunks, key=lambda c: c[1], reverse=True):
        if score < min_score or used + tokens > budget:
            continue
        picked.append((title, score))
        used += tokens
    return picked, used


def best_at_edges(picked):
    front, back = [], []
    for i, chunk in enumerate(picked):
        (front if i % 2 == 0 else back).append(chunk)
    return front + back[::-1]


picked, used = select_chunks(chunks, budget=800)
print(f"Picked {len(picked)} chunks using {used} of 800 tokens")
for title, score in best_at_edges(picked):
    print(f"  {score:.2f} {title}")
```

Output:

```text
Picked 3 chunks using 750 of 800 tokens
  0.91 Refund policy for damaged items
  0.77 How to raise a pickup request
  0.84 Refund timelines by payment method
```

The exchange policy chunk is skipped because it would go over budget. The company history and careers chunks are skipped because their scores are below 0.5. The two best chunks sit at the two edges where the model is least likely to miss them.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A long running customer support chatbot keeps the last ten exchanges in full. Anything older is folded into a short recap that lists order ids and promises. The system prompt is pinned at the top. Response quality stays steady even in hour long support sessions.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a context builder that works in tokens. It pins the system prompt and reserves room for the answer. Then it adds the newest messages until the budget runs out and puts a summary in place of everything older. The window is set to only 1,000 tokens so the trimming is easy to see. Real windows are far larger but the logic is the same.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")


def count(message):
    return len(enc.encode(message["content"])) + 4


def build_context(system, history, summary, window, reserve_for_output):
    budget = window - reserve_for_output - count(system)
    summary_msg = {"role": "system", "content": f"Summary of earlier conversation: {summary}"}
    budget -= count(summary_msg)
    kept = []
    for message in reversed(history):
        if count(message) > budget:
            break
        kept.insert(0, message)
        budget -= count(message)
    dropped = len(history) - len(kept)
    context = [system] + ([summary_msg] if dropped else []) + kept
    return context, dropped


if __name__ == "__main__":
    system = {"role": "system", "content": "You are a support assistant for an online store. Never share card numbers."}
    history = []
    for n in range(1, 31):
        history.append({"role": "user", "content": f"Turn {n}: I still have a question about order 5541 and its delivery date."})
        history.append({"role": "assistant", "content": f"Turn {n}: Order 5541 ships from Pune and should arrive in three days."})
    summary = "Customer Ravi asked about order 5541. It ships from Pune. We promised an update by Friday."

    context, dropped = build_context(system, history, summary, window=1000, reserve_for_output=300)
    used = sum(count(m) for m in context)
    print(f"History messages: {len(history)}, kept: {len(context) - 2}, dropped: {dropped}")
    print(f"Tokens in context: {used}, left for output: {1000 - used}")
    print("First message:", context[0]["content"][:40])
    print("Oldest kept:", context[2]["content"][:30])
```

Output:

```text
History messages: 60, kept: 28, dropped: 32
Tokens in context: 679, left for output: 321
First message: You are a support assistant for an onlin
Oldest kept: Turn 17: I still have a questi
```

### 7.2 Code explanation

- count measures each message with a real tokenizer and adds 4 tokens as a rough allowance for the role and formatting that chat APIs add per message.
- build_context subtracts the output reservation and the system prompt and the summary from the window first. Only what is left is used for history.
- The loop walks history from newest to oldest and stops when the next message does not fit. The summary is added only if something was dropped.
- The output shows 32 old messages replaced by the summary. The system prompt is still the first message and over 300 tokens remain for the answer.

### 7.3 Best coding practices

- Budget in tokens and not in message counts.
- Pin the system prompt and safety rules so trimming can never remove them.
- Test that summarized older context still preserves what the model needs to remember.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain's trim_messages helper cuts a message list to a token budget. LangChain 1.x also has a SummarizationMiddleware for agents that summarizes old messages automatically. The older memory classes now live in langchain_classic.
- Vector stores such as FAISS and Chroma for retrieving only the most relevant chunks rather than everything available.

### 8.2 Frameworks

RAG frameworks such as LlamaIndex and LangChain covered in the Frameworks and Tools module let you set top k and chunk size and add rerankers so only the best chunks use the budget.

### 8.3 Tools

Tokenizer libraries such as tiktoken and the token counting endpoints of Anthropic and Gemini help measure exactly how much context budget remains.

### 8.4 When to use each

Apply context window optimization for any application handling long conversations or large amounts of potentially relevant content.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Deliberate management keeps the most important content available even as conversations or documents grow large.
- It avoids the quality drop that comes from naive truncation cutting off genuinely important early content.

### 9.2 Drawbacks

- Summarization inevitably loses some detail compared to the full original content.
- Building good prioritization logic takes real upfront design effort.

### 9.3 Trade-offs

Context window optimization trades some detail loss from summarization for meaningfully more reliable consistent task quality as content grows.

### 9.4 Common mistakes

- Letting content accumulate until it simply gets cut off at the limit without any deliberate prioritization.
- Summarizing too aggressively losing details the model genuinely still needed.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice deliberately manages context for any application handling genuinely long conversations or large document sets.

### 10.2 Optimization techniques

Prioritize recent and explicitly flagged critical content summarizing or trimming everything else as needed to fit the budget.

### 10.3 Performance recommendations

Test summarization quality specifically confirming it preserves what the model actually needs before relying on it in production.

---

## 11. Real Company Usage

### 11.1 Google

Gemini models offer very long context windows. Google's long context documentation still recommends putting the question at the end of the prompt after long documents and using context caching when the same long content is reused.

### 11.2 OpenAI

OpenAI's Responses API can carry conversation state across turns and offers a truncation setting that drops older items when the input would exceed the context window. Its docs also suggest summarizing or trimming long conversations.

### 11.3 Anthropic

Anthropic's long context tips recommend putting long documents at the top of the prompt and the question at the end. Anthropic also published guidance on context engineering for agents that covers compaction which means summarizing a long history and starting fresh with the summary.

### 11.4 Research

The paper Lost in the Middle by researchers from Stanford and partners showed that models often miss facts placed in the middle of long contexts. This is why ordering matters even with large windows.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases let you choose how many retrieved results go into the prompt and add a reranking step. Both settings control how much of the window retrieval uses.

### 11.6 Microsoft

Microsoft's Semantic Kernel includes chat history reducers that keep a set number of recent messages or summarize older ones before each call.

### 11.7 Production architecture

A typical production architecture implements deliberate context prioritization and summarization logic for any long-running conversational or document-heavy feature.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small context manager that keeps recent conversation messages while summarizing older ones to stay within a defined budget.

### 12.2 Step-by-step implementation

1. Simulate a long conversation history.
2. Define a budget for how many recent messages to keep in full.
3. Summarize older messages into a brief recap.
4. Combine the summary and recent messages into a managed context.

### 12.3 Production-ready approach

A production-ready approach prioritizes recent and critical content tests summarization quality and monitors whether important information is being lost.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a naive truncation cutting off genuinely important early context like a critical instruction in favor of less relevant recent content.

### 13.2 Debugging techniques

When responses seem to miss important earlier context check whether it was accidentally trimmed by naive truncation rather than deliberate summarization.

### 13.3 Monitoring

Monitor how often content actually gets trimmed or summarized since a rising rate can signal growing conversation length or document size needing attention.

### 13.4 Logging

Log what content was trimmed or summarized at each step making it easy to review whether important information was lost.

### 13.5 Security

Ensure summarization or trimming does not accidentally drop safety-relevant context like earlier flagged concerns in a conversation.

### 13.6 Cost optimization

Good context management directly reduces token usage since summarized older content uses far fewer tokens than the full original history.

---

## 14. Summary

### 14.1 Key takeaways

- Context window optimization deliberately manages what content fits within a limited context budget.
- Summarization retrieval limiting and prioritization together keep the most important content available.
- It prevents naive truncation from cutting off genuinely important content.

### 14.2 Important points to remember

- Prioritize recent and explicitly critical content deliberately.
- Test summarization quality to confirm important details are preserved.
- The next lesson covers cost optimization the broader business view of managing AI spend.

### 14.3 Quick revision

Context window optimization deliberately manages what content fits within a limited budget using summarization and prioritization to keep the most important content available. The next lesson covers cost optimization the broader business view of managing AI spend.

