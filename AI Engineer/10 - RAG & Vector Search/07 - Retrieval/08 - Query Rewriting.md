# Query Rewriting

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/query-rewriting

The previous lesson covered hallucination reduction and showed that many bad answers start with bad retrieval. This lesson covers query rewriting. Before retrieval a language model reformulates the user's message into a clearer standalone search query so the retriever can find the right documents.

![An original unclear query reformulated into a clearer form retrieving better matches](../images/query-rewriting/1785844978465-505187289.png)

*This is exactly what query rewriting does: it reformulates a query to make retrieval more effective.*

---

## 1. Introduction

### 1.1 What is it?

Query rewriting reformulates a user's original query into a clearer more specific or more retrieval-friendly version.

### 1.2 Why does it exist?

Query rewriting exists because real user queries are often vague ambiguous or missing context that a retrieval system needs to find the right results.

### 1.3 Why should you learn it?

Query rewriting is especially important in conversational RAG systems where follow-up questions often depend heavily on earlier context.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Repeating a vague complaint more clearly to a customer service agent explaining exactly what broke and when gets a much better response than the vague version. Query rewriting does this same clarifying work automatically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user asks a vague follow-up question like what about the pricing that only makes sense given the previous conversation. Query rewriting solves this by turning it into a clear standalone query using that conversation context.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A retriever only sees the text it is given. A follow up like what about pricing contains no product name so keyword or vector search has nothing useful to match. Without query rewriting a RAG system would struggle badly with vague or context dependent queries that are normal in real conversations.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query rewriting | Reformulating a query into a clearer or more effective version before retrieval |
| Standalone query | A query that makes complete sense without reading the earlier conversation |
| Conversational rewriting | Rewriting a follow up question into a standalone query using conversation history |
| Coreference | A word such as it or that which points to something mentioned earlier |
| Ambiguity resolution | Clarifying a vague query into something more specific |
| Intent drift | A rewrite that changes what the user actually asked |

### 3.2 Fundamental principles

A vague original query like it broke after update gets rewritten using context into a clear query like the app crashes after the latest software update.

![An original vague query it broke after update being rewritten using context into a clear query the app crashes after the latest software update](../images/query-rewriting/1785791368661-509587869.png)

*This transformation from vague to clear is exactly what makes query rewriting so valuable for real-world retrieval quality.*

### 3.3 Important components

- A language model often a small fast one used to generate the rewritten query.
- Recent conversation history providing the context needed to resolve words like it and that.
- A rewrite prompt with clear rules: resolve references and keep names and numbers and never answer the question.
- The rewritten query that is passed to the retriever while the original message is still shown to the user and used for the final answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the user's original query along with any relevant conversation history.
> - Pass this information to a language model with instructions to produce a clear standalone query.
> - Use the rewritten query for retrieval instead of the original.
> - Continue the conversation using results found through this improved query.

### 4.2 Internal processing

The rewrite is a separate small LLM call. The model reads the last few turns plus the latest message and outputs only a search query. In the example below what about pricing for students becomes something like Pro plan pricing for students. The retriever uses that rewritten query. The final answer prompt still receives the user's original message so the reply sounds natural. Rewriting replaces the query. A related technique called query expansion keeps the query and adds extra terms instead.

![Query improvement approaches including query expansion adding related terms and query rewriting replacing the query](../images/query-rewriting/1785791370290-180526207.png)

*Seeing these two approaches side by side makes clear they solve related but distinct problems in improving retrieval.*

### 4.3 Data flow

A vague query gets rewritten for clarity producing a clear specific query that retrieval can work with much more effectively.

![A vague query being rewritten for clarity producing a clear specific query](../images/query-rewriting/1785791371805-284703123.png)

*This clarity improvement is exactly what makes vague real-world user queries usable for effective retrieval.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Conversation history containing a previous question and an ambiguous follow-up question both feed into a rewriting step producing a clear standalone query.

![Conversation history with a previous question and an ambiguous follow-up question feeding into rewriting using history producing a clear standalone query](../images/query-rewriting/1785791373804-565595384.png)

*This is exactly how conversational RAG systems handle follow-up questions that would otherwise be meaningless on their own.*

### 5.2 Component interaction

- Query rewriting improves the retrieval that the earlier lessons in this module assume works well.
- It relies on conversation history in multi turn RAG systems to resolve ambiguous follow up questions.
- The next lesson covers context compression which shrinks the retrieved text before it reaches the answer prompt.

### 5.3 Scalability considerations

Query rewriting adds a language model call before retrieval. With a small model that is usually a few hundred milliseconds and a few hundred tokens per turn. Skip the call when the message is already standalone and the extra cost only applies to real follow ups.

### 5.4 Where it fits in production

Query rewriting fits essentially into any conversational RAG system where follow-up questions frequently depend on earlier context.

---

## 6. Examples

### 6.1 Beginner example

Not every message needs rewriting. A cheap check can skip the LLM call when there is no history or the message is already specific. The heuristic below looks for follow up openers and pronouns and very short messages.

```python
import re

CONTEXT_WORDS = {"it", "its", "that", "this", "they", "them", "those", "these", "there", "same", "above", "previous"}
FOLLOW_UP_STARTS = ("what about", "how about", "and ", "also ", "same for", "then ")


def needs_rewrite(message, has_history):
    if not has_history:
        return False
    text = message.lower().strip()
    words = set(re.findall(r"[a-z]+", text))
    return text.startswith(FOLLOW_UP_STARTS) or bool(words & CONTEXT_WORDS) or len(words) <= 3


for message in [
    "What is the refund window for the Pro plan?",
    "what about pricing for students",
    "Can I use it on two laptops?",
    "and for teams",
]:
    print(f"{needs_rewrite(message, has_history=True)!s:5} {message}")
```

Output:

```text
False What is the refund window for the Pro plan?
True  what about pricing for students
True  Can I use it on two laptops?
True  and for teams
```

A heuristic like this will make mistakes. Some teams simply rewrite every follow up turn and accept the small cost.

### 6.2 Intermediate example

Use a language model to rewrite a follow up question into a standalone query using conversation history. The complete version is in section 7.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Conversational assistants with search such as Copilot in Bing show the search query they generated from the conversation. A follow up like what about pricing is turned into a clear standalone query that the search system can actually use.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of query rewriting with conversation history using the Responses API from the current OpenAI Python SDK. Without an API key it prints the input that would be sent. With a key it also prints the rewritten query.

```python
import os

from openai import OpenAI

REWRITE_INSTRUCTIONS = """You rewrite the user's latest message into one standalone search query.
Replace pronouns and vague words like it or that or what about with the exact things they refer to.
Keep product names and numbers and dates exactly as written.
Do not answer the question and do not add facts that are not in the conversation.
If the latest message is already standalone return it unchanged.
Return only the query."""


def build_rewrite_input(turns, latest, max_turns=4):
    recent = turns[-max_turns:]
    history = "\n".join(f"{role}: {text}" for role, text in recent)
    return f"<conversation>\n{history}\n</conversation>\n\nLatest message: {latest}"


def rewrite_query(client, turns, latest, model="gpt-4.1-mini"):
    response = client.responses.create(
        model=model,
        instructions=REWRITE_INSTRUCTIONS,
        input=build_rewrite_input(turns, latest),
        temperature=0,
    )
    return response.output_text.strip()


if __name__ == "__main__":
    turns = [
        ("user", "Does the Pro plan include API access?"),
        ("assistant", "Yes. The Pro plan includes API access with 10,000 calls per month."),
        ("user", "Can I use it on two laptops?"),
        ("assistant", "Yes. One Pro licence works on up to three devices."),
    ]
    latest = "what about pricing for students"
    print(build_rewrite_input(turns, latest))
    if os.environ.get("OPENAI_API_KEY"):
        print("\nRewritten:", rewrite_query(OpenAI(), turns, latest))
```

Output without an API key:

```text
<conversation>
user: Does the Pro plan include API access?
assistant: Yes. The Pro plan includes API access with 10,000 calls per month.
user: Can I use it on two laptops?
assistant: Yes. One Pro licence works on up to three devices.
</conversation>

Latest message: what about pricing for students
```

With a key the model returns a query such as Pro plan pricing for students. The exact wording varies by model.

### 7.2 Code explanation

- REWRITE_INSTRUCTIONS tells the model to resolve references and keep names and numbers and never answer the question. That last rule stops the rewriter from leaking a guessed answer into the search.
- build_rewrite_input keeps only the last four turns so old topics do not confuse the rewrite and token cost stays low.
- rewrite_query makes one small call with temperature 0 so the same conversation gives a stable query.
- The if check means the file runs safely without a key. Pass any OpenAI compatible client to rewrite_query in your own app.

### 7.3 Best coding practices

- Include only relevant recent conversation history avoiding overly long context that could confuse the rewriting step.
- Validate rewritten queries occasionally checking they preserve the user's actual intent.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain provides create_history_aware_retriever which rewrites the question with an LLM before retrieval. In LangChain 1.x it lives in the langchain_classic package.
- LlamaIndex offers a condense question chat engine that turns each follow up into a standalone question before querying the index.

### 8.2 Frameworks

Most conversational RAG frameworks include some form of query rewriting as a standard preprocessing step.

### 8.3 Tools

Evaluation tools such as Ragas can score context recall. Compare recall for raw follow up questions and for rewritten ones to prove the rewrite step actually helps.

### 8.4 When to use each

Use query rewriting whenever queries can be vague ambiguous or dependent on earlier conversation context.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns vague or context-dependent queries into clear standalone ones.
- Significantly improves retrieval quality in conversational RAG systems.

### 9.2 Drawbacks

- Adds latency and cost from an extra language model call before retrieval.
- A poor rewrite can sometimes distort the user's actual intent.

### 9.3 Trade-offs

Query rewriting trades some added latency and cost for significantly better retrieval accuracy on vague or context-dependent queries.

### 9.4 Common mistakes

- Including too much irrelevant conversation history confusing the rewriting step.
- Never validating that rewritten queries preserve the original user intent.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice applies query rewriting selectively mainly for follow-up questions that would otherwise be ambiguous on their own.

### 10.2 Optimization techniques

Use a smaller faster language model for query rewriting since the task itself does not usually require the largest available model.

### 10.3 Performance recommendations

Cache rewritten queries within a conversation session where possible avoiding redundant rewriting for repeated context.

---

## 11. Real Company Usage

### 11.1 Google

Google Search shows Showing results for when it corrects a misspelled query. That is a simple and very visible form of query rewriting.

### 11.2 OpenAI

ChatGPT search turns a conversational message into one or more web search queries before fetching results.

### 11.3 LangChain

LangChain's conversational RAG tutorials use a contextualise question prompt that rewrites follow ups into standalone questions before retrieval.

### 11.4 LlamaIndex

LlamaIndex ships a CondenseQuestionChatEngine and a CondensePlusContextChatEngine that both condense the conversation and latest message into one standalone question.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases offers a query decomposition option that breaks a complex question into smaller queries before retrieval.

### 11.6 Microsoft

Copilot in Bing shows the search queries it generates from your chat message so you can see the rewrite step.

### 11.7 Production architecture

A typical conversational RAG system applies query rewriting as a standard preprocessing step before every retrieval call.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple conversational query rewriting tool and test it on a series of follow-up questions.

### 12.2 Step-by-step implementation

1. Create a short simulated conversation with an initial question and a few follow-ups.
2. Implement a query rewriting function using a language model and the conversation history.
3. Rewrite each follow-up question into a standalone version.
4. Confirm the rewritten queries make sense without needing the earlier conversation context.

### 12.3 Production-ready approach

A production ready approach rewrites every follow up turn (or uses a cheap check to skip standalone messages) with a small model. It logs the original and rewritten query and measures retrieval quality with and without the rewrite.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a rewrite that loses or distorts the user's intent. Another is a rewriter that answers the question instead of rewriting it. The search then runs on a guessed answer. Strict instructions and a length limit on the output prevent most of these.

### 13.2 Debugging techniques

If retrieval quality drops for follow-up questions inspect the rewritten queries to check they accurately preserve user intent.

### 13.3 Monitoring

Monitor rewriting quality over time especially as conversation patterns or user behavior shift.

### 13.4 Logging

Log both the original and rewritten query for each conversational turn making debugging much easier.

### 13.5 Security

Ensure rewritten queries do not inadvertently leak sensitive information from earlier conversation context.

### 13.6 Cost optimization

Use a smaller cheaper language model for rewriting reserving larger models for the final response generation step.

---

## 14. Summary

### 14.1 Key takeaways

- Query rewriting reformulates a query into a clearer more retrieval-friendly version.
- It is especially valuable for handling ambiguous follow-up questions in conversational systems.
- It uses a language model along with conversation history to produce the rewritten query.

### 14.2 Important points to remember

- Include only relevant recent conversation history to avoid confusing the rewriting step.
- Validate that rewritten queries preserve the user's actual intent.
- The next lesson covers context compression shrinking retrieved text before it reaches the answer prompt.

### 14.3 Quick revision

Query rewriting reformulates a vague or context dependent query into a clear standalone version before retrieval. It is especially valuable for follow up questions in conversational RAG systems. The next lesson covers context compression which shrinks the retrieved text so only the useful parts reach the model.

