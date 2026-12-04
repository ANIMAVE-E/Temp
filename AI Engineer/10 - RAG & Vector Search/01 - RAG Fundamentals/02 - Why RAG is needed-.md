# Why RAG is needed?

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/why-rag-is-needed

The previous lesson covered what RAG is. This lesson covers why RAG is needed digging into the specific problems that make retrieval such a valuable addition to a language model.

![An LLM alone with fixed dated knowledge compared with an LLM using RAG for fresh external knowledge](../images/why-rag-is-needed/1785844552894-601684117.png)

*This comparison is exactly why RAG is needed: it gives a model access to fresh external knowledge beyond its fixed training data.*

---

## 1. Introduction

### 1.1 What is it?

A language model on its own has three gaps. Its knowledge stops at a training cutoff date. It never saw your private data such as internal policies or customer records. And it cannot show where an answer came from. RAG is needed because it fills all three gaps at answer time by giving the model the right text to read.

### 1.2 Why does it exist?

Training or fine tuning a model is expensive and slow while real data changes every day. A price list changes weekly. A leave policy changes once a year. A customer's order changes every minute. Organisations also hold data that must never go into a public model. Retrieval lets the same model use current and private data without retraining.

### 1.3 Why should you learn it?

Knowing exactly why RAG is needed helps you choose between RAG fine tuning and simply putting text in a long prompt. This choice comes up in almost every AI project and in system design interviews.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone who graduated years ago and never kept studying will not know about recent discoveries in their field no matter how excellent their original education was. A language model faces this same problem frozen in time at the point its training ended.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's language model confidently answers questions about their product with outdated or completely wrong details since it was never trained on their actual documentation. This is exactly the gap RAG is built to close.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding these underlying problems it is easy to either overuse RAG where it is not needed or skip it in situations where it would clearly help.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Knowledge cutoff | The date after which a model has no training data |
| Private data | Information specific to an organisation or user that a general model was never trained on |
| Static knowledge | A model's knowledge fixed in its weights at the end of training |
| Fine tuning | Further training a model on your own examples. Good for style and format but slow to update with facts |
| Long context | Putting a large amount of text directly in the prompt. Simple but costly and slow when repeated for every question |
| Citation | A link from an answer back to the source text that supports it |

### 3.2 Fundamental principles

A model trained on old data faces a question about a recent event. Without retrieval the model guesses or refuses. With RAG it retrieves current information first producing an accurate up-to-date answer instead.

![A model trained on old data facing a question about a recent event guessing or refusing without retrieval but retrieving current information and answering accurately with RAG](../images/why-rag-is-needed/1785784488694-545563619.png)

*This exact gap a fixed knowledge cutoff meeting a question about something newer is one of the clearest reasons RAG exists.*

### 3.3 Important components

- A model's knowledge cutoff the boundary past which it has no built in information.
- Private or internal data never included in any general model's training set.
- The need to verify answers with sources.
- The retrieval step that bridges these gaps at answer time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a question the model cannot reliably answer from its own training knowledge.
> - Recognize this gap as either a knowledge cutoff issue or a private data issue.
> - Retrieve the missing information from a suitable source instead of relying on the model alone.
> - Provide this retrieved information to the model so it can answer correctly.

### 4.2 Internal processing

A language model predicts the next token from patterns it learned. It has no built in check that a fact is current or true. A confident correct answer and a confident wrong answer come from the same process which you met in the Large Language Models module of Deep Learning Fundamentals. Giving the model the relevant text in the prompt changes what it predicts from because the answer is now right there to copy and summarise.

### 4.3 Data flow

Without RAG a question flows straight into the model and the answer depends only on training data. With RAG the question first goes to a search over your documents and the matching text flows into the prompt along with the question. The answer can then carry a citation to that text.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Company internal documents flow into a RAG retrieval layer that lets the model answer using this private data it was never trained on.

![Company internal documents flowing into a RAG retrieval layer letting the model answer using this private data](../images/why-rag-is-needed/1785784490389-282956541.png)

*This is exactly how RAG solves the private data problem without ever needing to retrain the model on sensitive internal information.*

### 5.2 Component interaction

- RAG from the previous lesson is the direct solution to the problems described here.
- Limitations of LLMs in the next lesson examines these problems in more depth.
- Hallucinations in the lesson after that covers the most damaging symptom of these gaps.

### 5.3 Scalability considerations

Putting a whole manual in every prompt does not scale. A 2000 page manual at about 500 tokens per page is about 1000000 tokens per question. Retrieving five chunks of about 300 tokens each sends about 1500 tokens. The code below works out this difference.

### 5.4 Where it fits in production

Nearly every production language model application dealing with private or frequently changing data relies on RAG to bridge this exact gap.

---

## 6. Examples

### 6.1 Beginner example

Asking a model about a company it has never heard of and watching it either admit uncertainty or make something up.

### 6.2 Intermediate example

Ask a model about a policy that changed after its cutoff date with and without the new policy text in the prompt. Compare the two answers and check which one you could cite.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A travel booking app answers questions about cancellation rules that change with each airline and season. Fine tuning would be out of date within weeks. The app retrieves the current rule text for the airline and fare type and the answer shows a link to that rule.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. A fake closed book model knows only its old training data. The same model with retrieved company text gives the current answer. The last part works out the token cost of putting a whole manual in the prompt versus retrieving a few chunks.

```python
TRAINING_DATA = {
    "capital of india": "New Delhi",
    "refund policy": "Refunds take 10 business days",
}

COMPANY_DOCS = {
    "refund policy": "Since 1 October 2026 refunds are processed within 5 business days of a written request.",
    "support hours": "Support is open 9 AM to 6 PM IST Monday to Saturday.",
}


class ClosedBookModel:
    def generate(self, question, context=None):
        key = next((k for k in COMPANY_DOCS | TRAINING_DATA if k in question.lower()), None)
        if context:
            return f"According to our documents: {context}"
        if key in TRAINING_DATA:
            return f"{TRAINING_DATA[key]} (from training data that may be outdated)"
        return "I am not sure. (or worse a confident made up answer)"


def retrieve(question):
    return next((text for key, text in COMPANY_DOCS.items() if key in question.lower()), None)


model = ClosedBookModel()
for question in ["What is the refund policy?", "What are the support hours?"]:
    print("Q:", question)
    print("  Without RAG:", model.generate(question))
    print("  With RAG:   ", model.generate(question, context=retrieve(question)))

pages, tokens_per_page = 2000, 500
chunks, tokens_per_chunk = 5, 300
full = pages * tokens_per_page
rag = chunks * tokens_per_chunk
print(f"Whole manual in the prompt: {full:,} tokens per question")
print(f"RAG with {chunks} chunks: {rag:,} tokens per question")
print(f"RAG sends about {full // rag}x fewer tokens")
```

Output:

```text
Q: What is the refund policy?
  Without RAG: Refunds take 10 business days (from training data that may be outdated)
  With RAG:    According to our documents: Since 1 October 2026 refunds are processed within 5 business days of a written request.
Q: What are the support hours?
  Without RAG: I am not sure. (or worse a confident made up answer)
  With RAG:    According to our documents: Support is open 9 AM to 6 PM IST Monday to Saturday.
Whole manual in the prompt: 1,000,000 tokens per question
RAG with 5 chunks: 1,500 tokens per question
RAG sends about 666x fewer tokens
```

### 7.2 Code explanation

- ClosedBookModel only knows TRAINING_DATA. For the refund question it gives the old 10 day answer which is now wrong.
- For support hours it has no data at all. A real model might say it is unsure or might invent hours.
- retrieve() finds the matching company document and the model answers from it. The answer is current and can be traced to the source.
- The last lines show why you retrieve a few chunks instead of sending everything: about 666 times fewer tokens per question in this example.

### 7.3 Best coding practices

- Always test how a model behaves on questions it clearly should not know the answer to exposing real gaps.
- Treat any confident-sounding but ungrounded answer as a signal that retrieval is needed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex for building retrieval pipelines.
- Web search APIs as a retrieval source for very recent information.
- Vector databases for searching large private document sets covered later in this sub course.

### 8.2 Frameworks

RAG frameworks exist because the same steps repeat in every project: load documents split them search them and build a prompt. You will build each step by hand in this sub course before using frameworks.

### 8.3 Tools

Evaluation tools that test a model on questions outside its training data help quantify exactly how large its knowledge gaps are.

### 8.4 When to use each

| Need | Best fit | Why |
|---|---|---|
| Current or frequently changing facts | RAG | Update the documents and answers change the same day |
| Private data with access rules | RAG | Retrieve only what this user may see |
| Answers with sources | RAG | Each answer can cite the retrieved text |
| A fixed style tone or output format | Fine tuning or prompting | Behaviour not facts is what changes |
| A short document asked about once | Long context | Paste it in the prompt. No index needed |
| General knowledge the model already has | Plain prompting | No retrieval needed |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly closes the knowledge cutoff and private data gaps that a plain language model cannot solve on its own.
- Avoids the significant cost and delay of retraining a model every time information changes.

### 9.2 Drawbacks

- Does not help if the retrieval source itself is missing the needed information.
- Adds a dependency on a working up-to-date knowledge source.

### 9.3 Trade-offs

Retrieval solves the knowledge gap far more cheaply than retraining but it shifts the work to keeping a good current knowledge source and a good search. Long context is simpler for small documents but cost and latency grow with every question.

### 9.4 Common mistakes

- Assuming a model already knows about very recent events or internal company details without checking.
- Not recognizing when an application actually needs RAG versus when the model's existing knowledge is sufficient.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice identifies knowledge gaps early in a project deciding upfront whether RAG is needed based on how current or private the required information is.

### 10.2 Optimization techniques

Test a model directly on domain-specific or recent questions before deciding whether retrieval is truly necessary.

### 10.3 Performance recommendations

Keep the retrieval source itself current since RAG only helps as much as the freshness and accuracy of what it retrieves.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API offers Grounding with Google Search so answers about recent events can use live search results with source links.

### 11.2 OpenAI

ChatGPT search and the web search and file search tools in the OpenAI API exist because a trained model's knowledge stops at its cutoff.

### 11.3 Meta

Meta AI researchers introduced the RAG approach in 2020 to let a model use an updatable document index instead of storing every fact in its weights.

### 11.4 Perplexity

Perplexity searches the web for every question and answers with citations which addresses both freshness and verifiability.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases lets companies connect their own documents to a model so answers use private data without fine tuning.

### 11.6 Microsoft

Microsoft 365 Copilot retrieves a user's own files and emails through Microsoft Graph and only shows data that user already has permission to see.

### 11.7 Production architecture

A typical production system checks whether a question depends on current or private information routing it through retrieval whenever that is the case.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Test a language model on a set of questions specifically designed to expose knowledge gaps then fix them with retrieval.

### 12.2 Step-by-step implementation

1. Write five questions about events after a model's cutoff and five about a made up company.
2. Ask a model these questions directly and record which answers are wrong or invented.
3. Write the correct facts as short documents and add the matching one to each prompt.
4. Compare the answers and count how many are now correct and citable.

### 12.3 Production-ready approach

A production-ready approach explicitly documents which parts of an application depend on current or private information ensuring those paths always go through retrieval.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming a model's answer is correct just because it sounds confident without checking if the topic falls within a known knowledge gap.

### 13.2 Debugging techniques

If an answer seems suspicious check whether the question depends on information the model could plausibly never have seen.

### 13.3 Monitoring

Monitor for user complaints about outdated or incorrect answers that often signal an unaddressed knowledge gap.

### 13.4 Logging

Log whether a given request was routed through retrieval helping trace back issues to a missing or skipped retrieval step.

### 13.5 Security

Never rely on a general model to know sensitive internal information since it genuinely was never trained on it.

### 13.6 Cost optimization

Retrieval is far cheaper than retraining whenever facts change and far cheaper than sending whole documents with every question. Send only the few chunks the question needs.

---

## 14. Summary

### 14.1 Key takeaways

- A model has a fixed knowledge cutoff no access to private data and no built in citations.
- RAG fills these gaps by retrieving relevant text at answer time.
- Fine tuning is better for style and format. RAG is better for changing facts and private data.
- Retrieving a few chunks is much cheaper than sending whole documents every time.

### 14.2 Important points to remember

- A confident-sounding answer is not the same as a correct one.
- RAG only helps as much as the freshness and quality of what it retrieves.
- The next lesson covers limitations of LLMs a closer look at these problems.

### 14.3 Quick revision

RAG is needed because a language model has a fixed knowledge cutoff and no access to private data and retrieval closes both of these gaps at answer time. The next lesson covers limitations of LLMs taking a closer more detailed look at these underlying problems.

