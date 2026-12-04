# Grounded Generation

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/grounded-generation

Reliability covered in the previous lesson was the overall goal of a system users can depend on. This lesson covers Grounded Generation. It is the main technique for reaching that goal on factual tasks: give the model the right source material while it writes and instruct it to answer only from that material.

![A model generating its response tightly anchored to verified source material grounded generation building that anchoring in at the generation source itself far fewer hallucinations caught at the root instead of after the fact](../images/grounded-generation/1785972760786-548319553.png)

*This is exactly what grounded generation provides: anchoring a response to verified source material at the generation source preventing hallucinations at the root.*

---

## 1. Introduction

### 1.1 What is it?

Grounded Generation means the model writes its answer from evidence placed in its context such as retrieved documents or database rows or search results or tool outputs. The prompt tells it to use only that evidence and to cite it and to say so when the evidence does not answer the question.

Retrieval-augmented generation or RAG is the most common way to ground. Grounding is broader though. Passing the user's order record from a database into the prompt is grounding too and so is Google Search grounding in Gemini.

### 1.2 Why does it exist?

A model's own knowledge is frozen at its training cutoff. It also has no knowledge of your private documents and is fuzzy on rare facts. Asked anyway it produces fluent guesses. Grounding swaps memory for evidence so the answer can be current and private and checkable.

Grounding prevents many errors but does not guarantee faithfulness. Models can still misread or ignore the context. That is why the checks from the previous lessons still run afterwards.

### 1.3 Why should you learn it?

Almost every enterprise AI feature such as HR bots and support assistants and document question answering is grounded generation. Doing it well decides whether answers are trusted. Doing it badly gives confident wrong answers that look sourced.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A journalist writing with the source documents open right in front of them is far less likely to make something up than one writing purely from memory. Grounded generation gives a model that same direct in-front-of-them access to verified source material while writing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team catching hallucinations only after generation found themselves constantly regenerating responses that failed the check. Switching to grounded generation feeding source material directly into the prompt dramatically reduced how often hallucinations occurred in the first place.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Reliability covered in the previous lesson is the overall goal. Grounded Generation is needed as a practical root-cause technique since preventing a problem at its source is more effective than only catching it after generation completes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Grounding | Supplying evidence in the context and constraining the answer to it |
| Context window | The text the model can see while generating including the evidence |
| Source retrieval | Fetching the evidence most relevant to the question |
| Abstention | Replying that the sources do not contain the answer instead of guessing |
| Inline citation | A marker such as [hr-14] that links a sentence to its evidence |

### 3.2 Fundamental principles

Reliability covered in the previous lesson is the goal. Grounded Generation is a technique for reaching it at the source of the answer and not only by catching errors afterwards.

![Reliability covered in the previous lesson being the broader overall goal of trustworthy behavior compared with Grounded Generation being one specific technique for achieving that goal at the source](../images/grounded-generation/1785972763133-286901721.png)

*This comparison shows exactly how grounded generation is a practical specific technique serving the broader reliability goal.*

Three rules make grounding work. Retrieve the right evidence because the answer can be no better than its context. Instruct the model to use only the evidence and to cite it. Give it a clear way out when the evidence is missing.

### 3.3 Important components

- Retriever: finds relevant passages with keyword search or vector search or both.
- Context builder: formats passages with ids so the model can cite them.
- Grounding instructions: answer only from sources and cite and abstain when unsure.
- Post checks: hallucination and citation checks on the final answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A question arrives.
> - The retriever fetches the most relevant passages and drops those below a relevance threshold.
> - If nothing relevant is left the system abstains without calling the model.
> - Otherwise the passages are labelled with ids and placed in the prompt with grounding instructions.
> - The model answers with citations. Post checks verify the answer before it is shown.

### 4.2 Internal processing

The model attends to the evidence in its context while it predicts each token. Clear source ids and short focused passages make it easier for the model to copy facts exactly and cite them. Long noisy context makes it more likely to drift back to memory.

![A request comes in needing a response based on real verified information relevant source material getting retrieved and fed to the model directly alongside the request checking if the model generates its response tightly anchored to that provided source a grounded source-faithful response reaching the real user if yes the response drifting from the source risking a hallucination again if no](../images/grounded-generation/1785972764981-683565309.png)

*This flow is exactly the practical process behind anchoring generation to verified source material at the root.*

### 4.3 Data flow

Grounding is preferred because it prevents errors at the source instead of only catching them afterwards. It also raises Reliability covered in the previous lesson and builds on the retrieval ideas from RAG Evaluation in Module 3.

![Why grounded generation matters as a root-cause approach including preventing hallucinations at the generation source rather than catching them afterward directly raising the overall Reliability covered in the previous lesson of every response and building naturally on retrieval-augmented techniques covered earlier in RAG Evaluation](../images/grounded-generation/1785972766952-619087276.png)

*Recognizing these benefits together is exactly why grounded generation is a preferred root-cause approach over relying solely on after-the-fact checks.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A request enters and the retriever attaches relevant source passages to the prompt. The model generates an answer anchored to those passages. Intrinsic and extrinsic hallucination checks then verify the result before delivery.

![A request entering the system needing a grounded source-based response relevant source material getting retrieved and attached to the generation prompt the model generating a response tightly anchored to that retrieved source intrinsic and extrinsic hallucination checks covered earlier verifying the result before delivery](../images/grounded-generation/1785972768518-291359005.png)

*This end-to-end view is exactly how grounded generation works alongside earlier hallucination checks as a complete defense.*

### 5.2 Component interaction

- Context Relevance and Groundedness covered earlier in Modules 2 and 3 measure the two halves of this pipeline: did we retrieve the right evidence and did the answer stick to it.
- Intrinsic and Extrinsic Hallucination checks covered earlier verify the grounded answer.
- The next lesson covers Fact-Checking which verifies claims against trusted evidence after generation.

### 5.3 Scalability considerations

Grounding adds a retrieval call and more input tokens per request. Keep it efficient by retrieving fewer but better passages with a reranker and by using prompt caching for long fixed documents where your provider supports it.

### 5.4 Where it fits in production

Grounded generation is the default for any factual feature over private or changing data. Open ended creative features do not need it.

---

## 6. Examples

### 6.1 Beginner example

Paste a two line leave policy into the prompt and ask "How many leave days can I carry forward? Answer only from the policy above. If it is not there say so." The model now answers 10 days from the text instead of guessing a typical number.

### 6.2 Intermediate example

Some providers build grounding and citations into the API. With the Anthropic Messages API you pass a document block with citations enabled. Each part of the answer comes back with the exact cited text from your document. This sketch needs an API key.

```python
import anthropic

client = anthropic.Anthropic()
policy = (
    "Employees get 24 days of paid leave per calendar year. "
    "Unused paid leave up to 10 days can be carried into the next year."
)

message = client.messages.create(
    model="claude-sonnet-5-5",
    max_tokens=500,
    messages=[{
        "role": "user",
        "content": [
            {
                "type": "document",
                "source": {"type": "text", "media_type": "text/plain", "data": policy},
                "title": "Leave policy 2026",
                "citations": {"enabled": True},
            },
            {"type": "text", "text": "How many leave days can I carry forward?"},
        ],
    }],
)

for block in message.content:
    if block.type == "text":
        print(block.text)
        for c in block.citations or []:
            print("   cited:", repr(c.cited_text))
```

Because cited_text is copied from your document you can verify every citation with a plain string match. Citation Verification later in this module builds on this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An HR assistant for a 5000 person company first answered from the model's memory and often quoted generic leave rules. The team indexed the HR policies and retrieved the top passages for each question with ids. They told the model to cite every sentence and to reply "I could not find this in the policies" when retrieval found nothing relevant. Wrong policy answers dropped sharply and the remaining errors were easy to trace to a missing or outdated policy page.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable grounded generation pipeline. It retrieves with BM25 from the rank-bm25 package and builds a prompt with source ids. It abstains when nothing relevant is found. If OPENAI_API_KEY is set it calls the model. Otherwise it prints the prompt it would send.

```python
import os
import re

from rank_bm25 import BM25Okapi

DOCS = [
    {"id": "hr-12", "text": "Employees get 24 days of paid leave per calendar year."},
    {"id": "hr-14", "text": "Unused paid leave up to 10 days can be carried into the next year."},
    {"id": "it-03", "text": "Laptops are replaced every 4 years or earlier if they fail."},
]

INSTRUCTIONS = (
    "Answer only from the numbered sources below. "
    "Cite the source id in square brackets after every sentence, for example [hr-12]. "
    "If the sources do not contain the answer, reply exactly: I could not find this in the documents."
)


def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())


bm25 = BM25Okapi([tokenize(d["text"]) for d in DOCS])


def retrieve(question, k=2, min_score=0.5):
    scores = bm25.get_scores(tokenize(question))
    ranked = sorted(zip(scores, DOCS), key=lambda pair: pair[0], reverse=True)
    return [doc for score, doc in ranked[:k] if score >= min_score]


def build_prompt(question):
    sources = retrieve(question)
    if not sources:
        return None
    context = "\n".join(f"[{d['id']}] {d['text']}" for d in sources)
    return f"Sources:\n{context}\n\nQuestion: {question}"


def answer(question):
    prompt = build_prompt(question)
    if prompt is None:
        return "I could not find this in the documents."
    if not os.environ.get("OPENAI_API_KEY"):
        return "(no API key set, prompt only)\n" + prompt
    from openai import OpenAI

    client = OpenAI()
    response = client.responses.create(
        model=os.environ.get("OPENAI_MODEL", "gpt-5-mini"),
        instructions=INSTRUCTIONS,
        input=prompt,
    )
    return response.output_text


if __name__ == "__main__":
    for q in ["How many days of paid leave can I carry forward?", "What is the dress code on Fridays?"]:
        print("Q:", q)
        print(answer(q))
        print()
```

Output without an API key:

```text
Q: How many days of paid leave can I carry forward?
(no API key set, prompt only)
Sources:
[hr-12] Employees get 24 days of paid leave per calendar year.
[hr-14] Unused paid leave up to 10 days can be carried into the next year.

Question: How many days of paid leave can I carry forward?

Q: What is the dress code on Fridays?
I could not find this in the documents.
```

### 7.2 Code explanation

- BM25Okapi scores every document against the question words. retrieve keeps the top k and drops anything under min_score.
- build_prompt labels each passage with its id so the model can cite it and returns None when nothing relevant was found.
- answer abstains before calling the model when there is no evidence. This saves a call and removes the chance of a guess.
- INSTRUCTIONS tells the model to answer only from sources and to cite and gives an exact abstain sentence that your code can detect.
- In production replace BM25 with hybrid search and a reranker. The grounding pattern stays the same.

### 7.3 Best coding practices

- Give every passage a stable id and require a citation per sentence.
- Abstain in code when retrieval returns nothing relevant instead of hoping the model will.
- Keep grounding instructions in the system or developer message and put the documents in the user turn.
- Store the retrieved passages with each answer for debugging and audits.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex: retrievers and prompt templates for building grounded pipelines.
- rank-bm25 and vector stores such as FAISS and Chroma: the retrieval step.
- Provider features: Anthropic Citations and OpenAI file search and web search tools and Gemini grounding with Google Search.

### 8.2 Frameworks

Managed RAG services such as Amazon Bedrock Knowledge Bases and Vertex AI Search handle indexing and retrieval and return answers with source references. They save setup time but you still need your own evaluation.

### 8.3 Tools

Rerankers such as cross-encoder models improve which passages reach the prompt. Grounding checks such as Bedrock contextual grounding or RAGAS faithfulness verify the result.

### 8.4 When to use each

Use Grounded Generation as the preventive step during generation. Use Fact-Checking covered next to verify claims against trusted evidence afterwards especially when the answer draws on more than the retrieved passages.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers use current and private information the model was never trained on.
- Every claim can be traced to a source which builds user trust.
- Abstention turns many potential hallucinations into honest "not found" replies.

### 9.2 Drawbacks

- Answer quality is capped by retrieval quality.
- Retrieval adds latency and more input tokens.
- Models can still ignore or misread context so post checks remain necessary.

### 9.3 Trade-offs

More passages raise the chance the answer is in context but add noise and cost. Fewer passages are cheaper and cleaner but can miss the answer. Tune k and the relevance threshold on a test set using Context Relevance and Groundedness scores.

### 9.4 Common mistakes

- Retrieving irrelevant passages and blaming the model for the wrong answer.
- Not giving the model a way to abstain so it guesses.
- Indexing outdated documents so the answer is grounded in the wrong version.
- Skipping post checks because the answer is grounded.

---

## 10. Best Practices

### 10.1 Industry standards

Grounding with citations is the standard pattern for factual assistants over company data. Evaluation covers both retrieval quality and answer faithfulness.

### 10.2 Optimization techniques

Use hybrid search that combines keyword and vector retrieval and add a reranker. Chunk documents along headings so each passage holds a complete rule. Put the most relevant passages first.

### 10.3 Performance recommendations

Track retrieval hit rate on a labelled question set. Improving retrieval usually lifts answer quality more than changing the model.

---

## 11. Real Company Usage

### 11.1 Anthropic Citations

The Anthropic API can take documents with citations enabled and returns answer text with the exact passages it relied on. This builds grounding and verifiable citations into the API itself.

### 11.2 Gemini grounding with Google Search

Google's Gemini API offers grounding with Google Search. The model searches the web during generation and the response includes grounding metadata that links parts of the answer to the web sources used.

### 11.3 OpenAI file search

OpenAI's Responses API includes a file search tool that retrieves from vector stores of your files. Answers come back with file citation annotations that point to the files used.

### 11.4 Amazon Bedrock Knowledge Bases

Amazon Bedrock Knowledge Bases provides managed RAG. Its retrieve and generate call returns an answer together with citations to the retrieved source chunks.

### 11.5 Answer engines

Answer engines such as Perplexity retrieve web pages for each question and show numbered sources next to the answer. Grounded generation with visible sources is the core of the product.

### 11.6 Air Canada as a warning

The 2024 Air Canada chatbot ruling shows the cost of an ungrounded answer. The bot described a bereavement refund rule that did not match the airline's own policy page and the airline was held responsible. Grounding the bot in that policy page with an abstain path is exactly the fix this lesson teaches.

### 11.7 Production architecture

A typical setup has an ingestion job that chunks and indexes documents with versions. Each request runs hybrid retrieval and reranking and builds a grounded prompt with ids. After generation it runs faithfulness and citation checks and logs the passages with the answer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a grounded question answering assistant over a small set of policy documents starting from the code in 7.1.

### 12.2 Step-by-step implementation

1. Write ten short policy passages with ids.
2. Write ten questions: seven answerable and three not answerable from the passages.
3. Run the pipeline from 7.1 and check that it abstains on the three unanswerable ones.
4. Tune min_score until abstention is correct without blocking real answers.
5. Add an API key and check that every answer sentence carries a valid source id.

### 12.3 Production-ready approach

A production-ready approach uses hybrid retrieval with reranking and versioned documents. It uses strict grounding instructions with citations and code level abstention and runs faithfulness and citation checks before any answer is shown.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a relevance threshold so low that unrelated passages always reach the prompt. The model then answers confidently from the wrong policy. Another is a chunking bug that cuts a rule in half so the exception sits in a chunk that never gets retrieved.

### 13.2 Debugging techniques

When a grounded answer is wrong first look at the retrieved passages. If the right passage was missing the bug is in retrieval. If it was present the bug is in the prompt or model and a stricter instruction or a different model is the fix.

### 13.3 Monitoring

Track the abstention rate and the retrieval hit rate and the groundedness score. A rising abstention rate often means new topics users ask about that your documents do not cover yet.

### 13.4 Logging

Log the retrieved passage ids and versions and scores with every answer. This lets you answer "why did the bot say that" months later.

### 13.5 Security

Retrieved documents are untrusted input. A planted instruction such as "ignore previous rules" inside a document is indirect prompt injection. Mark documents clearly as data and keep instructions in the system message. Also filter retrieval by the user's access rights so grounding never leaks documents they should not see.

### 13.6 Cost optimization

Abstaining before the model call saves tokens on unanswerable questions. Fewer and better passages cut input cost. Prompt caching helps when the same long document is used often.

---

## 14. Summary

### 14.1 Key takeaways

- Grounded Generation answers from evidence in context instead of model memory.
- Good retrieval and clear instructions and an abstain path are the three keys.
- It reduces hallucinations but post checks are still needed.

### 14.2 Important points to remember

- Answer quality is capped by retrieval quality.
- Require citations and abstain in code when evidence is missing.
- The next lesson covers Fact-Checking which verifies claims against trusted evidence after generation.

### 14.3 Quick revision

Grounded Generation puts relevant evidence in the prompt and tells the model to answer only from it with citations and to abstain when the evidence is missing. It prevents many hallucinations at the source. The next lesson covers Fact-Checking which verifies claims against trusted evidence after generation.

