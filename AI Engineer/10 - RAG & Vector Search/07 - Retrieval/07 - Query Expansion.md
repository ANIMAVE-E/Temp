# Query Expansion

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/query-expansion

The previous lesson covered metadata retrieval filtering and searching using structured metadata fields. This lesson starts a series on improving queries themselves beginning with query expansion adding related terms to improve retrieval.

![An original query with related terms added producing a broader more complete search](../images/query-expansion/1785844976877-15533742.png)

*This is exactly what query expansion does: it adds related terms to widen the search and catch more relevant results.*

---

## 1. Introduction

### 1.1 What is it?

Query expansion adds related terms synonyms or short related phrases to the user's query before retrieval. The retriever then searches with the original words plus the additions so documents that use different vocabulary can still match.

The added terms can come from a fixed synonym list from the top results of a first search which is called pseudo-relevance feedback from past query logs or from a language model.

### 1.2 Why does it exist?

Queries are short. Most search queries are only two to four words and users pick their own words. A user types car repair while the garage page says vehicle service. A user types salary slip while HR documents say payslip. Keyword retrieval cannot match these and even dense retrieval can miss them in specialised domains.

Query expansion was one of the earliest fixes for this vocabulary mismatch and it is still useful in modern RAG systems.

### 1.3 Why should you learn it?

Query expansion is a cheap way to raise recall especially for the BM25 and sparse retrievers covered earlier in this module. It also opens a group of lessons on improving the query itself. The next lesson on query transformation goes further and rewrites or restructures the query instead of only adding words.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You ask a friend for a good dosa place and they also suggest places known for idli and uttapam because those places usually serve great dosa too. Query expansion works the same way. It broadens a query with closely related terms so you do not miss good options described in other words.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user searches for car repair but misses documents that only mention auto mechanic or vehicle service. Query expansion solves this by adding these related terms to the original query automatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without query expansion a narrowly phrased query misses relevant documents simply because they used different but related wording. Rewriting every document to include every synonym is impossible. Adding a few well chosen terms to the short query is cheap.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query expansion | Adding related terms or phrases to a query to improve retrieval recall |
| Synonym expansion | Adding words with the same meaning from a dictionary or domain synonym list |
| Pseudo-relevance feedback (PRF) | Assuming the top results of a first search are relevant and adding their important terms to the query |
| RM3 | A classic PRF method that builds a weighted expansion term list from top documents and mixes it with the original query |
| LLM expansion | Asking a language model to generate related terms or a short pseudo answer and adding it to the query as in query2doc |
| Query drift | When added terms pull the query away from what the user meant and precision drops |

### 3.2 Fundamental principles

An original query like car repair gets related terms added producing an expanded query like car repair auto mechanic and vehicle service.

![An original query for car repair having related terms added producing an expanded query with car repair auto mechanic and vehicle service](../images/query-expansion/1785791276634-144778299.png)

*This expanded set of terms is exactly what lets retrieval catch documents using different but closely related wording.*

### 3.3 Important components

- A source of related terms such as a synonym dictionary or a language model.
- The original query that forms the base that gets expanded.
- A retrieval system covered throughout this module that actually uses the expanded query.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the original user query.
> - Generate related terms using a synonym dictionary a language model or past query logs.
> - Combine the original query with these related terms into an expanded query.
> - Run retrieval using this expanded query instead of the original alone.

### 4.2 Internal processing

Each source has a different strength. Synonym dictionaries are fast and predictable but must be maintained by hand for each domain. Pseudo-relevance feedback needs no extra resources but adds a second search and can drift when the first results are wrong. Query logs reveal how real users phrase the same need. Language models know a lot of vocabulary and can write a short pseudo document but add latency cost and the risk of made up terms.

Expanded queries usually keep the original terms with a higher weight. For BM25 a simple trick is to repeat the original query once or more so the added terms help without dominating.

![Query expansion sources including synonym dictionaries language model generated terms and past query logs](../images/query-expansion/1785791278106-719075367.png)

*Combining multiple sources like these often produces more robust query expansion than relying on any single source alone.*

### 4.3 Data flow

An original query alone produces narrower recall missing related documents. An expanded query produces broader recall catching related documents that use different wording.

![An original query alone giving narrower recall and missing related documents and an expanded query giving broader recall and catching related documents](../images/query-expansion/1785791279674-733005780.png)

*This recall improvement is the primary benefit that makes query expansion worth the added complexity.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Adding too many related terms can cause a query to drift away from the original intent. A well-tuned expansion keeps the query close to the original intent while still broadening recall.

![Too many added terms causing query drift away from original intent and well-tuned expansion keeping the query close to original intent](../images/query-expansion/1785791281107-985360742.png)

*This balance is exactly what needs careful tuning when implementing query expansion in a real system.*

### 5.2 Component interaction

- Query expansion works well alongside keyword search and sparse retrieval both covered earlier in this module.
- It can also complement semantic search though dense embeddings already capture some related meaning naturally.
- Query transformation covered in the next lesson takes a different approach and rewrites or restructures the query rather than just adding terms.

### 5.3 Scalability considerations

Dictionary expansion costs almost nothing. PRF doubles the number of searches. LLM expansion adds a model call of a few hundred milliseconds or more to every query unless the result is cached. Expanded queries also contain more terms which makes BM25 queries a little slower.

### 5.4 Where it fits in production

Query expansion fits well in production systems where recall matters and users often phrase queries too narrowly.

---

## 6. Examples

### 6.1 Beginner example

Expand a query with a small synonym table and search with BM25 before and after.

```python
import re
from rank_bm25 import BM25Okapi

documents = [
    "Find a trusted auto mechanic near you",
    "Vehicle service packages for every budget",
    "Bike repair kit for punctures",
    "Car insurance renewal guide",
]
synonyms = {
    "car": ["vehicle", "auto"],
    "repair": ["service", "mechanic"],
}

def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())

bm25 = BM25Okapi([tokenize(d) for d in documents])

def expand(query):
    terms = tokenize(query)
    extra = [s for t in terms for s in synonyms.get(t, [])]
    return terms + extra

def top(query_terms, k=2):
    scores = bm25.get_scores(query_terms)
    order = scores.argsort()[::-1][:k]
    return [documents[i] for i in order if scores[i] > 0]

print("Original:", top(tokenize("car repair")))
print("Expanded terms:", expand("car repair"))
print("Expanded:", top(expand("car repair")))

```

Output:

```text
Original: ['Car insurance renewal guide', 'Bike repair kit for punctures']
Expanded terms: ['car', 'repair', 'vehicle', 'auto', 'service', 'mechanic']
Expanded: ['Vehicle service packages for every budget', 'Find a trusted auto mechanic near you']
```

The original query only matches documents that share the word car or repair so it returns an insurance guide and a bike kit. After expansion the vehicle service and auto mechanic pages rise to the top.

### 6.2 Intermediate example

Now try pseudo-relevance feedback. The top result of the first search donates its strongest terms to the query and a second search runs with the expanded query.

```python
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

documents = [
    "UPI payment failed but money debited from account",
    "Money debited twice for a single UPI transaction refund process",
    "Refund for failed transactions is credited within 5 working days",
    "How to change your UPI PIN",
]
vectorizer = TfidfVectorizer(stop_words="english")
doc_matrix = vectorizer.fit_transform(documents)
vocab = vectorizer.get_feature_names_out()

def search(query, k=3):
    scores = cosine_similarity(vectorizer.transform([query]), doc_matrix)[0]
    order = np.argsort(-scores, kind="stable")[:k]
    return [(round(float(scores[i]), 3), documents[i]) for i in order]

query = "upi payment failed"
first = search(query)
print("First pass:")
for row in first:
    print(" ", row)

top_doc = documents.index(first[0][1])
weights = doc_matrix[top_doc].toarray().ravel()
new_terms = [vocab[i] for i in np.argsort(-weights, kind="stable") if weights[i] > 0 and vocab[i] not in query.split()][:3]
print("Added terms:", new_terms)

print("Second pass:")
for row in search(query + " " + " ".join(new_terms)):
    print(" ", row)

```

Output:

```text
First pass:
  (0.689, 'UPI payment failed but money debited from account')
  (0.191, 'Refund for failed transactions is credited within 5 working days')
  (0.184, 'How to change your UPI PIN')
Added terms: ['account', 'debited', 'money']
Second pass:
  (1.0, 'UPI payment failed but money debited from account')
  (0.319, 'Money debited twice for a single UPI transaction refund process')
  (0.131, 'Refund for failed transactions is credited within 5 working days')
```

The double debit refund document was not in the first top three. After feedback added debited and money it moved to second place. Notice that the generic refund document dropped. PRF helps when the first top result is right and causes drift when it is wrong.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> E-commerce and site search engines maintain synonym lists so that a query like mobile cover also matches phone case and back cover. Elasticsearch and OpenSearch apply these lists at query time through a synonym filter. Many RAG teams add an LLM expansion step only for short or failed queries to keep latency low for the rest.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete LLM based expansion function using the OpenAI Python SDK Responses API. It needs an OPENAI_API_KEY. Replace the model name with any small model available on your account.

```python
from openai import OpenAI

client = OpenAI()

def expand_query(query, n_terms=3, model="gpt-5-mini"):
    response = client.responses.create(
        model=model,
        instructions=(
            "You expand search queries for a retrieval system. "
            f"Return exactly {n_terms} short search phrases that mean the same as the query "
            "or name closely related terms. One phrase per line. No numbering and no extra text."
        ),
        input=query,
    )
    lines = [line.strip() for line in response.output_text.splitlines() if line.strip()]
    related = [line for line in lines if line.lower() != query.lower()][:n_terms]
    return {"original": query, "related": related, "expanded": " ".join([query, query] + related)}

result = expand_query("car repair")
print(result["related"])
print(result["expanded"])

```

For car repair the model typically returns phrases such as auto repair shop vehicle servicing and car mechanic. The exact phrases vary from run to run so tests should check the structure and not the words.

### 7.2 Code explanation

- client.responses.create sends the instructions and the query to the model and response.output_text returns the generated text.
- The instructions ask for one phrase per line so the output is easy to parse without guessing separators.
- The code drops empty lines and any line that just repeats the query and keeps at most n_terms phrases.
- The original query is repeated twice in the expanded string so that BM25 still weights the user's own words above the added ones.
- The function returns the original the related phrases and the expanded string so you can log all three.

### 7.3 Best coding practices

- Limit the number of added terms to avoid diluting the original intent.
- Keep the original query terms and give them more weight than the added terms.
- Test expansion on a labelled validation set and confirm it improves recall without a large precision loss.
- Cache expansions for frequent queries and set a timeout so a slow model call does not block search.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NLTK WordNet for general English synonyms in experiments.
- Pyserini which implements RM3 pseudo-relevance feedback on top of Lucene BM25.
- Elasticsearch and OpenSearch synonym and synonym_graph token filters for domain synonym lists.
- LangChain and LlamaIndex for LLM based query generation such as MultiQueryRetriever which is covered in the multi-query retrieval lesson.

### 8.2 Frameworks

Most search engines support synonym sets that can be updated without reindexing when applied at query time. Vector databases do not expand queries themselves so expansion for dense retrieval is usually done in application code before embedding.

### 8.3 Tools

Query logs are the best source of domain synonyms. Look for pairs of queries that users issue one after another in the same session or that lead to clicks on the same document.

### 8.4 When to use each

Use synonym lists when the domain has stable jargon. Use PRF when your first stage results are usually good and you want extra recall for free. Use LLM expansion for short or vague queries and for keyword retrievers. Dense retrievers gain less from simple synonyms because embeddings already capture them.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves recall by catching documents that use related but different wording.
- Can be automated using synonym dictionaries or language models requiring little manual effort.

### 9.2 Drawbacks

- Too much expansion can dilute the query intent and hurt precision.
- LLM expansion adds latency and cost and the model may invent terms that do not exist in your domain.
- PRF depends on the first results being relevant and makes the drift worse when they are not.
- Expansion helps keyword retrieval much more than strong dense retrieval.

### 9.3 Trade-offs

More aggressive expansion improves recall but risks hurting precision. Conservative expansion preserves precision but gains less recall improvement.

### 9.4 Common mistakes

- Adding too many unrelated terms causing the query to drift from its original intent.
- Never measuring whether expansion actually improves retrieval quality for the specific application.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice measures the effect of query expansion on both recall and precision before deploying it broadly.

### 10.2 Optimization techniques

Limit expansion to a small number of closely related terms and weight them below the original terms. Apply expansion only when needed for example when the first search returns few results or low scores.

### 10.3 Performance recommendations

Cache expanded queries for common search terms avoiding repeated expansion cost for the same queries.

---

## 11. Real Company Usage

### 11.1 Google

Google has explained publicly that its search systems understand synonyms and related words so that results can match pages that do not contain the exact query terms. Its 2010 era synonyms system was described on the official Google Search blog.

### 11.2 OpenAI

OpenAI documents that the file search tool can rewrite and expand the user query into multiple search queries before searching a vector store.

### 11.3 Microsoft Research

Microsoft researchers published query2doc in 2023. A language model writes a short pseudo document for the query and appending it to the query improved BM25 retrieval on MS MARCO and TREC benchmarks.

### 11.4 University of Waterloo

The Anserini and Pyserini toolkits from the University of Waterloo provide standard implementations of BM25 with RM3 query expansion that are widely used as research baselines.

### 11.5 Amazon

Amazon OpenSearch Service supports synonym filters and synonym files so that product search can match a query to items described with different words.

### 11.6 Microsoft

Azure AI Search supports synonym maps that expand query terms with equivalent terms at query time.

### 11.7 Production architecture

A typical production RAG system uses domain synonym lists for keyword search applies LLM expansion or multi-query generation only for short or ambiguous queries and measures recall and precision before enabling it for all traffic.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a query expansion tool using a language model and measure its effect on retrieval recall.

### 12.2 Step-by-step implementation

1. Collect a small set of documents and a set of test queries.
2. Implement a query expansion function using a language model to generate related terms.
3. Run retrieval with both the original and the expanded queries.
4. Compare recall between the two approaches on the same test set.

### 12.3 Production-ready approach

A production-ready approach uses a maintained domain synonym list as the base adds LLM expansion behind a cache and a timeout and turns expansion off for query types where evaluation shows no gain.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is expanding a query with unrelated or overly generic terms hurting precision without meaningfully improving recall.

### 13.2 Debugging techniques

If precision drops after enabling expansion check whether the generated related terms are genuinely relevant to the original query.

### 13.3 Monitoring

Monitor both recall and precision together after enabling query expansion watching for unintended trade-offs.

### 13.4 Logging

Log both the original and expanded query for each search making it easier to debug unexpected retrieval results.

### 13.5 Security

Expanded terms must never change access filters. Apply permission and tenant filters separately from the query text. Treat LLM generated terms as untrusted text and do not pass them into raw query syntax without escaping.

### 13.6 Cost optimization

Cache expansion results for frequent queries avoiding repeated language model calls for the same or similar searches.

---

## 14. Summary

### 14.1 Key takeaways

- Query expansion adds related terms to a query improving retrieval recall.
- Sources for related terms include synonym dictionaries language models and past query logs.
- Over-expansion risks diluting query intent and hurting precision.

### 14.2 Important points to remember

- Limit expansion to closely related terms and keep the original terms weighted higher.
- Measure the actual effect on recall and precision before deploying broadly.
- The next lesson covers query transformation which rewrites and restructures a query for better retrieval.

### 14.3 Quick revision

Query expansion adds related terms from synonym lists pseudo-relevance feedback query logs or language models to improve recall while careful weighting avoids query drift. The next lesson covers query transformation which goes beyond adding words and rewrites or restructures the query itself.

