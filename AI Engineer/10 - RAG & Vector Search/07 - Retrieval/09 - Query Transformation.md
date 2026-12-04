# Query Transformation

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/query-transformation

The previous lesson covered query expansion which adds related terms to a query. This lesson covers query transformation a broader family of techniques that rewrite or restructure the query into a different form before retrieval.

![An original query decomposed rephrased or otherwise transformed to be better suited for retrieval](../images/query-transformation/1785844979912-276855799.png)

*This is exactly what query transformation covers: the broader set of ways a query can be reshaped before retrieval.*

---

## 1. Introduction

### 1.1 What is it?

Query transformation uses a language model or rules to turn the user's question into something that retrieves better. The four common forms are a rewritten standalone query a hypothetical answer passage (HyDE) a set of smaller sub-questions (decomposition) and a more general step-back question.

Query expansion from the previous lesson keeps the query and adds words. Transformation changes the query itself. The retriever never sees the raw question or sees it only together with the transformed version.

### 1.2 Why does it exist?

User questions are often a poor search key. In a chat the follow-up what about for Max plan makes no sense without the earlier messages. A short question looks nothing like the long policy paragraph that answers it. A comparison question needs facts from several documents that no single search will return together.

Each transformation fixes one of these mismatches between how people ask and how documents are written.

### 1.3 Why should you learn it?

Query transformation is one of the most common upgrades from a basic RAG pipeline to an advanced one. Frameworks ship it as ready made components and interviewers often ask about HyDE and decomposition. Knowing when each technique helps and what it costs lets you add it only where it pays off.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Breaking a large complicated task into smaller more manageable pieces makes it much easier to complete each piece well. Query transformation does something similar breaking a complex question into smaller easier sub-questions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user asks a complex multi-part question that a single retrieval pass struggles to answer well. Query transformation solves this by breaking the question into simpler sub-questions or reshaping it into a more retrieval-friendly form.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without query transformation follow-up questions in a chat retrieve nothing useful short questions miss long answer passages and multi-part questions return documents for only one part. Simple expansion with extra words does not fix any of these.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query transformation | Rewriting or restructuring a query into a different form for better retrieval |
| Query rewriting | Turning a vague or conversational query into a clear standalone search query |
| HyDE | Hypothetical Document Embeddings. A language model writes a hypothetical answer and its embedding is used for search instead of the raw query |
| Query decomposition | Breaking a complex question into smaller sub-questions that are retrieved separately |
| Step-back prompting | Asking a more general question first to retrieve background principles |
| Standalone question | A rewritten follow-up question that includes all needed context from the chat history |

### 3.2 Fundamental principles

HyDE was introduced by Gao and others in 2022. An original query is used to generate a hypothetical answer. The answer may contain wrong facts but it uses the same vocabulary and style as real answer documents. This hypothetical document is embedded and searched and real documents close to it are returned. The fake answer is never shown to the user.

![An original query generating a hypothetical answer forming a hypothetical document then embedded and searched to produce retrieved results](../images/query-transformation/1785791454970-832746394.png)

*This HyDE technique often works better than searching with the raw query directly since the hypothetical answer can be closer in style to the actual documents being searched.*

### 3.3 Important components

- A language model used to generate hypothetical answers or sub-questions.
- The transformed query in whatever new form it takes such as a hypothetical document or sub-question set.
- The retrieval system covered throughout this module that searches using this transformed form.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the original user query.
> - Choose a transformation technique such as generating a hypothetical answer or breaking it into sub-questions.
> - Apply the chosen transformation using a language model.
> - Use the transformed form for retrieval instead of the original query.

### 4.2 Internal processing

Decomposition sends the question to a language model with an instruction to list the separate facts needed. A comparison of two plans becomes four sub-questions about price and benefits of each plan. Each sub-question is retrieved separately and the results are merged and passed to the answer step. Sequential decomposition is also possible where the answer to one sub-question is used to write the next.

![A complex question being decomposed into Sub-Question 1 Sub-Question 2 and Sub-Question 3](../images/query-transformation/1785791456379-971635109.png)

*This decomposition into smaller more focused pieces often significantly improves retrieval quality for complex multi-part questions.*

### 4.3 Data flow

Step-back prompting was described by Google DeepMind researchers in 2023. For a very specific question such as why does my 2 crore home loan EMI change after an RBI repo rate hike the system first asks a general question such as how do floating rate home loans respond to repo rate changes. It retrieves for both and gives the model the background principle and the specific details.

![A specific question stepping back to a general concept providing broader context](../images/query-transformation/1785791457910-834968206.png)

*This step-back prompting technique is especially useful when a question needs broader background information to answer well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a pipeline the transformation step sits between the user and the retriever. A simple router can choose the technique. Follow-up messages get a standalone rewrite. Long or multi-part questions get decomposition. Short factual questions in a domain with long documents get HyDE. Everything else goes straight to retrieval.

The diagram summarises the main transformation types. Each is suited to a different kind of question.

![Query transformation types including HyDE decomposition and step-back prompting](../images/query-transformation/1785791459352-427042395.png)

*Choosing the right transformation type depends heavily on the nature of the original question and what kind of retrieval improvement is needed.*

### 5.2 Component interaction

- Query transformation builds on query expansion from the previous lesson but changes the query itself instead of only adding terms.
- It relies on a language model so prompt design and model choice affect retrieval quality.
- Multi-query retrieval covered in the next lesson generates several paraphrases of one question and merges their results which is closely related to decomposition.

### 5.3 Scalability considerations

Every transformation adds at least one language model call before retrieval. Decomposition also multiplies the number of retrieval calls by the number of sub-questions. Run sub-question retrieval in parallel use a small fast model for the transformation and cache results for repeated queries.

### 5.4 Where it fits in production

Query transformation fits in RAG systems that handle chat style follow-ups complex analytical questions or domains where questions and documents are written very differently such as legal and policy content.

---

## 6. Examples

### 6.1 Beginner example

See why HyDE helps. The hypothetical passage below is the kind of text a language model would write for the question. It is hard coded here so the example runs without an API key. TF-IDF is used so you can see the effect of shared vocabulary.

```python
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

documents = [
    "Employees may carry forward up to 15 days of unused earned leave to the next calendar year. Leave above this limit lapses on 31 December.",
    "Sick leave requires a medical certificate for absences longer than two days.",
    "The office remains closed on national holidays listed in the annual calendar.",
]
query = "what happens to my leftover holidays in january"
hypothetical = (
    "Unused earned leave can be carried forward to the next year up to a limit. "
    "Any leave above the limit lapses at the end of December."
)

vectorizer = TfidfVectorizer(stop_words="english").fit(documents + [query, hypothetical])
doc_matrix = vectorizer.transform(documents)

for name, text in [("raw query", query), ("HyDE passage", hypothetical)]:
    scores = cosine_similarity(vectorizer.transform([text]), doc_matrix)[0]
    best = int(np.argmax(scores))
    print(f"{name:<13} -> doc {best}  scores {np.round(scores, 3).tolist()}")

```

Output:

```text
raw query     -> doc 2  scores [0.0, 0.0, 0.126]
HyDE passage  -> doc 0  scores [0.639, 0.105, 0.0]
```

The raw question uses words like leftover and holidays so it matches the national holidays document. The hypothetical passage uses the policy words carried forward leave and lapses and lands on the right document. Dense embeddings show the same effect in a softer form.

### 6.2 Intermediate example

Now decompose a comparison question. The sub-questions are written by hand here and would come from a language model in practice.

```python
import re
from rank_bm25 import BM25Okapi

documents = [
    "Plan Basic price is 199 rupees per month with 2 GB data per day",
    "Plan Max price is 499 rupees per month with unlimited 5G data",
    "Plan Max includes free OTT subscriptions for 12 months",
    "Plan Basic has no OTT benefits",
    "How to port your number to our network",
]
STOP = {"what", "is", "the", "of", "and", "does", "do", "how", "to", "per", "with", "our", "your", "for", "include", "includes", "come"}

def tokenize(text):
    return [t for t in re.findall(r"[a-z0-9]+", text.lower()) if t not in STOP]

bm25 = BM25Okapi([tokenize(d) for d in documents])

def retrieve(query, k=2):
    scores = bm25.get_scores(tokenize(query))
    order = scores.argsort()[::-1][:k]
    return [int(i) for i in order if scores[i] > 0]

question = "Compare the price and OTT benefits of Basic and Max"
sub_questions = [
    "What is the price of plan Basic",
    "What is the price of plan Max",
    "What OTT benefits does plan Basic have",
    "What OTT subscriptions come with plan Max",
]

print("Single query:", sorted(retrieve(question)))
merged = []
for sq in sub_questions:
    hits = retrieve(sq, k=1)
    print(f"  {sq:<42} -> {hits}")
    merged += [h for h in hits if h not in merged]
print("Decomposed  :", sorted(merged))

```

Output:

```text
Single query: [2, 3]
  What is the price of plan Basic            -> [0]
  What is the price of plan Max              -> [1]
  What OTT benefits does plan Basic have     -> [3]
  What OTT subscriptions come with plan Max  -> [2]
Decomposed  : [0, 1, 2, 3]
```

The single query returns only the two OTT documents and misses both price documents. The four sub-questions each find one focused document and together cover everything the answer needs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A telecom support chatbot gets the message and what about Max after the user asked about the Basic plan price. A rewrite step turns it into what is the price of plan Max using the chat history. Without that step the retriever searches for the words what about Max and returns random results. Conversational RAG templates in LangChain and LlamaIndex include this rewrite step for exactly this reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete HyDE implementation with the OpenAI Responses API for the hypothetical passage and Sentence Transformers for the embeddings. It needs an OPENAI_API_KEY and downloads a small embedding model on first run.

```python
from openai import OpenAI
from sentence_transformers import SentenceTransformer

client = OpenAI()
embedder = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

documents = [
    "Employees may carry forward up to 15 days of unused earned leave to the next calendar year.",
    "Sick leave requires a medical certificate for absences longer than two days.",
    "The office remains closed on national holidays listed in the annual calendar.",
]
doc_vectors = embedder.encode_document(documents, normalize_embeddings=True)

def generate_hypothetical(query, model="gpt-5-mini"):
    response = client.responses.create(
        model=model,
        instructions="Write a short passage of 2 to 3 sentences that answers the question in the style of a company policy document.",
        input=query,
    )
    return response.output_text

def hyde_search(query, top_k=2):
    passage = generate_hypothetical(query)
    vectors = embedder.encode_document([passage, query], normalize_embeddings=True)
    hyde_vector = vectors.mean(axis=0, keepdims=True)
    scores = embedder.similarity(hyde_vector, doc_vectors)[0]
    top = scores.argsort(descending=True)[:top_k]
    return passage, [(documents[i], round(float(scores[i]), 3)) for i in top]

passage, results = hyde_search("what happens to my leftover holidays in january")
print(passage)
for doc, score in results:
    print(score, doc)

```

The printed passage changes from run to run. The carry forward policy document should rank first.

### 7.2 Code explanation

- generate_hypothetical asks the model for a short passage in the style of the documents being searched. Matching the style is what makes HyDE work.
- The passage and the original query are both embedded and averaged. The HyDE paper also combines several generated passages with the query so that no single wrong passage dominates.
- Search runs against the real document vectors and only real documents are returned. The hypothetical passage is used for retrieval and is never shown as an answer.
- The function returns the passage too so you can log it and debug bad retrievals.

### 7.3 Best coding practices

- Test whether HyDE improves results for your domain because its benefit varies and a good embedding model may already be enough.
- Ask for passages in the style and length of your documents.
- For decomposition check that the sub-questions together cover the full intent and cap their number.
- For chat rewriting pass only the last few turns of history and keep the rewritten query short.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain HypotheticalDocumentEmbedder in langchain_classic.chains for HyDE and history aware retriever helpers for conversational rewriting.
- LlamaIndex HyDEQueryTransform StepDecomposeQueryTransform and SubQuestionQueryEngine.
- Haystack pipelines where a prompt builder and a generator component sit before the retriever.
- DSPy for optimising the transformation prompts against an evaluation set.

### 8.2 Frameworks

Most advanced RAG frameworks include query transformation as an optional pre-retrieval step. Agent frameworks go further and let the model decide when to search again with a new query which you will meet in the agentic RAG lessons.

### 8.3 Tools

Use a labelled query set and compare recall at k with and without each transformation. Log the transformed queries because most failures are visible by reading them.

### 8.4 When to use each

Use a standalone rewrite for chat follow-ups. Use HyDE when short questions must match long documents written in a different style. Use decomposition for comparison and multi-part questions. Use step-back prompting when the answer needs a general principle as well as specific facts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can significantly improve retrieval for complex or unusually phrased questions.
- Offers multiple distinct techniques suited to different kinds of retrieval challenges.

### 9.2 Drawbacks

- Adds extra language model calls which increase latency and cost.
- Not every question benefits and simple questions can get worse.
- HyDE can mislead retrieval when the model confidently writes a wrong answer about a topic it does not know well such as private company data.
- Decomposition can produce redundant or off topic sub-questions.

### 9.3 Trade-offs

Query transformation trades added latency and cost for potentially much better retrieval quality on complex or difficult questions.

### 9.4 Common mistakes

- Applying query transformation universally even for simple questions that do not need it.
- Not validating that a chosen transformation technique actually helps for the specific domain.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice applies query transformation selectively based on query complexity or measured retrieval difficulty.

### 10.2 Optimization techniques

Combine transformation techniques where useful such as decomposing a question and then applying HyDE to each sub-question.

### 10.3 Performance recommendations

Measure retrieval quality with and without transformation on real evaluation data before deploying it broadly.

---

## 11. Real Company Usage

### 11.1 Google

Google DeepMind researchers published Take a Step Back in 2023 showing that asking a more abstract question first improved reasoning and retrieval augmented question answering on several benchmarks.

### 11.2 OpenAI

OpenAI documents that its file search tool rewrites user queries for search and breaks complex queries into multiple searches that run in parallel.

### 11.3 Carnegie Mellon University and Waterloo

The HyDE paper Precise Zero-Shot Dense Retrieval without Relevance Labels by Gao Ma Lin and Callan from CMU and the University of Waterloo introduced hypothetical document embeddings in 2022.

### 11.4 LlamaIndex

LlamaIndex ships a SubQuestionQueryEngine that decomposes a question into sub-questions routed to different data sources and then combines the answers.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases offers a query decomposition option that breaks complex queries into smaller sub-queries before retrieval.

### 11.6 Microsoft

Researchers from Microsoft Research Asia and Shanghai Jiao Tong University proposed the Rewrite-Retrieve-Read approach in 2023 in which a model rewrites the query before retrieval. Azure AI Search agentic retrieval also uses a language model to plan focused sub-queries from a conversation.

### 11.7 Production architecture

A typical advanced RAG system routes each question to the transformation it needs runs the resulting searches in parallel merges and re-ranks the results and logs the transformed queries for evaluation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a HyDE-based retrieval system and compare its results against direct query-based retrieval.

### 12.2 Step-by-step implementation

1. Collect a small set of documents and a set of test queries.
2. Implement a HyDE function that generates a hypothetical answer for each query.
3. Retrieve results using both the raw query and the HyDE-generated hypothetical document.
4. Compare which approach produces more relevant results.

### 12.3 Production-ready approach

A production-ready approach uses a small router to pick a transformation by query type uses a fast model with a strict output format caches transformations and keeps a feature flag to fall back to the raw query when evaluation shows no gain.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying query transformation to every query regardless of complexity adding unnecessary latency without meaningful benefit.

### 13.2 Debugging techniques

If transformation does not seem to help compare retrieval quality directly with and without it on the same set of test queries.

### 13.3 Monitoring

Monitor latency and retrieval quality together since transformation techniques trade one for the other.

### 13.4 Logging

Log both the original query and its transformed form making it easier to debug unexpected retrieval results.

### 13.5 Security

Generated passages and sub-questions are model output and must never be shown to users as facts. A user can also try prompt injection through the query so keep the transformation prompt narrow and never let transformed text change access filters.

### 13.6 Cost optimization

Apply query transformation selectively only for questions that genuinely benefit to avoid unnecessary language model costs.

---

## 14. Summary

### 14.1 Key takeaways

- Query transformation rewrites or restructures a query into a standalone query a hypothetical answer sub-questions or a step-back question.
- HyDE matches the style of answer documents and decomposition covers multi-part questions.
- It can greatly improve retrieval for complex or conversational questions but adds latency and cost.

### 14.2 Important points to remember

- Apply transformation selectively based on query complexity rather than universally.
- Validate that a chosen transformation technique actually improves results for the specific domain.
- The next lesson covers multi-query retrieval generating several query variations for one question.

### 14.3 Quick revision

Query transformation reshapes a query before retrieval through standalone rewriting HyDE decomposition and step-back prompting and should be applied selectively by query type. The next lesson covers multi-query retrieval which generates several query variations for one question and merges their results.

