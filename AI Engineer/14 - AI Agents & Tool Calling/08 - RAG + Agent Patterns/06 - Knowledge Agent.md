# Knowledge Agent

*AI Engineer › AI Agents & Tool Calling › RAG + Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/knowledge-agent

The previous lesson covered research agent gathering and synthesizing information toward a broad goal. This lesson closes out the RAG + Agent Patterns module with knowledge agent an agent dedicated to answering reliably and consistently from one maintained bounded knowledge base rather than exploring broadly.

![A question about a maintained bounded knowledge base answered reliably by a knowledge agent from that specific base resulting in a consistent grounded answer scoped to the knowledge base](../images/knowledge-agent/1785918290398-128681887.png)

*This is exactly what a knowledge agent does: answering reliably and consistently from a specific maintained knowledge base.*

---

## 1. Introduction

### 1.1 What is it?

A knowledge agent answers questions from one maintained and bounded knowledge base such as a product's help centre or a company's HR policies. It stays strictly grounded in that content. Every answer cites the article it came from and when the base does not cover a question the agent says so instead of guessing.

### 1.2 Why does it exist?

Knowledge agents exist because some applications need dependable answers from one official source. A bank's assistant must quote the current fee schedule and not something the model remembers from its training data. A wrong but confident answer about a refund rule or a leave policy causes real harm. So the agent's main job is accuracy and honesty about what it does not know rather than breadth.

### 1.3 Why should you learn it?

This builds on the research agent from the previous lesson and on document Q&A and grounding techniques from the Prompting & APIs course. Most RAG systems that companies actually ship are knowledge agents. Support bots and internal policy assistants and documentation helpers all follow this pattern.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A reference librarian who always answers strictly from the library's own catalog rather than guessing or drawing from outside memory provides dependable verifiable answers. A knowledge agent works from its knowledge base the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed a support assistant that reliably matched their official documentation every time without occasionally drawing on outside information. A knowledge agent strictly grounded in their maintained knowledge base solved this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A research agent covered in the previous lesson explores broadly across many sources. A knowledge agent instead stays scoped strictly to one maintained knowledge base prioritizing consistency and reliability over broad exploration.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bounded knowledge base | A specific maintained collection of content the agent is scoped to |
| Grounded answering | Never answering beyond what the knowledge base actually supports |
| Consistency | Giving the same reliable answer to the same question every time |
| Relevance threshold | The minimum retrieval score below which the agent treats the question as not covered |
| Citation | The article id or title shown with an answer so a user can check it |
| Content freshness | How recently each article was updated which decides whether it can still be trusted |
| Answerable check | A step that decides whether the retrieved passages actually contain the answer |

### 3.2 Fundamental principles

The research agent from the previous lesson explores broadly across many sources. A knowledge agent answers from one maintained base. It has two gates. The retrieval gate drops passages below a relevance threshold so weak matches never reach the model. The answer gate asks whether the remaining passages really contain the answer. Only when both pass does the agent answer and it always cites its source. Consistency comes from the same base and the same prompt and caching of answers to frequent questions.

![Research agent covered previously exploring broadly across many sources compared with a knowledge agent answering reliably from one maintained bounded knowledge base](../images/knowledge-agent/1785918292551-738706951.png)

*This comparison shows exactly what makes a knowledge agent different: bounded consistent reliability instead of broad exploration.*

### 3.3 Important components

- A maintained knowledge base kept current and well-organized.
- Accurate retrieval finding the right content within that specific base.
- Grounded answering never going beyond what the knowledge base actually supports.
- A relevance threshold and an answerable check that decide when to decline.
- Citations with article ids and update dates on every answer.
- An update pipeline that re-indexes changed articles so old answers disappear.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Question arrives about the maintained knowledge base.
> - Agent searches only that specific bounded base.
> - Agent grounds its answer strictly in the retrieved content.
> - Consistent reliable answer returned scoped to the knowledge base.

### 4.2 Internal processing

Internally the question is embedded and searched against the knowledge base index (often hybrid search with keywords so exact product names and error codes match). Passages below the threshold are dropped. The model gets only the remaining passages and an instruction to answer from them alone and cite their ids. The code then checks that every cited id was really in the passages. If anything fails the agent sends a polite decline with a way to reach a human.

![Question arriving about the maintained knowledge base agent searching only that specific bounded base agent grounding its answer strictly in the retrieved content consistent reliable answer returned scoped to the knowledge base](../images/knowledge-agent/1785918294327-594613674.png)

*This flow is exactly the practical process behind a knowledge agent answering reliably from a bounded maintained base.*

### 4.3 Data flow

Core knowledge agent responsibilities include accurate retrieval finding the right content in the knowledge base grounded answering never answering beyond what the base supports and consistency giving the same reliable answer to the same question.

![Core knowledge agent responsibilities including accurate retrieval finding the right content in the knowledge base grounded answering never answering beyond what the base supports and consistency giving the same reliable answer to the same question](../images/knowledge-agent/1785918295961-555462440.png)

*Recognizing these responsibilities together is exactly what a developer needs to build a dependable knowledge agent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing consistent reliable answers from a maintained knowledge base has the knowledge agent search only that bounded maintained base. The answer is strictly grounded in retrieved content from that base and the application receives a consistent reliable scoped answer.

![An application needing consistent reliable answers from a maintained knowledge base knowledge agent searching only the bounded maintained base answer strictly grounded in retrieved content from that base application receiving a consistent reliable scoped answer](../images/knowledge-agent/1785918297653-686756221.png)

*This end-to-end view is exactly how a knowledge agent fits into a real application needing consistent reliable answers from a maintained knowledge base.*

### 5.2 Component interaction

- This completes the RAG + Agent Patterns module. The next module covers Reliability Patterns and starts with the validation pattern.
- This builds on the research agent from the previous lesson and on document Q&A from the Prompting & APIs course.
- It also connects to hallucination reduction and grounding techniques from the Prompting & APIs course since grounded answering with a decline path directly reduces that risk.

### 5.3 Scalability considerations

As the knowledge base grows re-index only changed articles instead of rebuilding everything. Store an updated date and an owner for every article. Retire old versions so two conflicting policies are never retrieved together. Cache answers to the most common questions and clear that cache when the source article changes.

### 5.4 Where it fits in production

Production applications use knowledge agents for tasks like official documentation support policy question answering and any scenario needing dependable consistent answers from a specific source.

---

## 6. Examples

### 6.1 Beginner example

The beginner version is an FAQ lookup. It normalises the question and returns the stored answer. If the question is not in the FAQ it says so instead of making something up.

```python
FAQ = {
    "what are your support hours": "Support is available 9 AM to 7 PM IST, Monday to Saturday.",
    "do you offer gst invoices": "Yes. Add your GSTIN in Billing settings before you pay.",
}


def normalise(question):
    return " ".join(question.lower().replace("?", "").split())


def ask(question):
    return FAQ.get(normalise(question), "That is not in our FAQ yet.")


print(ask("What are your support hours?"))
print(ask("Do you offer GST invoices?"))
print(ask("Can I pay in bitcoin?"))
```

Output:

```text
Support is available 9 AM to 7 PM IST, Monday to Saturday.
Yes. Add your GSTIN in Billing settings before you pay.
That is not in our FAQ yet.
```

### 6.2 Intermediate example

The intermediate version lets an LLM write the answer but keeps it on a short leash. The structured output has an answerable flag and the cited passage ids. The code then checks that the model cited at least one passage and only passages it was given. Otherwise it turns the answer into a decline. The code needs an API key so it only defines the function.

```python
from pydantic import BaseModel
from openai import OpenAI

client = OpenAI()

SYSTEM = (
    "You answer only from the numbered knowledge base passages given to you. "
    "If the passages do not contain the answer set answerable to false and leave answer empty. "
    "Cite the ids of every passage you used."
)


class GroundedAnswer(BaseModel):
    answerable: bool
    answer: str
    cited_ids: list[str]


def grounded_answer(question: str, passages: list[dict]) -> GroundedAnswer:
    context = "\n".join(f"[{p['id']}] {p['text']}" for p in passages)
    response = client.responses.parse(
        model="gpt-5-mini",
        input=[
            {"role": "system", "content": SYSTEM},
            {"role": "user", "content": f"Passages:\n{context}\n\nQuestion: {question}"},
        ],
        text_format=GroundedAnswer,
    )
    result = response.output_parsed
    allowed = {p["id"] for p in passages}
    if result.answerable and (not result.cited_ids or not set(result.cited_ids) <= allowed):
        return GroundedAnswer(answerable=False, answer="", cited_ids=[])
    return result
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A software company's support knowledge agent answers every question strictly from its maintained documentation clearly stating when a question falls outside that documentation rather than guessing an answer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete small knowledge agent. Each article has an id and a title and an update date. Retrieval drops stop words and needs at least half of the question's terms to match. Answers carry a citation and anything below the threshold gets a clear decline.

```python
import re
from datetime import date

KB = [
    {"id": "kb-101", "title": "Supported platforms", "updated": date(2026, 9, 1),
     "text": "The desktop app supports Windows 11, macOS 14 or later and Ubuntu 22.04 or later."},
    {"id": "kb-102", "title": "License validity", "updated": date(2026, 4, 15),
     "text": "A license is valid for 12 months from the date of purchase."},
    {"id": "kb-103", "title": "Password reset", "updated": date(2026, 10, 2),
     "text": "To reset a password open Settings then Account then Reset password and follow the email link."},
]
STOPWORDS = {"what", "is", "the", "a", "an", "are", "do", "i", "my", "how", "for", "of", "to", "which", "on", "does", "can", "it"}
DECLINE = "I could not find this in the product knowledge base. Please contact support@example.com."


def terms(text):
    words = re.findall(r"[a-z0-9]+", text.lower())
    return {w.rstrip("s") for w in words if w not in STOPWORDS}


def retrieve(question, min_score=0.5):
    q = terms(question)
    best, best_score = None, 0.0
    for entry in KB:
        overlap = len(q & terms(entry["title"] + " " + entry["text"]))
        score = overlap / len(q) if q else 0.0
        if score > best_score:
            best, best_score = entry, score
    return (best, round(best_score, 2)) if best_score >= min_score else (None, round(best_score, 2))


def answer(question):
    entry, score = retrieve(question)
    if entry is None:
        return f"{DECLINE} (best match score {score})"
    return f"{entry['text']} [source: {entry['id']} {entry['title']}, updated {entry['updated']}]"


for q in ["Which platforms are supported?", "How do I reset my password?", "What is the weather in Pune today?"]:
    print(f"Q: {q}\nA: {answer(q)}\n")
```

Running the file prints:

```text
Q: Which platforms are supported?
A: The desktop app supports Windows 11, macOS 14 or later and Ubuntu 22.04 or later. [source: kb-101 Supported platforms, updated 2026-09-01]

Q: How do I reset my password?
A: To reset a password open Settings then Account then Reset password and follow the email link. [source: kb-103 Password reset, updated 2026-10-02]

Q: What is the weather in Pune today?
A: I could not find this in the product knowledge base. Please contact support@example.com. (best match score 0.0)
```

### 7.2 Code explanation

- terms lowercases the text and drops stop words and a trailing s so platform and platforms match.
- retrieve scores each article by the share of question terms it covers and returns nothing below min_score.
- answer returns the article text with its id and title and update date or a decline that points to a human.
- The weather question shares no terms with the base and gets a clear decline instead of a made up answer.

### 7.3 Best coding practices

- Always clearly decline to answer when nothing relevant is found rather than guessing beyond the knowledge base.
- Keep the maintained knowledge base current since a knowledge agent is only as reliable as the content it draws from.
- Tune the relevance threshold on a labelled set of in scope and out of scope questions instead of guessing a number.
- Show the article id and update date with every answer so users and support staff can verify it.
- Give every decline a next step such as a support email or a ticket link.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Vector databases from the RAG & Vector Search course such as Chroma and Qdrant and pgvector store and search the knowledge base.
- LlamaIndex (introduced in the Prompting & APIs course) has a CitationQueryEngine that answers with numbered citations to source chunks.
- Hybrid search with BM25 (for example the rank-bm25 package) next to embeddings so exact product names and error codes match.

### 8.2 Frameworks

Frameworks such as LangChain and LlamaIndex and Haystack provide loaders and indexing and retrieval for a knowledge agent. Managed options such as the OpenAI file search tool and Amazon Bedrock Knowledge Bases handle chunking and indexing for you.

### 8.3 Tools

Evaluation tools such as Ragas measure faithfulness (is the answer supported by the passages) and answer relevance. Running them on a fixed question set after every content or prompt change catches regressions before users do.

### 8.4 When to use each

Use a knowledge agent for consistent dependable answers from a specific maintained source and a research agent for broader exploratory investigation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A knowledge agent gives consistent dependable answers grounded in a specific maintained source.
- It clearly declines questions outside its scope avoiding confidently wrong guesses.

### 9.2 Drawbacks

- It cannot answer questions genuinely outside its maintained knowledge base.
- An outdated knowledge base directly undermines the reliability a knowledge agent is meant to provide.

### 9.3 Trade-offs

A knowledge agent trades broader flexibility for genuinely consistent dependable well-grounded answers within its defined scope.

### 9.4 Common mistakes

- Letting a knowledge agent guess beyond its knowledge base instead of clearly declining.
- Not keeping the maintained knowledge base current undermining answer reliability over time.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps the knowledge base current clearly declines out-of-scope questions and evaluates answer consistency regularly.

### 10.2 Optimization techniques

Use proper indexing and embeddings for retrieval accuracy following the same principles covered in the Embeddings APIs module.

### 10.3 Performance recommendations

Test a knowledge agent against a range of in-scope and out-of-scope questions confirming it answers reliably and declines appropriately.

---

## 11. Real Company Usage

### 11.1 Intercom

Intercom's Fin AI agent answers customer questions from a company's help centre articles and other content the company adds. When it cannot find an answer it hands the conversation to a human agent.

### 11.2 Zendesk

Zendesk's AI agents answer from a company's help centre content and can hand off to a human when the content does not cover a question.

### 11.3 Klarna

Klarna reported in 2024 that its AI assistant built with OpenAI handled about two thirds of its customer service chats in its first month. Its answers are scoped to Klarna's own policies and the customer's account.

### 11.4 Cloud providers

Amazon Bedrock Knowledge Bases and the OpenAI file search tool are managed services for exactly this pattern. You upload your documents and the service handles chunking and indexing and retrieval and returns citations with the answer.

### 11.5 Production architecture

A typical production setup keeps the knowledge base current through an update pipeline. It retrieves with hybrid search and a relevance threshold. It answers only from the passages with checked citations and declines with a human handoff when nothing relevant is found.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small knowledge agent answering strictly from a sample maintained knowledge base.

### 12.2 Step-by-step implementation

1. Write a function searching a sample knowledge base for relevant entries.
2. Write a function grounding an answer in retrieved content or declining if nothing relevant is found.
3. Test the agent with both an in-scope and an out-of-scope question.
4. Discuss how you would keep the knowledge base current over time.

### 12.3 Production-ready approach

A production-ready approach keeps the knowledge base current retrieves accurately and declines clearly and consistently when a question falls outside its scope.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The agent answers from a weak match because there is no relevance threshold.
- Two versions of the same policy are both indexed so the agent quotes the old one.
- The model cites a passage id it was never given and the code does not check.
- Exact codes such as an error number or plan name are missed because only embedding search is used.

### 13.2 Debugging techniques

When an answer seems ungrounded check whether the retrieved content actually supports it or whether the agent overstepped its knowledge base.

### 13.3 Monitoring

Monitor how often the agent declines questions as out of scope that can reveal gaps worth adding to the knowledge base.

### 13.4 Logging

Log every question the retrieved content and the final answer supporting debugging of ungrounded or incorrect responses.

### 13.5 Security

Ensure the knowledge agent respects the same access controls as the underlying knowledge base content.

### 13.6 Cost optimization

A bounded well-indexed knowledge base keeps retrieval fast and cost-effective compared to an unbounded exploratory search.

---

## 14. Summary

### 14.1 Key takeaways

- A knowledge agent answers reliably and consistently from one maintained bounded knowledge base.
- Grounded answering and clearly declining out-of-scope questions are its core responsibilities.
- Keeping the knowledge base current is essential for continued reliability.

### 14.2 Important points to remember

- Clearly decline questions outside the knowledge base rather than guessing.
- Keep the maintained knowledge base current and well-indexed.
- This completes the RAG + Agent Patterns module. The next module covers Reliability Patterns and starts with the validation pattern.

### 14.3 Quick revision

A knowledge agent answers reliably and consistently from a maintained bounded knowledge base. It grounds every answer with a citation and clearly declines what falls outside its scope. This completes the RAG + Agent Patterns module. The next module covers Reliability Patterns and starts with the validation pattern.

